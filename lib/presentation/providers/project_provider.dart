import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';

import '../../data/repositories/project_repository_impl.dart';
import '../../domain/entities/project.dart';
import '../../domain/repositories/project_repository.dart';

final projectRepositoryProvider = Provider<ProjectRepository>((ref) {
  return ProjectRepositoryImpl();
});

final projectsProvider = StateNotifierProvider<ProjectsNotifier, ProjectsState>((ref) {
  final repository = ref.watch(projectRepositoryProvider);
  return ProjectsNotifier(repository);
});

final selectedProjectProvider = StateProvider<Project?>((ref) => null);

final projectItemsProvider = StateNotifierProvider<ProjectItemsNotifier, ProjectItemsState>((ref) {
  final repository = ref.watch(projectRepositoryProvider);
  return ProjectItemsNotifier(repository);
});

class ProjectsState {
  final List<Project> projects;
  final bool isLoading;
  final String? error;

  ProjectsState({
    this.projects = const [],
    this.isLoading = false,
    this.error,
  });

  ProjectsState copyWith({
    List<Project>? projects,
    bool? isLoading,
    String? error,
  }) {
    return ProjectsState(
      projects: projects ?? this.projects,
      isLoading: isLoading ?? this.isLoading,
      error: error,
    );
  }
}

class ProjectsNotifier extends StateNotifier<ProjectsState> {
  final ProjectRepository _repository;
  final _uuid = const Uuid();

  ProjectsNotifier(this._repository) : super(ProjectsState());

  Future<void> loadAllProjects() async {
    state = state.copyWith(isLoading: true, error: null);
    try {
      final projects = await _repository.getAllProjects();
      state = state.copyWith(projects: projects, isLoading: false);
    } catch (e) {
      state = state.copyWith(error: e.toString(), isLoading: false);
    }
  }

  Future<Project?> addProject({
    required String name,
    String description = '',
    List<String> stakeholders = const [],
    DateTime? startDate,
    DateTime? endDate,
  }) async {
    final project = Project(
      id: _uuid.v4(),
      name: name,
      description: description,
      stakeholders: stakeholders,
      startDate: startDate,
      endDate: endDate,
      createdAt: DateTime.now(),
    );

    try {
      await _repository.saveProject(project);
      await loadAllProjects();
      return project;
    } catch (e) {
      state = state.copyWith(error: e.toString());
      return null;
    }
  }

  Future<void> updateProject(Project project) async {
    try {
      await _repository.updateProject(project.copyWith(updatedAt: DateTime.now()));
      await loadAllProjects();
    } catch (e) {
      state = state.copyWith(error: e.toString());
    }
  }

  Future<void> deleteProject(String id) async {
    try {
      await _repository.deleteProject(id);
      await loadAllProjects();
    } catch (e) {
      state = state.copyWith(error: e.toString());
    }
  }
}

class ProjectItemsState {
  final List<ProjectItem> items;
  final bool isLoading;
  final String? error;

  ProjectItemsState({
    this.items = const [],
    this.isLoading = false,
    this.error,
  });

  ProjectItemsState copyWith({
    List<ProjectItem>? items,
    bool? isLoading,
    String? error,
  }) {
    return ProjectItemsState(
      items: items ?? this.items,
      isLoading: isLoading ?? this.isLoading,
      error: error,
    );
  }
}

class ProjectItemsNotifier extends StateNotifier<ProjectItemsState> {
  final ProjectRepository _repository;
  final _uuid = const Uuid();

  ProjectItemsNotifier(this._repository) : super(ProjectItemsState());

  Future<void> loadProjectItems(String projectId) async {
    state = state.copyWith(isLoading: true, error: null);
    try {
      final items = await _repository.getProjectItems(projectId);
      state = state.copyWith(items: items, isLoading: false);
    } catch (e) {
      state = state.copyWith(error: e.toString(), isLoading: false);
    }
  }

