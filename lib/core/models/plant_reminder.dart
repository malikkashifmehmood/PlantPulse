enum PlantReminderType { watering, treatment, checkup, followUp }

class PlantReminder {
  const PlantReminder({
    required this.id,
    required this.plantId,
    required this.plantName,
    required this.type,
    required this.title,
    required this.scheduledAt,
    required this.createdAt,
    this.notes = '',
    this.isCompleted = false,
    this.completedAt,
  });

  final String id;
  final String plantId;
  final String plantName;
  final PlantReminderType type;
  final String title;
  final String notes;
  final DateTime scheduledAt;
  final DateTime createdAt;
  final bool isCompleted;
  final DateTime? completedAt;

  PlantReminder copyWith({
    String? title,
    String? notes,
    DateTime? scheduledAt,
    bool? isCompleted,
    DateTime? completedAt,
    bool clearCompletedAt = false,
  }) {
    return PlantReminder(
      id: id,
      plantId: plantId,
      plantName: plantName,
      type: type,
      title: title ?? this.title,
      notes: notes ?? this.notes,
      scheduledAt: scheduledAt ?? this.scheduledAt,
      createdAt: createdAt,
      isCompleted: isCompleted ?? this.isCompleted,
      completedAt: clearCompletedAt ? null : completedAt ?? this.completedAt,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'plantId': plantId,
      'plantName': plantName,
      'type': type.name,
      'title': title,
      'notes': notes,
      'scheduledAt': scheduledAt.toIso8601String(),
      'createdAt': createdAt.toIso8601String(),
      'isCompleted': isCompleted,
      'completedAt': completedAt?.toIso8601String(),
    };
  }

  factory PlantReminder.fromJson(Map<String, dynamic> json) {
    final id = json['id'];
    final plantId = json['plantId'];
    final plantName = json['plantName'];
    final typeName = json['type'];
    final title = json['title'];
    final notes = json['notes'];
    final scheduledAtValue = json['scheduledAt'];
    final createdAtValue = json['createdAt'];
    final isCompleted = json['isCompleted'];
    final completedAtValue = json['completedAt'];

    if (id is! String ||
        id.trim().isEmpty ||
        plantId is! String ||
        plantId.trim().isEmpty ||
        plantName is! String ||
        typeName is! String ||
        title is! String ||
        title.trim().isEmpty ||
        notes is! String ||
        scheduledAtValue is! String ||
        createdAtValue is! String ||
        isCompleted is! bool ||
        (completedAtValue != null && completedAtValue is! String)) {
      throw const FormatException('Invalid plant reminder data.');
    }

    final type = PlantReminderType.values.where(
      (value) => value.name == typeName,
    );

    if (type.isEmpty) {
      throw const FormatException('Invalid plant reminder type.');
    }

    final scheduledAt = DateTime.tryParse(scheduledAtValue);
    final createdAt = DateTime.tryParse(createdAtValue);
    final completedAt =
        completedAtValue == null
            ? null
            : DateTime.tryParse(completedAtValue as String);

    if (scheduledAt == null ||
        createdAt == null ||
        (completedAtValue != null && completedAt == null)) {
      throw const FormatException('Invalid plant reminder date.');
    }

    return PlantReminder(
      id: id,
      plantId: plantId,
      plantName: plantName,
      type: type.first,
      title: title,
      notes: notes,
      scheduledAt: scheduledAt,
      createdAt: createdAt,
      isCompleted: isCompleted,
      completedAt: completedAt,
    );
  }
}
