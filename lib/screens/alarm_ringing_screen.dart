import 'dart:async';
import 'package:alarm/alarm.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../models/todo_item.dart';
import '../services/alarm_service.dart';
import '../state/ordina_store.dart';
import '../theme/ordina_theme.dart';
import '../utils/formatters.dart';
import '../widgets/ordina_components.dart';

/// Full-screen alarm overlay shown whenever a scheduled alarm rings (or in preview mode).
class AlarmRingingScreen extends StatefulWidget {
  const AlarmRingingScreen({
    super.key,
    this.alarmSettings,
    this.previewTodo,
  });

  final AlarmSettings? alarmSettings;
  final TodoItem? previewTodo;

  @override
  State<AlarmRingingScreen> createState() => _AlarmRingingScreenState();
}

class _AlarmRingingScreenState extends State<AlarmRingingScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _pulseCtrl;
  Timer? _clockTimer;
  StreamSubscription<AlarmSettings?>? _ringSub;
  DateTime _now = DateTime.now();
  bool _isClosing = false;

  @override
  void initState() {
    super.initState();
    _pulseCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1100),
    )..repeat(reverse: true);
    _clockTimer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (mounted) setState(() => _now = DateTime.now());
    });
    if (widget.alarmSettings != null) {
      _ringSub = AlarmService.instance.ringingStream.listen((active) {
        if (!mounted || _isClosing) return;
        if (active == null || active.id != widget.alarmSettings!.id) {
          _isClosing = true;
          Navigator.of(context).maybePop();
        }
      });
    }
  }

  @override
  void dispose() {
    _ringSub?.cancel();
    _pulseCtrl.dispose();
    _clockTimer?.cancel();
    super.dispose();
  }

  Future<void> _snooze() async {
    if (_isClosing) return;
    _isClosing = true;
    final store = context.read<OrdinaStore>();
    if (widget.alarmSettings != null) {
      await store.snoozeRingingAlarm(widget.alarmSettings!);
    }
    if (!mounted) return;
    showOrdinaToast(context, 'Alarm ditunda 5 menit');
    Navigator.of(context).pop();
  }

  Future<void> _dismiss({required bool markDone}) async {
    if (_isClosing) return;
    _isClosing = true;
    final store = context.read<OrdinaStore>();
    if (widget.alarmSettings != null) {
      await store.dismissRingingAlarm(
        widget.alarmSettings!,
        markDone: markDone,
      );
    } else if (markDone && widget.previewTodo != null && !widget.previewTodo!.isDone) {
      await store.toggleTodoDone(widget.previewTodo!.id);
    }
    if (!mounted) return;
    showOrdinaToast(
      context,
      markDone ? 'Alarm dimatikan & tugas ditandai selesai' : 'Alarm dimatikan',
    );
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final store = context.watch<OrdinaStore>();
    final matchedTodo = widget.previewTodo ??
        (widget.alarmSettings != null
            ? (store.todoById(widget.alarmSettings!.payload) ??
                store.todoByAlarmId(widget.alarmSettings!.id))
            : null);

    final title = matchedTodo?.title ??
        widget.alarmSettings?.notificationSettings.title.replaceFirst('⏰ ', '') ??
        'Pengingat OrdinaApp';
    final note = matchedTodo?.note.isNotEmpty == true
        ? matchedTodo!.note
        : (widget.alarmSettings?.notificationSettings.body ??
            'Waktunya menyelesaikan tugas terjadwalmu.');

    return Scaffold(
      body: Container(
        width: double.infinity,
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              Color(0xFF1D157A),
              Color(0xFF3525CD),
              Color(0xFF0B1C30),
            ],
          ),
        ),
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 32),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 6,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.16),
                        borderRadius: BorderRadius.circular(999),
                      ),
                      child: Text(
                        'PENGINGAT ALARM ORDINA',
                        style: OrdinaTypography.labelSm(color: Colors.white)
                            .copyWith(letterSpacing: 1.2),
                      ),
                    ),
                    const SizedBox(height: 16),
                    Text(
                      OrdinaFormatters.formatTime(_now),
                      style: OrdinaTypography.displayLg(color: Colors.white)
                          .copyWith(fontSize: 56, height: 1.05),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      OrdinaFormatters.formatFullDate(_now),
                      style: OrdinaTypography.bodyMd(
                        color: Colors.white.withValues(alpha: 0.8),
                      ),
                    ),
                  ],
                ),

                // Pulsing Alarm Visual + Task Details
                Column(
                  children: [
                    AnimatedBuilder(
                      animation: _pulseCtrl,
                      builder: (context, child) {
                        final scale = 1.0 + (_pulseCtrl.value * 0.14);
                        return Transform.scale(scale: scale, child: child);
                      },
                      child: Container(
                        width: 112,
                        height: 112,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: Colors.white.withValues(alpha: 0.14),
                          border: Border.all(
                            color: OrdinaColors.secondaryContainer,
                            width: 2.5,
                          ),
                        ),
                        child: const Icon(
                          Icons.alarm_on_rounded,
                          size: 54,
                          color: OrdinaColors.secondaryContainer,
                        ),
                      ),
                    ),
                    const SizedBox(height: 28),
                    Text(
                      title,
                      textAlign: TextAlign.center,
                      style: OrdinaTypography.displayLgMobile(
                        color: Colors.white,
                      ),
                    ),
                    const SizedBox(height: 10),
                    Text(
                      note,
                      textAlign: TextAlign.center,
                      style: OrdinaTypography.bodyLg(
                        color: Colors.white.withValues(alpha: 0.85),
                      ),
                    ),
                  ],
                ),

                // Action Buttons
                Column(
                  children: [
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton.icon(
                        onPressed: () => _dismiss(markDone: true),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: OrdinaColors.secondaryContainer,
                          foregroundColor: OrdinaColors.onSecondaryContainer,
                          padding: const EdgeInsets.symmetric(vertical: 16),
                          shape: const StadiumBorder(),
                          elevation: 0,
                        ),
                        icon: const Icon(Icons.check_circle_rounded),
                        label: Text(
                          'Tandai Selesai & Matikan',
                          style: OrdinaTypography.labelLg(
                            color: OrdinaColors.onSecondaryContainer,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Expanded(
                          child: OutlinedButton.icon(
                            onPressed: _snooze,
                            style: OutlinedButton.styleFrom(
                              foregroundColor: Colors.white,
                              side: BorderSide(
                                color: Colors.white.withValues(alpha: 0.45),
                              ),
                              padding: const EdgeInsets.symmetric(vertical: 14),
                              shape: const StadiumBorder(),
                            ),
                            icon: const Icon(Icons.snooze_rounded, size: 18),
                            label: Text(
                              'Tunda 5 Mnt',
                              style:
                                  OrdinaTypography.labelLg(color: Colors.white),
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: TextButton.icon(
                            onPressed: () => _dismiss(markDone: false),
                            style: TextButton.styleFrom(
                              backgroundColor: Colors.white.withValues(alpha: 0.14),
                              foregroundColor: Colors.white,
                              padding: const EdgeInsets.symmetric(vertical: 14),
                              shape: const StadiumBorder(),
                            ),
                            icon: const Icon(Icons.alarm_off_rounded, size: 18),
                            label: Text(
                              'Matikan',
                              style:
                                  OrdinaTypography.labelLg(color: Colors.white),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
