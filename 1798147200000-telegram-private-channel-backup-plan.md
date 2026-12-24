# Plan: Online Backup to Telegram Private Channel

**App:** Sutradhaar (Flutter/Dart) — `lib/`
**Target:** Any authenticated user can back up local app data to a private Telegram channel via a Telegram Bot, and restore from it later — with zero data loss on failure.

## Confirmed decisions (from user)
- Delivery: Telegram Bot API `sendDocument` to a private channel chat ID.
- Config: bot token + channel chat ID entered in Settings; bot token stored in `flutter_secure_storage`; channel ID in settings prefs.
- Encryption: user-set backup password (required for backup AND restore). Reuse the existing PBKDF2-derived XOR stream cipher + HMAC pattern from `lib/settings/services/backup_service.dart` (no new dependency).
- Scope (FULL encrypted app backup):
  - `SharedPreferences` (all keys, via existing `BackupService.exportBackup`)
  - Hive boxes (`notes_box`, `apna_khata_box`, `warranty_vault_box`, `settings_box`)
  - `flutter_secure_storage` (`readAll()` — includes Notes Vault PIN, Password Vault, hidden vault / security PIN secrets). Stored **inside** the encrypted bundle only, never plaintext.
- Excluded (never in backup): on-disk large attachments/media (optional future toggle), Firebase/cloud auth tokens, OS notifications, and the Telegram bot token itself.
- Multi-user isolation: every backup is bound to the signed-in Firebase `uid` (`userId` in manifest + filename + Telegram caption) and tracked in a per-user local catalog (`backup_catalog_v1_<uid>`). On restore, reject any bundle whose `userId` does not match the currently signed-in `uid` (unless explicitly overridden).
- Restore: full replace (clear + rewrite) with a pre-restore snapshot rollback; validate bundle before mutating anything; verify after restore.
- Auth gate: PIN/biometric via `SecurityController` required before backup and restore.

## Data flow

### Backup (send)
1. User opens Settings → Telegram Backup, enters bot token + channel chat ID + backup password, taps **Back up now**.
2. PIN/biometric gate (`SecurityController.instance`) — abort if not verified.
3. `BackupBundleBuilder` gathers: SharedPreferences JSON (`BackupService.exportBackup`) + each Hive box's key/value map + `flutter_secure_storage.readAll()` (minus `telegram_bot_token` and Firebase session keys) → versioned bundle `{app:'sutradhaar', kind:'telegram_backup', version:3, userId:<firebaseUid>, createdAt, deviceId, prefs, boxes:{notes_box, apna_khata_box, warranty_vault_box, settings_box}, secureStorage:{...}}`.
4. Encrypt bundle JSON with backup password (PBKDF2 + XOR stream + HMAC) → gzip compress → name file `sutradhaar_<shortUid>_<timestamp>.sbak` → send via `POST https://api.telegram.org/bot<token>/sendDocument` (multipart, `chat_id=<channel>`, caption `uid:<uid> | v3 | <timestamp> | <deviceId>`).
5. Bot must be admin in the private channel with "Post Messages" permission.
6. On success: store catalog entry locally in **`backup_catalog_v1_<uid>`** (SharedPreferences) AND optionally save a lightweight index pointer in Firestore `users/{uid}/backups/{message_id}` (`{file_id, message_id, date, fileName, size, deviceId}`) so the **same user on a new phone** can still find and restore their exact backup! Show toast "Backup sent to Telegram".

