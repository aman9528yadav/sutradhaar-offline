import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';
import 'package:http/http.dart' as http;

class TelegramBackupException implements Exception {
  final String message;
  const TelegramBackupException(this.message);

  @override
  String toString() => message;
}

class TelegramUploadResult {
  final String fileId;
  final int messageId;
  final int size;
  final String fileName;

  const TelegramUploadResult({
    required this.fileId,
    required this.messageId,
    required this.size,
    required this.fileName,
  });
}

class TelegramClient {
  static const int maxBytes = 45 * 1024 * 1024; // 45 MB safe limit under Bot API 50 MB
  static const Duration _timeout = Duration(seconds: 45);

  const TelegramClient();

  String _mapError(int statusCode, String body) {
    final lower = body.toLowerCase();
    if (statusCode == 401 || lower.contains('unauthorized')) {
      return 'Invalid bot token.';
    }
    if (statusCode == 400 && lower.contains('chat not found')) {
      return 'Add the bot to the private channel and make it admin.';
    }
    if (statusCode == 403 || lower.contains('not enough rights') || lower.contains('forbidden')) {
      return 'Make the bot an admin with Post Messages permission in the channel.';
    }
    if (statusCode == 413 || lower.contains('file is too big')) {
      return 'Backup file is too large for Telegram Bot API (max 45 MB).';
    }
    try {
      final decoded = jsonDecode(body);
      if (decoded is Map && decoded['description'] != null) {
        return decoded['description'].toString();
      }
    } catch (_) {}
    return 'Telegram API error ($statusCode).';
  }

  Future<TelegramUploadResult> sendDocument({
    required String botToken,
    required String chatId,
    required Uint8List bytes,
    required String fileName,
    String? caption,
  }) async {
    if (bytes.length > maxBytes) {
      throw const TelegramBackupException(
        'Backup file exceeds 45 MB limit for Telegram upload.',
      );
    }
    final uri = Uri.parse('https://api.telegram.org/bot$botToken/sendDocument');

    Object? lastErr;
    for (int attempt = 0; attempt < 3; attempt++) {
      try {
        final req = http.MultipartRequest('POST', uri)
          ..fields['chat_id'] = chatId
          ..files.add(http.MultipartFile.fromBytes(
            'document',
            bytes,
            filename: fileName,
          ));
        if (caption != null && caption.isNotEmpty) {
          req.fields['caption'] = caption;
        }
        final streamed = await req.send().timeout(_timeout);
        final res = await http.Response.fromStream(streamed);
        if (res.statusCode != 200) {
          // Do not retry client/auth errors.
          if (res.statusCode >= 400 && res.statusCode < 500) {
            throw TelegramBackupException(_mapError(res.statusCode, res.body));
          }
          throw TelegramBackupException(_mapError(res.statusCode, res.body));
        }
        final decoded = jsonDecode(res.body) as Map<String, dynamic>;
        if (decoded['ok'] != true) {
          throw TelegramBackupException(_mapError(res.statusCode, res.body));
        }
        final result = decoded['result'] as Map<String, dynamic>;
        final doc = result['document'] as Map<String, dynamic>;
        return TelegramUploadResult(
          fileId: doc['file_id'].toString(),
          messageId: (result['message_id'] as num).toInt(),
          size: (doc['file_size'] as num?)?.toInt() ?? bytes.length,
          fileName: doc['file_name']?.toString() ?? fileName,
        );
      } on TelegramBackupException {
        rethrow;
      } catch (e) {
        lastErr = e;
        if (attempt < 2) {
          await Future<void>.delayed(Duration(milliseconds: 800 * (1 << attempt)));
        }
      }
    }
    throw TelegramBackupException('Network error uploading backup: $lastErr');
  }

  Future<String> getFilePath({
    required String botToken,
    required String fileId,
  }) async {
    final uri = Uri.parse(
      'https://api.telegram.org/bot$botToken/getFile?file_id=${Uri.encodeQueryComponent(fileId)}',
    );
    final res = await http.get(uri).timeout(_timeout);
    if (res.statusCode != 200) {
      throw TelegramBackupException(_mapError(res.statusCode, res.body));
    }
    final decoded = jsonDecode(res.body) as Map<String, dynamic>;
    if (decoded['ok'] != true) {
      throw TelegramBackupException(_mapError(res.statusCode, res.body));
    }
    final filePath = (decoded['result'] as Map<String, dynamic>)['file_path']?.toString();
    if (filePath == null || filePath.isEmpty) {
      throw const TelegramBackupException('Telegram did not return a file path.');
    }
    return filePath;
  }

  Future<Uint8List> downloadFile({
    required String botToken,
    required String fileId,
  }) async {
    final filePath = await getFilePath(botToken: botToken, fileId: fileId);
    final uri = Uri.parse('https://api.telegram.org/file/bot$botToken/$filePath');
    final res = await http.get(uri).timeout(_timeout);
    if (res.statusCode != 200) {
      throw TelegramBackupException(_mapError(res.statusCode, res.body));
    }
    return res.bodyBytes;
  }
}
