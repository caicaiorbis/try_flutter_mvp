import '../../domain/entities/project.dart';

class ProjectModel extends Project {
  ProjectModel({
    required super.id,
    required super.name,
    super.description,
    super.stakeholders,
    super.startDate,
    super.endDate,
    super.status,
    required super.createdAt,
    super.updatedAt,
  });

  factory ProjectModel.fromJson(Map<String, dynamic> json) {
    return ProjectModel(
      id: json['id'] as String,
      name: json['name'] as String,
      description: json['description'] as String? ?? '',
      stakeholders: (json['stakeholders'] as List<dynamic>?)
              ?.map((e) => e as String)
              .toList() ??
          [],
      startDate: json['startDate'] != null
          ? DateTime.parse(json['startDate'] as String)
          : null,
      endDate: json['endDate'] != null
          ? DateTime.parse(json['endDate'] as String)
          : null,
      status: ProjectStatus.values.firstWhere(
        (e) => e.name == json['status'],
        orElse: () => ProjectStatus.active,
      ),
      createdAt: DateTime.parse(json['createdAt'] as String),
      updatedAt: json['updatedAt'] != null
          ? DateTime.parse(json['updatedAt'] as String)
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'description': description,
      'stakeholders': stakeholders,
      'startDate': startDate?.toIso8601String(),
      'endDate': endDate?.toIso8601String(),
      'status': status.name,
      'createdAt': createdAt.toIso8601String(),
      'updatedAt': updatedAt?.toIso8601String(),
    };
  }

  factory ProjectModel.fromEntity(Project entity) {
    return ProjectModel(
      id: entity.id,
      name: entity.name,
      description: entity.description,
      stakeholders: entity.stakeholders,
      startDate: entity.startDate,
      endDate: entity.endDate,
      status: entity.status,
      createdAt: entity.createdAt,
      updatedAt: entity.updatedAt,
    );
  }
}

class ProjectItemModel extends ProjectItem {
  ProjectItemModel({
    required super.id,
    required super.projectId,
    required super.type,
    required super.title,
    required super.content,
    super.sender,
    super.date,
    super.metadata,
  });

  factory ProjectItemModel.fromJson(Map<String, dynamic> json) {
    return ProjectItemModel(
      id: json['id'] as String,
      projectId: json['projectId'] as String,
      type: ProjectItemType.values.firstWhere(
        (e) => e.name == json['type'],
        orElse: () => ProjectItemType.teamsMessage,
      ),
      title: json['title'] as String,
      content: json['content'] as String,
      sender: json['sender'] as String?,
      date: json['date'] != null ? DateTime.parse(json['date'] as String) : null,
      metadata: Map<String, dynamic>.from(json['metadata'] as Map? ?? {}),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'projectId': projectId,
      'type': type.name,
      'title': title,
      'content': content,
      'sender': sender,
      'date': date?.toIso8601String(),
      'metadata': metadata,
    };
  }

  factory ProjectItemModel.fromEntity(ProjectItem entity) {
    return ProjectItemModel(
      id: entity.id,
      projectId: entity.projectId,
      type: entity.type,
      title: entity.title,
      content: entity.content,
      sender: entity.sender,
      date: entity.date,
      metadata: entity.metadata,
    );
  }
}
