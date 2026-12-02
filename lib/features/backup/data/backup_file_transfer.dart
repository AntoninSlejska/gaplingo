import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'backup_file_transfer_stub.dart'
    if (dart.library.js_interop) 'backup_file_transfer_web.dart'
    if (dart.library.io) 'backup_file_transfer_io.dart' as impl;

abstract class BackupFileTransfer {
  /// Writes [content] to [fileName] and returns an optional local path
  /// when saved to device storage (returns `null` on browser download).
  Future<String?> saveJsonFile({
    required String fileName,
    required String content,
  });

  /// Prompts the user (on Web) or locates the latest backup file (on mobile/desktop)
  /// and returns its JSON string content, or `null` if cancelled/unavailable.
  Future<String?> pickAndReadJsonFile();
}

final backupFileTransferProvider = Provider<BackupFileTransfer>((ref) {
  return impl.createBackupFileTransfer();
});
