enum PlantReminderType { watering, treatment, checkup, followUp }

enum PlantReminderFrequency { none, daily, weekly }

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
    this.repeatFrequency = PlantReminderFrequency.none,
    this.repeatDays = const [],
    this.isPaused = false,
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

  // Recurrence configuration.
  // Weekday values follow DateTime: Monday = 1, Sunday = 7.
  final PlantReminderFrequency repeatFrequency;
  final List<int> repeatDays;
  final bool isPaused;

  bool get isRecurring => repeatFrequency != PlantReminderFrequency.none;

  PlantReminder copyWith({
    String? plantId,
    String? plantName,
    PlantReminderType? type,
    String? title,
    String? notes,
    DateTime? scheduledAt,
    bool? isCompleted,
    DateTime? completedAt,
    bool clearCompletedAt = false,
    PlantReminderFrequency? repeatFrequency,
    List<int>? repeatDays,
    bool? isPaused,
  }) {
    return PlantReminder(
      id: id,
      plantId: plantId ?? this.plantId,
      plantName: plantName ?? this.plantName,
      type: type ?? this.type,
      title: title ?? this.title,
      notes: notes ?? this.notes,
      scheduledAt: scheduledAt ?? this.scheduledAt,
      createdAt: createdAt,
      isCompleted: isCompleted ?? this.isCompleted,
      completedAt: clearCompletedAt ? null : completedAt ?? this.completedAt,
      repeatFrequency: repeatFrequency ?? this.repeatFrequency,
      repeatDays: repeatDays ?? this.repeatDays,
      isPaused: isPaused ?? this.isPaused,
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
      'repeatFrequency': repeatFrequency.name,
      'repeatDays': repeatDays,
      'isPaused': isPaused,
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

    // Missing recurrence fields mean this is an older one-time reminder.
    final repeatFrequencyName = json['repeatFrequency'] ?? 'none';
    final repeatDaysValue = json['repeatDays'] ?? const [];
    final isPaused = json['isPaused'] ?? false;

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
        (completedAtValue != null && completedAtValue is! String) ||
        repeatFrequencyName is! String ||
        repeatDaysValue is! List ||
        isPaused is! bool) {
      throw const FormatException('Invalid plant reminder data.');
    }

    final type = PlantReminderType.values.where(
      (value) => value.name == typeName,
    );

    final frequency = PlantReminderFrequency.values.where(
      (value) => value.name == repeatFrequencyName,
    );

    if (type.isEmpty || frequency.isEmpty) {
      throw const FormatException('Invalid plant reminder type or frequency.');
    }

    final repeatDays = <int>[];

    for (final day in repeatDaysValue) {
      if (day is! int || day < 1 || day > 7) {
        throw const FormatException('Invalid recurring reminder weekday.');
      }

      if (!repeatDays.contains(day)) {
        repeatDays.add(day);
      }
    }

    if (frequency.first == PlantReminderFrequency.weekly &&
        repeatDays.isEmpty) {
      throw const FormatException(
        'Weekly reminders must contain at least one weekday.',
      );
    }

    if (frequency.first != PlantReminderFrequency.weekly &&
        repeatDays.isNotEmpty) {
      throw const FormatException(
        'Weekdays can only be specified for weekly reminders.',
      );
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
      repeatFrequency: frequency.first,
      repeatDays: repeatDays,
      isPaused: isPaused,
    );
  }
}
