import '../../domain/entities/plan.dart';

class PlanModel extends Plan {
  PlanModel({
    required super.id,
    required super.title,
    super.description,
    required super.type,
    required super.date,
    super.isCompleted,
    super.progress,
    required super.createdAt,
    super.updatedAt,
  });

  factory PlanModel.fromJson(Map<String, dynamic> json) {
    return PlanModel(
      id: json['id'] as String,
      title: json['title'] as String,
      description: json['description'] as String? ?? '',
      type: PlanType.values.firstWhere(
        (e) => e.name == json['type'],
        orElse: () => PlanType.daily,
      ),
      date: DateTime.parse(json['date'] as String),
      isCompleted: json['isCompleted'] as bool? ?? false,
      progress: json['progress'] as int? ?? 0,
      createdAt: DateTime.parse(json['createdAt'] as String),
      updatedAt: json['updatedAt'] != null
          ? DateTime.parse(json['updatedAt'] as String)
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'description': description,
      'type': type.name,
      'date': date.toIso8601String(),
      'isCompleted': isCompleted,
      'progress': progress,
      'createdAt': createdAt.toIso8601String(),
      'updatedAt': updatedAt?.toIso8601String(),
    };
  }

  factory PlanModel.fromEntity(Plan entity) {
    return PlanModel(
      id: entity.id,
      title: entity.title,
      description: entity.description,
      type: entity.type,
      date: entity.date,
      isCompleted: entity.isCompleted,
      progress: entity.progress,
      createdAt: entity.createdAt,
      updatedAt: entity.updatedAt,
    );
  }
}
