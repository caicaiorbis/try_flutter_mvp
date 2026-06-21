enum ProjectItemType { teamsMessage, outlookEmail, sharepointFile }

class Project {
  final String id;
  final String name;
  final String description;
  final List<String> stakeholders;
  final DateTime? startDate;
  final DateTime? endDate;
  final ProjectStatus status;
  final DateTime createdAt;
  final DateTime? updatedAt;

  Project({
    required this.id,
    required this.name,
    this.description = '',
    this.stakeholders = const [],
    this.startDate,
    this.endDate,
    this.status = ProjectStatus.active,
    required this.createdAt,
    this.updatedAt,
  });

  Project copyWith({
    String? id,
    String? name,
    String? description,
    List<String>? stakeholders,
    DateTime? startDate,
    DateTime? endDate,
    ProjectStatus? status,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return Project(
      id: id ?? this.id,
      name: name ?? this.name,
      description: description ?? this.description,
      stakeholders: stakeholders ?? this.stakeholders,
      startDate: startDate ?? this.startDate,
      endDate: endDate ?? this.endDate,
      status: status ?? this.status,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}

enum ProjectStatus { active, onHold, completed, cancelled }

class ProjectItem {
  final String id;
  final String projectId;
  final ProjectItemType type;
  final String title;
  final String content;
  final String? sender;
  final DateTime? date;
  final Map<String, dynamic> metadata;

  ProjectItem({
    required this.id,
    required this.projectId,
    required this.type,
    required this.title,
    required this.content,
    this.sender,
    this.date,
    this.metadata = const {},
  });

  ProjectItem copyWith({
    String? id,
    String? projectId,
    ProjectItemType? type,
    String? title,
    String? content,
    String? sender,
    DateTime? date,
    Map<String, dynamic>? metadata,
  }) {
    return ProjectItem(
      id: id ?? this.id,
      projectId: projectId ?? this.projectId,
      type: type ?? this.type,
      title: title ?? this.title,
      content: content ?? this.content,
      sender: sender ?? this.sender,
      date: date ?? this.date,
      metadata: metadata ?? this.metadata,
    );
  }
}

class ExtractedProjectInfo {
  final String name;
  final String description;
  final List<String> stakeholders;
  final DateTime? startDate;
  final DateTime? endDate;
  final double confidence;

  ExtractedProjectInfo({
    required this.name,
    this.description = '',
    this.stakeholders = const [],
    this.startDate,
    this.endDate,
    this.confidence = 0.0,
  });
}