  Future<void> addProjectItem({
    required String projectId,
    required ProjectItemType type,
    required String title,
    required String content,
    String? sender,
    DateTime? date,
    Map<String, dynamic> metadata = const {},
  }) async {
    final item = ProjectItem(
      id: _uuid.v4(),
      projectId: projectId,
      type: type,
      title: title,
      content: content,
      sender: sender,
      date: date,
      metadata: metadata,
    );

    try {
      await _repository.saveProjectItem(item);
      await loadProjectItems(projectId);
    } catch (e) {
      state = state.copyWith(error: e.toString());
    }
  }

  Future<void> deleteProjectItem(String id, String projectId) async {
    try {
      await _repository.deleteProjectItem(id);
      await loadProjectItems(projectId);
    } catch (e) {
      state = state.copyWith(error: e.toString());
    }
  }

  Future<List<ProjectItem>> fetchAndProcessTeamsMessages(
    String accessToken,
    List<String> channelIds,
    String projectId,
  ) async {
    state = state.copyWith(isLoading: true, error: null);
    try {
      final messages = await _repository.fetchTeamsMessages(accessToken, channelIds);

      // Process each message with AI
      for (final message in messages) {
        final extractedInfo = await _repository.extractProjectInfo(message.content);
        if (extractedInfo.confidence > 0.5) {
          final itemWithProject = ProjectItem(
            id: _uuid.v4(),
            projectId: projectId,
            type: ProjectItemType.teamsMessage,
            title: message.title,
            content: message.content,
            sender: message.sender,
            date: message.date,
            metadata: {
              ...message.metadata,
              'aiConfidence': extractedInfo.confidence,
              'detectedProjectName': extractedInfo.name,
            },
          );
          await _repository.saveProjectItem(itemWithProject);
        }
      }

      await loadProjectItems(projectId);
      return messages;
    } catch (e) {
      state = state.copyWith(error: e.toString(), isLoading: false);
      return [];
    }
  }

  Future<List<ProjectItem>> fetchAndProcessEmails(
    String accessToken,
    String filter,
    String projectId,
  ) async {
    state = state.copyWith(isLoading: true, error: null);
    try {
      final emails = await _repository.fetchOutlookEmails(accessToken, filter);

      for (final email in emails) {
        final extractedInfo = await _repository.extractProjectInfo(email.content);
        if (extractedInfo.confidence > 0.5) {
          final itemWithProject = ProjectItem(
            id: _uuid.v4(),
            projectId: projectId,
            type: ProjectItemType.outlookEmail,
            title: email.title,
            content: email.content,
            sender: email.sender,
            date: email.date,
            metadata: {
              ...email.metadata,
              'aiConfidence': extractedInfo.confidence,
              'detectedProjectName': extractedInfo.name,
            },
          );
          await _repository.saveProjectItem(itemWithProject);
        }
      }

      await loadProjectItems(projectId);
      return emails;
    } catch (e) {
      state = state.copyWith(error: e.toString(), isLoading: false);
      return [];
    }
  }

  Future<List<ProjectItem>> fetchAndProcessSharePointFiles(
    String accessToken,
    String siteUrl,
    String folderPath,
    String projectId,
  ) async {
    state = state.copyWith(isLoading: true, error: null);
    try {
      final files = await _repository.fetchSharePointFiles(
        accessToken,
        siteUrl,
        folderPath,
      );

      for (final file in files) {
        final extractedInfo = await _repository.extractProjectInfo(file.content);
        if (extractedInfo.confidence > 0.5) {
          final itemWithProject = ProjectItem(
            id: _uuid.v4(),
            projectId: projectId,
            type: ProjectItemType.sharepointFile,
            title: file.title,
            content: file.content,
            sender: file.sender,
            date: file.date,
            metadata: {
              ...file.metadata,
              'aiConfidence': extractedInfo.confidence,
              'detectedProjectName': extractedInfo.name,
            },
          );
          await _repository.saveProjectItem(itemWithProject);
        }
      }

      await loadProjectItems(projectId);
      return files;
    } catch (e) {
      state = state.copyWith(error: e.toString(), isLoading: false);
      return [];
    }
  }
}
