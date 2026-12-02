import 'backup_file_transfer.dart';

BackupFileTransfer createBackupFileTransfer() => _StubBackupFileTransfer();

class _StubBackupFileTransfer implements BackupFileTransfer {
  @override
  Future<String?> saveJsonFile({
    required String fileName,
    required String content,
  }) async {
    throw UnsupportedError('Backup file transfer is unsupported on this platform.');
  }

  @override
  Future<String?> pickAndReadJsonFile() async {
    throw UnsupportedError('Backup file transfer is unsupported on this platform.');
  }
}
