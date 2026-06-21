enum PlanType { yearly, monthly, daily }

class Plan {
  final String id;
  final String title;
  final String description;
  final PlanType type;
  final DateTime date;
  final bool isCompleted;
  final int progress; // 0-100
  final DateTime createdAt;
  final DateTime? updatedAt;

  Plan({
    required this.id,
    required this.title,
    this.description = '',
    required this.type,
    required this.date,
    this.isCompleted = false,
    this.progress = 0,
    required this.createdAt,
    this.updatedAt,
  });

  Plan copyWith({
    String? id,
    String? title,
    String? description,
    PlanType? type,
    DateTime? date,
    bool? isCompleted,
    int? progress,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return Plan(
      id: id ?? this.id,
      title: title ?? this.title,
      description: description ?? this.description,
      type: type ?? this.type,
      date: date ?? this.date,
      isCompleted: isCompleted ?? this.isCompleted,
      progress: progress ?? this.progress,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}

class TimelineEntry {
  final DateTime date;
  final String title;
  final PlanType planType;
  final String? projectId;

  TimelineEntry({
    required this.date,
    required this.title,
    required this.planType,
    this.projectId,
  });
}
