import 'dart:convert';

import '../../domain/entities/project.dart';
import '../../domain/repositories/project_repository.dart';
import '../datasources/ai_datasource.dart';
import '../datasources/database_helper.dart';
import '../datasources/microsoft_graph_datasource.dart';
import '../models/project_model.dart';

class ProjectRepositoryImpl implements ProjectRepository {
  final MicrosoftGraphDataSource _graphDataSource;
  final AiDataSource _aiDataSource;

  ProjectRepositoryImpl({
    MicrosoftGraphDataSource? graphDataSource,
    AiDataSource? aiDataSource,
  })  : _graphDataSource = graphDataSource ?? MicrosoftGraphDataSource(),
        _aiDataSource = aiDataSource ?? AiDataSource();

  @override
  Future<List<Project>> getAllProjects() async {
    final db = await DatabaseHelper.database;
    final maps = await db.query('projects', orderBy: 'createdAt DESC');
    return maps.map((map) => ProjectModel.fromJson(_normalizeProjectJson(map))).toList();
  }

  @override
  Future<Project?> getProjectById(String id) async {
    final db = await DatabaseHelper.database;
    final maps = await db.query(
      'projects',
      where: 'id = ?',
      whereArgs: [id],
    );
    if (maps.isEmpty) return null;
    return ProjectModel.fromJson(_normalizeProjectJson(maps.first));
  }

  @override
  Future<void> saveProject(Project project) async {
    final db = await DatabaseHelper.database;
    final model = ProjectModel.fromEntity(project);
    await db.insert('projects', model.toJson());
  }

  @override
  Future<void> updateProject(Project project) async {
    final db = await DatabaseHelper.database;
    final model = ProjectModel.fromEntity(project);
    await db.update(
      'projects',
      model.toJson(),
      where: 'id = ?',
      whereArgs: [project.id],
    );
  }

  @override
  Future<void> deleteProject(String id) async {
    final db = await DatabaseHelper.database;
    await db.delete(
      'projects',
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  @override
  Future<List<ProjectItem>> getProjectItems(String projectId) async {
    final db = await DatabaseHelper.database;
    final maps = await db.query(
      'project_items',
      where: 'projectId = ?',
      whereArgs: [projectId],
      orderBy: 'date DESC',
    );
    return maps.map((map) => ProjectItemModel.fromJson(_normalizeProjectItemJson(map))).toList();
  }

  @override
  Future<void> saveProjectItem(ProjectItem item) async {
    final db = await DatabaseHelper.database;
    final model = ProjectItemModel.fromEntity(item);
    await db.insert('project_items', model.toJson());
  }

  @override
  Future<void> deleteProjectItem(String id) async {
    final db = await DatabaseHelper.database;
    await db.delete(
      'project_items',
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  @override
  Future<List<ProjectItem>> fetchTeamsMessages(
    String accessToken,
    List<String> channelIds,
  ) async {
    final allItems = <ProjectItem>[];
    for (final channelId in channelIds) {
      final items = await _graphDataSource.fetchTeamsMessages(
        accessToken,
        channelId: channelId,
      );
      allItems.addAll(items);
    }
    return allItems;
  }

  @override
  Future<List<ProjectItem>> fetchOutlookEmails(
    String accessToken,
    String filter,
  ) async {
    return await _graphDataSource.fetchOutlookEmails(accessToken, filter: filter);
  }

  @override
  Future<List<ProjectItem>> fetchSharePointFiles(
    String accessToken,
    String siteUrl,
    String folderPath,
  ) async {
    return await _graphDataSource.fetchSharePointFiles(
      accessToken,
      siteUrl,
      folderPath,
    );
  }

  @override
  Future<ExtractedProjectInfo> extractProjectInfo(String content) async {
    return await _aiDataSource.extractProjectInfo(content);
  }

  Map<String, dynamic> _normalizeProjectJson(Map<String, dynamic> json) {
    return json;
  }

  Map<String, dynamic> _normalizeProjectItemJson(Map<String, dynamic> json) {
    final normalized = Map<String, dynamic>.from(json);
    if (normalized['metadata'] is String) {
      normalized['metadata'] = jsonDecode(normalized['metadata'] as String);
    }
    return normalized;
  }
}
