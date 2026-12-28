import 'dart:async';
import 'package:alarm/alarm.dart';
import 'package:flutter/foundation.dart';
import 'package:permission_handler/permission_handler.dart';

import '../models/todo_item.dart';

class AlarmService {
  AlarmService._();
  static final AlarmService instance = AlarmService._();

  bool _initialized = false;
  AlarmSettings? _currentRinging;
  final StreamController<AlarmSettings?> _ringingController =
      StreamController<AlarmSettings?>.broadcast();
  StreamSubscription<dynamic>? _ringingSub;

  AlarmSettings? get currentRinging => _currentRinging;
  Stream<AlarmSettings?> get ringingStream => _ringingController.stream;

  /// Can be set to false in widget/unit tests where native Pigeon alarm
  /// platform channels are not registered.
  bool platformAlarmsEnabled = true;

  bool get isMobileSupported =>
      platformAlarmsEnabled &&
      !kIsWeb &&
      (defaultTargetPlatform == TargetPlatform.android ||
          defaultTargetPlatform == TargetPlatform.iOS);

  Future<void> init() async {
    if (_initialized || !isMobileSupported) return;
    try {
      await Alarm.init();
      _ringingSub = Alarm.ringing.listen((alarmSet) {
        _currentRinging =
            alarmSet.alarms.isNotEmpty ? alarmSet.alarms.first : null;
        _ringingController.add(_currentRinging);
      });
      _initialized = true;
    } catch (e) {
      debugPrint('AlarmService init skipped/error: $e');
    }
  }

  Future<void> requestPermissions() async {
    if (!isMobileSupported) return;
    try {
      final notifStatus = await Permission.notification.status;
      if (notifStatus.isDenied) {
        await Permission.notification.request();
      }
      if (defaultTargetPlatform == TargetPlatform.android) {
        final exactStatus = await Permission.scheduleExactAlarm.status;
        if (exactStatus.isDenied) {
          await Permission.scheduleExactAlarm.request();
        }
      }
    } catch (e) {
      debugPrint('AlarmService permission check error: $e');
    }
  }

  /// Calculates the next upcoming trigger time for a todo item (supports recurring schedules).
  static DateTime? computeNextTrigger(TodoItem todo, {DateTime? now}) {
    if (!todo.hasReminder || todo.isDone) return null;
    final ref = now ?? DateTime.now();
    final base = todo.scheduledAt;

    if (todo.recurrence == TodoRecurrence.once) {
      return base.isAfter(ref) ? base : null;
    }

    if (todo.recurrence == TodoRecurrence.daily) {
      var candidate = DateTime(
        ref.year,
        ref.month,
        ref.day,
        base.hour,
        base.minute,
      );
      if (!candidate.isAfter(ref)) {
        candidate = candidate.add(const Duration(days: 1));
      }
      return candidate.isBefore(base) ? base : candidate;
    }

    if (todo.recurrence == TodoRecurrence.weekly) {
      final days = todo.weekdays.isEmpty ? [base.weekday] : todo.weekdays;
      for (int offset = 0; offset <= 14; offset++) {
        final d = ref.add(Duration(days: offset));
        if (days.contains(d.weekday)) {
          final candidate = DateTime(d.year, d.month, d.day, base.hour, base.minute);
          if (candidate.isAfter(ref)) {
            return candidate;
          }
        }
      }
      return null;
    }

    if (todo.recurrence == TodoRecurrence.monthly) {
      var year = ref.year;
      var month = ref.month;
      for (int i = 0; i < 24; i++) {
        final maxDay = DateTime(year, month + 1, 0).day;
        final day = base.day.clamp(1, maxDay);
        final candidate = DateTime(year, month, day, base.hour, base.minute);
        if (candidate.isAfter(ref)) return candidate;
        month++;
        if (month > 12) {
          month = 1;
          year++;
        }
      }
      return null;
    }

    if (todo.recurrence == TodoRecurrence.yearly) {
      var year = ref.year;
      for (int i = 0; i < 5; i++) {
        final maxDay = DateTime(year, base.month + 1, 0).day;
        final day = base.day.clamp(1, maxDay);
        final candidate = DateTime(year, base.month, day, base.hour, base.minute);
        if (candidate.isAfter(ref)) return candidate;
        year++;
      }
      return null;
    }

    if (todo.recurrence == TodoRecurrence.custom) {
      final interval = todo.repeatInterval < 1 ? 1 : todo.repeatInterval;
      if (base.isAfter(ref)) return base;

      if (todo.repeatUnit == TodoRepeatUnit.days ||
          todo.repeatUnit == TodoRepeatUnit.weeks) {
        final stepDays = todo.repeatUnit == TodoRepeatUnit.weeks
            ? interval * 7
            : interval;
        final baseDay = DateTime(base.year, base.month, base.day);
        final refDay = DateTime(ref.year, ref.month, ref.day);
        final elapsedDays = refDay.difference(baseDay).inDays;
        var steps = elapsedDays <= 0 ? 0 : (elapsedDays ~/ stepDays);
        var candidateDay = baseDay.add(Duration(days: steps * stepDays));
        var candidate = DateTime(
          candidateDay.year,
          candidateDay.month,
          candidateDay.day,
          base.hour,
          base.minute,
        );
        while (!candidate.isAfter(ref)) {
          steps++;
          candidateDay = baseDay.add(Duration(days: steps * stepDays));
          candidate = DateTime(
            candidateDay.year,
            candidateDay.month,
            candidateDay.day,
            base.hour,
            base.minute,
          );
        }
        return candidate;
      }

      if (todo.repeatUnit == TodoRepeatUnit.months) {
        final monthsElapsed =
            (ref.year - base.year) * 12 + (ref.month - base.month);
        var steps = monthsElapsed <= 0 ? 0 : (monthsElapsed ~/ interval);
        for (int guard = 0; guard < 120; guard++) {
          final totalMonths = (base.month - 1) + (steps * interval);
          final year = base.year + (totalMonths ~/ 12);
          final month = (totalMonths % 12) + 1;
          final maxDay = DateTime(year, month + 1, 0).day;
          final day = base.day.clamp(1, maxDay);
          final candidate = DateTime(year, month, day, base.hour, base.minute);
          if (candidate.isAfter(ref)) return candidate;
          steps++;
        }
      }
    }

    return null;
  }

