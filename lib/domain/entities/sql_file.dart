class SqlFile {
  final String id;
  final String name;
  final String path;
  final String sourceType; // 'sharepoint' or 'local'
  final DateTime? modifiedDate;
  final int size;

  SqlFile({
    required this.id,
    required this.name,
    required this.path,
    required this.sourceType,
    this.modifiedDate,
    this.size = 0,
  });

  SqlFile copyWith({
    String? id,
    String? name,
    String? path,
    String? sourceType,
    DateTime? modifiedDate,
    int? size,
  }) {
    return SqlFile(
      id: id ?? this.id,
      name: name ?? this.name,
      path: path ?? this.path,
      sourceType: sourceType ?? this.sourceType,
      modifiedDate: modifiedDate ?? this.modifiedDate,
      size: size ?? this.size,
    );
  }
}

class FileProcessingResult {
  final List<SqlFile> files;
  final int successCount;
  final int failCount;
  final String? outputFolder;
  final DateTime processedAt;

  FileProcessingResult({
    required this.files,
    required this.successCount,
    required this.failCount,
    this.outputFolder,
    required this.processedAt,
  });
}
