import 'dart:io';

import 'package:path_provider/path_provider.dart';

import 'backup_file_transfer.dart';

BackupFileTransfer createBackupFileTransfer() => _IoBackupFileTransfer();

class _IoBackupFileTransfer implements BackupFileTransfer {
  @override
  Future<String?> saveJsonFile({
    required String fileName,
    required String content,
  }) async {
    final dir = await getApplicationDocumentsDirectory();
    final file = File('${dir.path}/$fileName');
    await file.writeAsString(content);
    return file.path;
  }

  @override
  Future<String?> pickAndReadJsonFile() async {
    final dir = await getApplicationDocumentsDirectory();
    final entities = await dir.list().toList();
    final backups = entities
        .whereType<File>()
        .where((f) => f.path.endsWith('.json') && f.path.contains('gaplingo-backup-'))
        .toList();
    if (backups.isEmpty) return null;

    backups.sort((a, b) => b.lastModifiedSync().compareTo(a.lastModifiedSync()));
    return backups.first.readAsString();
  }
}
