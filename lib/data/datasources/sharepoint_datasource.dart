import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:uuid/uuid.dart';

import '../../core/constants/app_constants.dart';
import '../../domain/entities/sql_file.dart';
import '../models/sql_file_model.dart';

class SharePointDataSource {
  final _uuid = const Uuid();

  Future<List<String>> getChildren(String siteUrl, String accessToken) async {
    final response = await http.get(
      Uri.parse(siteUrl),
      headers: {
        'Authorization': 'Bearer $accessToken',
        'Content-Type': 'application/json',
      },
    );

    if (response.statusCode == 200) {
      final data = json.decode(response.body);
      final items = data['value'] as List<dynamic>? ?? [];
      return items.map((item) => json.encode(item)).toList();
    } else {
      throw Exception('Failed to get SharePoint children: ${response.statusCode}');
    }
  }

  Future<List<SqlFile>> searchSqlFiles(
    String siteUrl,
    String accessToken, {
    String? folderPath,
  }) async {
    final sqlFiles = <SqlFile>[];

    // Build search query for SQL files
    final query = folderPath != null
        ? "$siteUrl/ROOT:/$folderPath:*.sql"
        : "$siteUrl/ROOT:*.sql";

    final searchUrl = Uri.parse(
      '${AppConstants.microsoftGraphBaseUrl}/sites/root/drive/root/search(q=\'*.sql\')',
    );

    final response = await http.get(
      searchUrl,
      headers: {
        'Authorization': 'Bearer $accessToken',
        'Content-Type': 'application/json',
      },
    );

    if (response.statusCode == 200) {
      final data = json.decode(response.body);
      final files = data['value'] as List<dynamic>? ?? [];

      for (final file in files) {
        sqlFiles.add(SqlFileModel(
          id: _uuid.v4(),
          name: file['name'] as String,
          path: file['webUrl'] as String,
          sourceType: 'sharepoint',
          modifiedDate: file['lastModifiedDateTime'] != null
              ? DateTime.parse(file['lastModifiedDateTime'] as String)
              : null,
          size: file['size'] as int? ?? 0,
        ));
      }
    }

    return sqlFiles;
  }

  Future<String> downloadFile(String fileUrl, String accessToken) async {
    final response = await http.get(
      Uri.parse(fileUrl),
      headers: {
        'Authorization': 'Bearer $accessToken',
      },
    );

    if (response.statusCode == 200) {
      return base64.encode(response.bodyBytes);
    } else {
      throw Exception('Failed to download file: ${response.statusCode}');
    }
  }

  Future<List<SqlFile>> traverseFolder(
    String siteUrl,
    String folderPath,
    String accessToken,
  ) async {
    final sqlFiles = <SqlFile>[];
    final folderUrl = Uri.parse(
      '${AppConstants.microsoftGraphBaseUrl}/sites/root/drive/root:/$folderPath:/children',
    );

    final response = await http.get(
      folderUrl,
      headers: {
        'Authorization': 'Bearer $accessToken',
        'Content-Type': 'application/json',
      },
    );

    if (response.statusCode == 200) {
      final data = json.decode(response.body);
      final items = data['value'] as List<dynamic>? ?? [];

      for (final item in items) {
        final fileSystemInfo = item['fileSystemInfo'] ?? item;
        final size = item['size'] as int? ?? 0;
        final name = item['name'] as String;

        if (item['file'] != null && name.toLowerCase().endsWith('.sql')) {
          sqlFiles.add(SqlFileModel(
            id: _uuid.v4(),
            name: name,
            path: item['webUrl'] as String,
            sourceType: 'sharepoint',
            modifiedDate: fileSystemInfo['lastModifiedDateTime'] != null
                ? DateTime.parse(fileSystemInfo['lastModifiedDateTime'] as String)
                : null,
            size: size,
          ));
        } else if (item['folder'] != null) {
          // Recursively traverse subfolders
          final subFiles = await traverseFolder(
            siteUrl,
            '$folderPath/${item["name"]}',
            accessToken,
          );
          sqlFiles.addAll(subFiles);
        }
      }
    }

    return sqlFiles;
  }
}