### Restore
1. User taps **Restore** → PIN/biometric gate → show **only the signed-in user's** catalog list (`users/{uid}/backups` + local `backup_catalog_v1_<uid>`) OR "Import from file" (`file_picker`).
2. If from Telegram: `getFile(file_id)` → download `https://api.telegram.org/file/bot<token>/<file_path>` to temp dir. Check free disk space first.
3. Decompress (gzip) → decrypt with backup password → wrong password throws before any mutation.
4. Validate: `app=='sutradhaar'`, `kind=='telegram_backup'`, version supported, required fields present, **`userId == currentUser.uid`** (blocks restoring another user's backup), HMAC/password already verified by decrypt.
5. Pre-restore snapshot: export current SharedPreferences + Hive boxes + `flutter_secure_storage` (encrypted in memory/temp) to a rollback bundle.
6. Mutate: `prefs.clear()` then set all backup prefs; rewrite each Hive box from bundle; restore `secureStorage` entries (keeping current bot token intact); reload controllers (`SettingsController.loadFromStorage`, `NotesController.init`, etc.).
7. Post-restore verify: re-read a sample of keys; if mismatch → rollback from snapshot, show error.
8. Success toast "Restored from Telegram backup"; on any failure → rollback snapshot, error toast, no data loss.

## Files to create / modify

**New files:**
- `lib/settings/services/telegram_client.dart` — `TelegramClient`: `sendDocument`, `getFile`, `downloadFile`, error mapping for Telegram API responses (invalid token, chat not found, bot not admin, file too large, network timeout).
- `lib/settings/services/backup_bundle.dart` — `BackupBundle`: build/parse/validate versioned bundle across prefs + Hive boxes; export/import per box.
- `lib/settings/services/backup_catalog.dart` — `BackupCatalog`: read/write local catalog of sent backups (SharedPreferences `backup_catalog_v1`).
- `lib/settings/state/backup_controller.dart` — `BackupController` (ChangeNotifier): orchestrate backup/restore, auth gate, snapshots, rollback, toasts, progress state.
- `lib/settings/screens/telegram_backup_screen.dart` (or add to existing settings screen) — UI: bot token field, channel ID field, backup password, Back up now / Restore / catalog list / Import from file.

**Modify:**
- `lib/settings/services/backup_service.dart` — add box-aware export/import helpers used by `BackupBundle` (reuse `exportBackup`/`restoreBackup`).
- `lib/main.dart` — initialize `BackupController` and `TelegramClient` after Hive/Firebase init (minimal wiring).
- `pubspec.yaml` — ensure `file_picker` (already present) and `http` (already present); no new deps.

## Failure modes & handling (no data loss)

| Failure | Handling |
|---|---|
| No network / timeout | Retry ×3 with exponential backoff, then error toast; local data untouched |
| Invalid bot token | Telegram API 401 → "Invalid bot token" toast |
| Chat not found / bot not in channel | 400 chat_not_found → "Add bot to the private channel and make it admin" |
| Bot lacks post permission | 403 → "Make the bot an admin with post permission in the channel" |
| Backup file too large (>45 MB) | Warn before sending; suggest excluding media/attachments |
| Wrong restore password | Decrypt fails → "Incorrect password" before any mutation |
| Corrupt / not-a-backup JSON | Validation fails → reject, local data untouched |
| Partial restore failure | Rollback to pre-restore snapshot |
| Disk full | Check free space before download; error if insufficient |
| Restore verify mismatch | Rollback snapshot, error toast |

## Rollout / migration
- Backup format version `2` (telegram_backup). Existing local backups (version 1, prefs-only) remain restorable via `BackupService.restoreBackup`; new Telegram backups are version 2. No migration needed for existing data.

## Validation (implementation agent)
1. `flutter analyze` clean; existing tests pass (`flutter test`).
2. Manual: configure bot + private channel → run backup → message/document appears in channel.
3. Manual: restore from that channel backup on same device → notes/khata/settings match pre-backup state.
4. Manual: restore with wrong password → error, data intact.
5. Manual: corrupt file import → rejected, data intact.
6. Manual: revoke bot admin from channel → backup fails with clear admin error, no crash.

## Open items for implementer (not blockers)
- Exact Settings screen placement (add to existing settings screen vs new screen).
- Box names to iterate: confirm `apna_khata_box`, `notes_box`, `warranty_vault_box`, `settings_box` are the only Hive boxes with user data (verified at startup in `main.dart`).
