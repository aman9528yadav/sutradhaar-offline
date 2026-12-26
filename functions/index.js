const { onCall, HttpsError } = require('firebase-functions/v2/https');
const { defineSecret } = require('firebase-functions/params');
const admin = require('firebase-admin');

admin.initializeApp();
const db = admin.firestore();

const TELEGRAM_BOT_TOKEN = defineSecret('TELEGRAM_BOT_TOKEN');
const TELEGRAM_CHANNEL_ID = defineSecret('TELEGRAM_CHANNEL_ID');
const MAX_BACKUPS_PER_USER = 2;

/**
 * Upload an already-encrypted .sbak archive (base64) to the private Telegram
 * channel and keep only the latest 2 backup pointers per user.
 */
exports.uploadTelegramBackup = onCall(
  {
    secrets: [TELEGRAM_BOT_TOKEN, TELEGRAM_CHANNEL_ID],
    memory: '256MiB',
    timeoutSeconds: 60,
  },
  async (request) => {
    const uid = request.auth?.uid;
    if (!uid) {
      throw new HttpsError('unauthenticated', 'Sign in required.');
    }

    const { archiveBase64, fileName, deviceId } = request.data || {};
    if (!archiveBase64 || typeof archiveBase64 !== 'string') {
      throw new HttpsError('invalid-argument', 'Missing archiveBase64.');
    }

    const bytes = Buffer.from(archiveBase64, 'base64');
    if (bytes.length > 45 * 1024 * 1024) {
      throw new HttpsError('invalid-argument', 'Backup exceeds 45 MB limit.');
    }

    const botToken = TELEGRAM_BOT_TOKEN.value();
    const channelId = TELEGRAM_CHANNEL_ID.value();
    const safeName = String(fileName || `sutradhaar_${uid.slice(0, 8)}.sbak`);
    const caption = `uid:${uid} | v3 | ${new Date().toISOString()} | ${deviceId || 'unknown'}`;

    const form = new FormData();
    form.append('chat_id', channelId);
    form.append('caption', caption);
    form.append('document', new Blob([bytes]), safeName);

    const tgRes = await fetch(`https://api.telegram.org/bot${botToken}/sendDocument`, {
      method: 'POST',
      body: form,
    });
    const tgJson = await tgRes.json();
    if (!tgRes.ok || !tgJson.ok) {
      throw new HttpsError('internal', tgJson.description || 'Telegram upload failed.');
    }

    const result = tgJson.result;
    const doc = result.document;
    const entry = {
      file_id: String(doc.file_id),
      message_id: Number(result.message_id),
      date: new Date().toISOString(),
      fileName: String(doc.file_name || safeName),
      size: Number(doc.file_size || bytes.length),
      userId: uid,
      deviceId: String(deviceId || 'unknown'),
    };

    const backupsRef = db.collection('users').doc(uid).collection('backups');
    await backupsRef.doc(String(entry.message_id)).set(entry);

    // Enforce 2 backups max per user (delete oldest from Firestore & Telegram)
    const snap = await backupsRef.orderBy('date', 'desc').get();
    if (snap.docs.length > MAX_BACKUPS_PER_USER) {
      const toDelete = snap.docs.slice(MAX_BACKUPS_PER_USER);
      for (const oldDoc of toDelete) {
        const oldMsgId = oldDoc.data().message_id;
        await oldDoc.ref.delete();
        if (oldMsgId) {
          await fetch(`https://api.telegram.org/bot${botToken}/deleteMessage`, {
            method: 'POST',
            headers: { 'Content-Type': 'application/json' },
            body: JSON.stringify({ chat_id: channelId, message_id: oldMsgId }),
          }).catch(() => {});
        }
      }
    }

    return entry;
  }
);

/**
 * Download one of the signed-in user's own encrypted backups from Telegram.
 */
exports.downloadTelegramBackup = onCall(
  {
    secrets: [TELEGRAM_BOT_TOKEN],
    memory: '256MiB',
    timeoutSeconds: 60,
  },
  async (request) => {
    const uid = request.auth?.uid;
    if (!uid) {
      throw new HttpsError('unauthenticated', 'Sign in required.');
    }

    const { messageId } = request.data || {};
    if (!messageId) {
      throw new HttpsError('invalid-argument', 'Missing messageId.');
    }

    const backupDoc = await db
      .collection('users')
      .doc(uid)
      .collection('backups')
      .doc(String(messageId))
      .get();

    if (!backupDoc.exists) {
      throw new HttpsError('not-found', 'Backup not found for this account.');
    }

    const fileId = backupDoc.data().file_id;
    const botToken = TELEGRAM_BOT_TOKEN.value();

    const metaRes = await fetch(
      `https://api.telegram.org/bot${botToken}/getFile?file_id=${encodeURIComponent(fileId)}`
    );
    const metaJson = await metaRes.json();
    if (!metaRes.ok || !metaJson.ok) {
      throw new HttpsError('internal', metaJson.description || 'Telegram getFile failed.');
    }

    const filePath = metaJson.result.file_path;
    const fileRes = await fetch(`https://api.telegram.org/file/bot${botToken}/${filePath}`);
    if (!fileRes.ok) {
      throw new HttpsError('internal', 'Failed to download backup file.');
    }

    const arrayBuf = await fileRes.arrayBuffer();
    return {
      archiveBase64: Buffer.from(arrayBuf).toString('base64'),
      fileName: backupDoc.data().fileName || 'backup.sbak',
    };
  }
);

/**
 * Admin-only: delete a user from Firebase Auth and their Firestore profile doc.
 */
exports.deleteUserByAdmin = onCall(
  {
    memory: '256MiB',
    timeoutSeconds: 30,
  },
  async (request) => {
    const callerUid = request.auth?.uid;
    if (!callerUid) {
      throw new HttpsError('unauthenticated', 'Sign in required.');
    }

    let isAdmin = request.auth?.token?.admin === true;
    if (!isAdmin) {
      const callerDoc = await db.collection('users').doc(callerUid).get();
      isAdmin = callerDoc.exists && callerDoc.data()?.role === 'admin';
    }
    if (!isAdmin) {
      throw new HttpsError('permission-denied', 'Admin access required.');
    }

    const { uid } = request.data || {};
    if (!uid || typeof uid !== 'string') {
      throw new HttpsError('invalid-argument', 'Missing target uid.');
    }
    if (uid === callerUid) {
      throw new HttpsError('failed-precondition', 'Cannot delete your own admin account.');
    }

    try {
      await admin.auth().deleteUser(uid);
    } catch (err) {
      if (err?.code !== 'auth/user-not-found') {
        throw new HttpsError('internal', err?.message || 'Failed to delete Auth user.');
      }
    }

    await db.collection('users').doc(uid).delete().catch(() => {});
    await db
        .collection('admin_audit_log')
        .add({
          actorUid: callerUid,
          targetUid: uid,
          action: 'deleteUser',
          at: new Date().toISOString(),
        })
        .catch(() => {});

    return { ok: true, uid };
  }
);
