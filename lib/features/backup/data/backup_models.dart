enum BackupImportMode { merge, replace }

class BackupExportSummary {
  const BackupExportSummary({
    required this.textsCount,
    required this.sessionsCount,
    this.wordsCount = 0,
    this.savedPath,
  });

  final int textsCount;
  final int sessionsCount;
  final int wordsCount;
  final String? savedPath;
}

class BackupPreview {
  const BackupPreview({
    required this.exportedAt,
    required this.textsCount,
    required this.sessionsCount,
    this.wordsCount = 0,
    required this.rawJson,
  });

  final DateTime? exportedAt;
  final int textsCount;
  final int sessionsCount;
  final int wordsCount;
  final Map<String, dynamic> rawJson;
}

class BackupImportSummary {
  const BackupImportSummary({
    required this.textsImported,
    required this.sessionsImported,
    this.wordsImported = 0,
    this.exportedAt,
  });

  final int textsImported;
  final int sessionsImported;
  final int wordsImported;
  final DateTime? exportedAt;
}
