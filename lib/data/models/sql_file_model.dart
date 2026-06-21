import '../../domain/entities/sql_file.dart';

class SqlFileModel extends SqlFile {
  SqlFileModel({
    required super.id,
    required super.name,
    required super.path,
    required super.sourceType,
    super.modifiedDate,
    super.size,
  });

  factory SqlFileModel.fromJson(Map<String, dynamic> json) {
    return SqlFileModel(
      id: json['id'] as String,
      name: json['name'] as String,
      path: json['path'] as String,
      sourceType: json['sourceType'] as String,
      modifiedDate: json['modifiedDate'] != null
          ? DateTime.parse(json['modifiedDate'] as String)
          : null,
      size: json['size'] as int? ?? 0,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'path': path,
      'sourceType': sourceType,
      'modifiedDate': modifiedDate?.toIso8601String(),
      'size': size,
    };
  }

  factory SqlFileModel.fromEntity(SqlFile entity) {
    return SqlFileModel(
      id: entity.id,
      name: entity.name,
      path: entity.path,
      sourceType: entity.sourceType,
      modifiedDate: entity.modifiedDate,
      size: entity.size,
    );
  }
}
