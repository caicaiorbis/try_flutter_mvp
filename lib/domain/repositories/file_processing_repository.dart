import '../entities/sql_file.dart';

abstract class FileProcessingRepository {
  Future<List<SqlFile>> processLocalDirectory(String path);
  Future<List<SqlFile>> processSharePointUrl(String url, String accessToken);
  Future<FileProcessingResult> exportSqlFiles(List<SqlFile> files, String outputPath);
  Future<List<String>> getSharePointChildren(String url, String accessToken);
}
