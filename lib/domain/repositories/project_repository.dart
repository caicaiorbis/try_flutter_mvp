import '../entities/project.dart';

abstract class ProjectRepository {
  Future<List<Project>> getAllProjects();
  Future<Project?> getProjectById(String id);
  Future<void> saveProject(Project project);
  Future<void> updateProject(Project project);
  Future<void> deleteProject(String id);

  Future<List<ProjectItem>> getProjectItems(String projectId);
  Future<void> saveProjectItem(ProjectItem item);
  Future<void> deleteProjectItem(String id);

  Future<List<ProjectItem>> fetchTeamsMessages(String accessToken, List<String> channelIds);
  Future<List<ProjectItem>> fetchOutlookEmails(String accessToken, String filter);
  Future<List<ProjectItem>> fetchSharePointFiles(String accessToken, String siteUrl, String folderPath);

  Future<ExtractedProjectInfo> extractProjectInfo(String content);
}
