import 'dart:io';
import 'package:path/path.dart' as path;
import 'package:uuid/uuid.dart';

import '../../core/constants/app_constants.dart';
import '../../domain/entities/sql_file.dart';
import '../models/sql_file_model.dart';

class LocalFileDataSource {
  final _uuid = const Uuid();

  Future<List<SqlFile>> scanDirectory(String directoryPath) async {
    final directory = Directory(directoryPath);
    if (!await directory.exists()) {
      throw Exception('Directory does not exist: $directoryPath');
    }

    final sqlFiles = <SqlFile>[];
    await _scanRecursive(directory, sqlFiles);
    return sqlFiles;
  }

  Future<void> _scanRecursive(Directory directory, List<SqlFile> sqlFiles) async {
    try {
      await for (final entity in directory.list(recursive: true, followLinks: false)) {
        if (entity is File) {
          final extension = path.extension(entity.path).toLowerCase();
          if (AppConstants.sqlExtensions.contains('.$extension') ||
              AppConstants.sqlExtensions.contains(extension)) {
            final stat = await entity.stat();
            sqlFiles.add(SqlFileModel(
              id: _uuid.v4(),
              name: path.basename(entity.path),
              path: entity.path,
              sourceType: 'local',
              modifiedDate: stat.modified,
              size: stat.size,
            ));
          }
        }
      }
    } catch (e) {
      // Handle permission errors or other issues silently
    }
  }

  Future<List<SqlFile>> exportFiles(List<SqlFile> files, String outputPath) async {
    final outputDir = Directory(outputPath);
    if (!await outputDir.exists()) {
      await outputDir.create(recursive: true);
    }

    final exportedFiles = <SqlFile>[];
    for (final file in files) {
      try {
        final sourceFile = File(file.path);
        if (await sourceFile.exists()) {
          final destPath = path.join(outputPath, file.name);
          await sourceFile.copy(destPath);
          exportedFiles.add(file.copyWith(path: destPath));
        }
      } catch (e) {
        // Skip files that can't be copied
      }
    }
    return exportedFiles;
  }
}
