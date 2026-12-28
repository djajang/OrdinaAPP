enum TodoRecurrence { once, daily, weekly, monthly, yearly, custom }

enum TodoRepeatUnit { days, weeks, months }

enum TodoPriority { low, medium, high }

class TodoItem {
  const TodoItem({
    required this.id,
    required this.alarmId,
    required this.title,
    this.note = '',
    this.hasReminder = true,
    this.isAlarmMode = true,
    required this.scheduledAt,
    this.recurrence = TodoRecurrence.once,
    this.weekdays = const [],
    this.repeatInterval = 1,
    this.repeatUnit = TodoRepeatUnit.days,
    this.priority = TodoPriority.medium,
    this.isDone = false,
    this.completedAt,
    this.tag,
    this.iconKey,
    required this.createdAt,
  });

  final String id;
  final int alarmId;
  final String title;
  final String note;
  final bool hasReminder;
  final bool isAlarmMode;
  final DateTime scheduledAt;
  final TodoRecurrence recurrence;
  /// ISO weekday integers: 1 = Senin .. 7 = Minggu.
  final List<int> weekdays;
  /// Interval for [TodoRecurrence.custom], e.g. `4` for "Setiap 4 hari".
  final int repeatInterval;
  /// Unit for [TodoRecurrence.custom] (`days`, `weeks`, `months`).
  final TodoRepeatUnit repeatUnit;
  final TodoPriority priority;
  final bool isDone;
  final DateTime? completedAt;
  final String? tag;
  final String? iconKey;
  final DateTime createdAt;

  bool get isRecurring => recurrence != TodoRecurrence.once;

  String get repeatUnitLabel {
    switch (repeatUnit) {
      case TodoRepeatUnit.days:
        return 'hari';
      case TodoRepeatUnit.weeks:
        return 'minggu';
      case TodoRepeatUnit.months:
        return 'bulan';
    }
  }

  String get recurrenceLabel {
    switch (recurrence) {
      case TodoRecurrence.once:
        return 'Sekali';
      case TodoRecurrence.daily:
        return 'Harian';
      case TodoRecurrence.weekly:
        return 'Mingguan';
      case TodoRecurrence.monthly:
        return 'Bulanan';
      case TodoRecurrence.yearly:
        return 'Tahunan';
      case TodoRecurrence.custom:
        final n = repeatInterval < 1 ? 1 : repeatInterval;
        return 'Per $n $repeatUnitLabel';
    }
  }

  String get customIntervalDescription {
    final n = repeatInterval < 1 ? 1 : repeatInterval;
    return 'Setiap $n $repeatUnitLabel';
  }

  String get priorityLabel {
    switch (priority) {
      case TodoPriority.low:
        return 'Rendah';
      case TodoPriority.medium:
        return 'Sedang';
      case TodoPriority.high:
        return 'Penting';
    }
  }

  int get priorityWeight {
    switch (priority) {
      case TodoPriority.high:
        return 3;
      case TodoPriority.medium:
        return 2;
      case TodoPriority.low:
        return 1;
    }
  }

  TodoItem copyWith({
    String? id,
    int? alarmId,
    String? title,
    String? note,
    bool? hasReminder,
    bool? isAlarmMode,
    DateTime? scheduledAt,
    TodoRecurrence? recurrence,
    List<int>? weekdays,
    int? repeatInterval,
    TodoRepeatUnit? repeatUnit,
    TodoPriority? priority,
    bool? isDone,
    DateTime? completedAt,
    String? tag,
    String? iconKey,
    DateTime? createdAt,
  }) {
    return TodoItem(
      id: id ?? this.id,
      alarmId: alarmId ?? this.alarmId,
      title: title ?? this.title,
      note: note ?? this.note,
      hasReminder: hasReminder ?? this.hasReminder,
      isAlarmMode: isAlarmMode ?? this.isAlarmMode,
      scheduledAt: scheduledAt ?? this.scheduledAt,
      recurrence: recurrence ?? this.recurrence,
      weekdays: weekdays ?? this.weekdays,
      repeatInterval: repeatInterval ?? this.repeatInterval,
      repeatUnit: repeatUnit ?? this.repeatUnit,
      priority: priority ?? this.priority,
      isDone: isDone ?? this.isDone,
      completedAt: completedAt ?? this.completedAt,
      tag: tag ?? this.tag,
      iconKey: iconKey ?? this.iconKey,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'alarmId': alarmId,
        'title': title,
        'note': note,
        'hasReminder': hasReminder,
        'isAlarmMode': isAlarmMode,
        'scheduledAt': scheduledAt.toIso8601String(),
        'recurrence': recurrence.name,
        'weekdays': weekdays,
        'repeatInterval': repeatInterval,
        'repeatUnit': repeatUnit.name,
        'priority': priority.name,
        'isDone': isDone,
        'completedAt': completedAt?.toIso8601String(),
        'tag': tag,
        'iconKey': iconKey,
        'createdAt': createdAt.toIso8601String(),
      };

  factory TodoItem.fromJson(Map<String, dynamic> json) {
    return TodoItem(
      id: json['id'] as String? ?? 'todo_0',
      alarmId: (json['alarmId'] as num?)?.toInt() ?? 1001,
      title: json['title'] as String? ?? 'Tugas',
      note: json['note'] as String? ?? '',
      hasReminder: json['hasReminder'] as bool? ?? true,
      isAlarmMode: json['isAlarmMode'] as bool? ?? true,
      scheduledAt: DateTime.tryParse(json['scheduledAt'] as String? ?? '') ??
          DateTime.now(),
      recurrence: TodoRecurrence.values.firstWhere(
        (e) => e.name == json['recurrence'],
        orElse: () => TodoRecurrence.once,
      ),
      weekdays: (json['weekdays'] as List<dynamic>?)
              ?.map((e) => (e as num).toInt())
              .toList() ??
          const [],
      repeatInterval: ((json['repeatInterval'] as num?)?.toInt() ?? 1).clamp(1, 365),
      repeatUnit: TodoRepeatUnit.values.firstWhere(
        (e) => e.name == json['repeatUnit'],
        orElse: () => TodoRepeatUnit.days,
      ),
      priority: TodoPriority.values.firstWhere(
        (e) => e.name == json['priority'],
        orElse: () => TodoPriority.medium,
      ),
      isDone: json['isDone'] as bool? ?? false,
      completedAt: json['completedAt'] != null
          ? DateTime.tryParse(json['completedAt'] as String)
          : null,
      tag: json['tag'] as String?,
      iconKey: json['iconKey'] as String?,
      createdAt: DateTime.tryParse(json['createdAt'] as String? ?? '') ??
          DateTime.now(),
    );
  }
}