  Future<bool> scheduleForTodo(
    TodoItem todo, {
    required bool soundAndVibrate,
    required bool notificationsEnabled,
  }) async {
    if (!isMobileSupported) return false;
    await init();

    if (!notificationsEnabled || !todo.hasReminder || todo.isDone) {
      await cancelAlarm(todo.alarmId);
      return false;
    }

    final triggerTime = computeNextTrigger(todo);
    if (triggerTime == null) {
      await cancelAlarm(todo.alarmId);
      return false;
    }

    try {
      final settings = AlarmSettings(
        id: todo.alarmId,
        dateTime: triggerTime,
        assetAudioPath: 'assets/sounds/alarm_ring.wav',
        loopAudio: todo.isAlarmMode,
        vibrate: soundAndVibrate,
        androidFullScreenIntent: todo.isAlarmMode,
        androidAlarmClock: todo.isAlarmMode,
        androidSnoozeDuration: const Duration(minutes: 5),
        volumeSettings: soundAndVibrate
            ? VolumeSettings.fade(
                fadeDuration: const Duration(seconds: 3),
                volume: 0.9,
              )
            : const VolumeSettings.fixed(volume: 0.0),
        notificationSettings: NotificationSettings(
          title: '⏰ ${todo.title}',
          body: todo.note.isNotEmpty
              ? todo.note
              : 'Pengingat OrdinaApp (${todo.recurrenceLabel})',
          stopButton: 'Matikan',
          androidSnoozeButton: 'Tunda 5 mnt',
        ),
        payload: todo.id,
      );

      return await Alarm.set(alarmSettings: settings);
    } catch (e) {
      debugPrint('Failed to schedule alarm ${todo.alarmId}: $e');
      return false;
    }
  }

  Future<bool> scheduleTestAlarm({
    required int alarmId,
    required String title,
    required String body,
    required bool soundAndVibrate,
    Duration delay = const Duration(seconds: 5),
    String? todoId,
  }) async {
    if (!isMobileSupported) return false;
    await init();
    await requestPermissions();

    try {
      final settings = AlarmSettings(
        id: alarmId,
        dateTime: DateTime.now().add(delay),
        assetAudioPath: 'assets/sounds/alarm_ring.wav',
        loopAudio: true,
        vibrate: soundAndVibrate,
        androidFullScreenIntent: true,
        androidAlarmClock: true,
        androidSnoozeDuration: const Duration(minutes: 5),
        volumeSettings: soundAndVibrate
            ? VolumeSettings.fade(
                fadeDuration: const Duration(seconds: 2),
                volume: 0.85,
              )
            : const VolumeSettings.fixed(volume: 0.0),
        notificationSettings: NotificationSettings(
          title: '⏰ $title',
          body: body,
          stopButton: 'Matikan',
          androidSnoozeButton: 'Tunda 5 mnt',
        ),
        payload: todoId,
      );
      return await Alarm.set(alarmSettings: settings);
    } catch (e) {
      debugPrint('Failed to schedule test alarm: $e');
      return false;
    }
  }

  Future<void> snoozeAlarm(
    AlarmSettings current, {
    Duration duration = const Duration(minutes: 5),
  }) async {
    if (!isMobileSupported) return;
    try {
      await Alarm.stop(current.id);
      await Alarm.set(
        alarmSettings: current.copyWith(
          dateTime: DateTime.now().add(duration),
        ),
      );
    } catch (e) {
      debugPrint('Failed to snooze alarm: $e');
    }
  }

  Future<void> cancelAlarm(int alarmId) async {
    if (!isMobileSupported) return;
    try {
      await Alarm.stop(alarmId);
    } catch (e) {
      debugPrint('Failed to cancel alarm $alarmId: $e');
    }
  }

  Future<void> syncAllAlarms(
    List<TodoItem> todos, {
    required bool soundAndVibrate,
    required bool notificationsEnabled,
  }) async {
    if (!isMobileSupported) return;
    for (final todo in todos) {
      await scheduleForTodo(
        todo,
        soundAndVibrate: soundAndVibrate,
        notificationsEnabled: notificationsEnabled,
      );
    }
  }

  void dispose() {
    _ringingSub?.cancel();
    _ringingController.close();
  }
}
