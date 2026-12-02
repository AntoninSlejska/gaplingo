enum BackupImportMode { merge, replace }

class BackupExportSummary {
  const BackupExportSummary({
    required this.textsCount,
    required this.sessionsCount,
    this.savedPath,
  });

  final int textsCount;
  final int sessionsCount;
  final String? savedPath;
}

class BackupPreview {
  const BackupPreview({
    required this.exportedAt,
    required this.textsCount,
    required this.sessionsCount,
    required this.rawJson,
  });

  final DateTime? exportedAt;
  final int textsCount;
  final int sessionsCount;
  final Map<String, dynamic> rawJson;
}

class BackupImportSummary {
  const BackupImportSummary({
    required this.textsImported,
    required this.sessionsImported,
    this.exportedAt,
  });

  final int textsImported;
  final int sessionsImported;
  final DateTime? exportedAt;
}
