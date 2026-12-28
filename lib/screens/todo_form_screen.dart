import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../models/todo_item.dart';
import '../state/ordina_store.dart';
import '../theme/ordina_theme.dart';
import '../utils/formatters.dart';
import '../widgets/ordina_components.dart';
import '../widgets/ordina_tour_overlay.dart';

class TodoFormScreen extends StatefulWidget {
  const TodoFormScreen({super.key, this.existing});

  final TodoItem? existing;

  @override
  State<TodoFormScreen> createState() => _TodoFormScreenState();
}

class _TodoFormScreenState extends State<TodoFormScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _titleCtrl;
  late final TextEditingController _noteCtrl;

  late bool _hasReminder;
  late bool _isAlarmMode;
  late DateTime _selectedDate;
  late TimeOfDay _selectedTime;
  late TodoRecurrence _recurrence;
  late Set<int> _weekdays;
  late int _repeatInterval;
  late TodoRepeatUnit _repeatUnit;
  late final TextEditingController _intervalCtrl;
  late TodoPriority _priority;
  final _titleCardKey = GlobalKey();
  final _alarmCardKey = GlobalKey();
  final _recurrenceCardKey = GlobalKey();
  final _priorityCardKey = GlobalKey();

  bool get _isEdit => widget.existing != null;

  @override
  void initState() {
    super.initState();
    final ex = widget.existing;
    final defaultTime = DateTime.now().add(const Duration(hours: 1));
    _titleCtrl = TextEditingController(text: ex?.title ?? '');
    _noteCtrl = TextEditingController(text: ex?.note ?? '');
    _hasReminder = ex?.hasReminder ?? true;
    _isAlarmMode = ex?.isAlarmMode ?? true;
    _selectedDate = ex?.scheduledAt ?? defaultTime;
    _selectedTime = TimeOfDay.fromDateTime(ex?.scheduledAt ?? defaultTime);
    _recurrence = ex?.recurrence ?? TodoRecurrence.once;
    _weekdays = (ex?.weekdays.isNotEmpty ?? false)
        ? ex!.weekdays.toSet()
        : {1, 4};
    _repeatInterval = ex?.repeatInterval ?? 4;
    _repeatUnit = ex?.repeatUnit ?? TodoRepeatUnit.days;
    _intervalCtrl = TextEditingController(text: '$_repeatInterval');
    _priority = ex?.priority ?? TodoPriority.medium;
  }

  @override
  void dispose() {
    _titleCtrl.dispose();
    _noteCtrl.dispose();
    _intervalCtrl.dispose();
    super.dispose();
  }

  void _setInterval(int value) {
    final clamped = value.clamp(1, 365);
    setState(() {
      _repeatInterval = clamped;
      _intervalCtrl.text = '$clamped';
    });
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime(2024),
      lastDate: DateTime(2035),
    );
    if (picked != null) {
      setState(() => _selectedDate = picked);
    }
  }

  Future<void> _pickTime() async {
    final picked = await showTimePicker(
      context: context,
      initialTime: _selectedTime,
      builder: (context, child) => MediaQuery(
        data: MediaQuery.of(context).copyWith(alwaysUse24HourFormat: true),
        child: child!,
      ),
    );
    if (picked != null) {
      setState(() => _selectedTime = picked);
    }
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;

    final store = context.read<OrdinaStore>();
    final scheduledAt = DateTime(
      _selectedDate.year,
      _selectedDate.month,
      _selectedDate.day,
      _selectedTime.hour,
      _selectedTime.minute,
    );

    final sortedWeekdays = _weekdays.toList()..sort();

    final todo = TodoItem(
      id: widget.existing?.id ?? 'todo_${DateTime.now().millisecondsSinceEpoch}',
      alarmId: widget.existing?.alarmId ?? store.nextAlarmId(),
      title: _titleCtrl.text.trim(),
      note: _noteCtrl.text.trim(),
      hasReminder: _hasReminder,
      isAlarmMode: _hasReminder && _isAlarmMode,
      scheduledAt: scheduledAt,
      recurrence: _recurrence,
      weekdays: _recurrence == TodoRecurrence.weekly ? sortedWeekdays : const [],
      repeatInterval: _recurrence == TodoRecurrence.custom ? _repeatInterval : 1,
      repeatUnit: _repeatUnit,
      priority: _priority,
      isDone: widget.existing?.isDone ?? false,
      completedAt: widget.existing?.completedAt,
      tag: widget.existing?.tag,
      iconKey: widget.existing?.iconKey ??
          (_recurrence == TodoRecurrence.once ? null : 'event_repeat'),
      createdAt: widget.existing?.createdAt ?? DateTime.now(),
    );

    await store.saveTodo(todo, isEdit: _isEdit);
    if (!mounted) return;
    showOrdinaToast(
      context,
      _hasReminder && _isAlarmMode
          ? 'Tugas & alarm pengingat berhasil disimpan'
          : 'Tugas berhasil disimpan',
    );
    Navigator.of(context).pop(todo);
  }

  @override
  Widget build(BuildContext context) {
    final store = context.watch<OrdinaStore>();
    final cs = Theme.of(context).colorScheme;
    final formattedTime =
        '${_selectedTime.hour.toString().padLeft(2, '0')}:${_selectedTime.minute.toString().padLeft(2, '0')}';
    final showTour = !_isEdit &&
        store.shouldShowTour(OrdinaTourIds.tambahTodo);

    return ProcessTourWrapper(
      showTour: showTour,
      tourTitle: 'Tur Tambah Tugas & Alarm',
      onFinish: () => store.markTourSeen(OrdinaTourIds.tambahTodo),
      steps: [
        TourStepItem(
          targetKey: _titleCardKey,
          title: 'Nama Tugas & Catatan',
          description:
              'Tulis judul tugas atau pengingatmu beserta catatan singkat yang akan ikut tampil saat alarm berbunyi.',
          icon: Icons.edit_note_rounded,
          highlightRadius: OrdinaRadii.lg,
        ),
        TourStepItem(
          targetKey: _alarmCardKey,
          title: 'Pengingat & Mode Alarm Berbunyi',
          description:
              'Pilih tanggal & jam, lalu aktifkan "Mode Alarm Berbunyi" agar HP berbunyi nyaring terus-menerus & tampil layar penuh.',
          icon: Icons.alarm_on_rounded,
          highlightRadius: OrdinaRadii.lg,
        ),
        TourStepItem(
          targetKey: _recurrenceCardKey,
          title: 'Jadwal Berulang Periodik',
          description:
              'Atur tugas rutin sekali jalan, Harian, Mingguan, Bulanan, Tahunan, atau Kustom (misal setiap 4 hari sekali).',
          icon: Icons.event_repeat_rounded,
          highlightRadius: OrdinaRadii.lg,
        ),
        TourStepItem(
          targetKey: _priorityCardKey,
          title: 'Prioritas Tugas',
          description:
              'Tandai tingkat prioritas Rendah, Sedang, atau Penting agar tugas krusial mudah dikenali di Beranda.',
          icon: Icons.flag_outlined,
          highlightRadius: OrdinaRadii.lg,
        ),
      ],
      child: Scaffold(
      backgroundColor: cs.surface,
      body: SafeArea(
        child: Column(
          children: [
            OrdinaTaskHeader(title: _isEdit ? 'Ubah Tugas' : 'Tambah To-Do'),
            Expanded(
              child: Form(
                key: _formKey,
                child: ListView(
                  padding: const EdgeInsets.fromLTRB(
                    OrdinaSpacing.pageMargin,
                    4,
                    OrdinaSpacing.pageMargin,
                    24,
                  ),
                  children: [
                    // Judul & Catatan
                    OrdinaCard(
                      key: _titleCardKey,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Nama Tugas atau Event',
                            style: OrdinaTypography.labelMd(
                              color: cs.onSurfaceVariant,
                            ),
                          ),
                          const SizedBox(height: 6),
                          TextFormField(
                            controller: _titleCtrl,
                            style: OrdinaTypography.titleMd(color: cs.onSurface),
                            decoration: const InputDecoration(
                              hintText: 'Contoh: Bayar listrik atau Olahraga',
                            ),
                            validator: (v) => (v == null || v.trim().isEmpty)
                                ? 'Nama tugas tidak boleh kosong'
                                : null,
                          ),
                          const SizedBox(height: 14),
                          Text(
                            'Catatan (opsional)',
                            style: OrdinaTypography.labelMd(
                              color: cs.onSurfaceVariant,
                            ),
                          ),
                          const SizedBox(height: 6),
                          TextFormField(
                            controller: _noteCtrl,
                            style: OrdinaTypography.bodyMd(color: cs.onSurface),
                            maxLines: 2,
                            decoration: const InputDecoration(
                              hintText: 'Tambahkan detail singkat...',
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 14),

                    // Pengingat & Alarm
                    OrdinaCard(
                      key: _alarmCardKey,
                      child: Column(
                        children: [
                          Row(
                            children: [
                              Container(
                                width: 40,
                                height: 40,
                                decoration: BoxDecoration(
                                  color: OrdinaColors.primaryTint,
                                  borderRadius:
                                      BorderRadius.circular(OrdinaRadii.sm),
                                ),
                                child: const Icon(
                                  Icons.alarm_rounded,
                                  color: OrdinaColors.primary,
                                  size: 20,
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      'Pengingat',
                                      style: OrdinaTypography.titleMd(
                                        color: cs.onSurface,
                                      ),
                                    ),
                                    Text(
                                      'Kirim notifikasi sesuai jadwal',
                                      style: OrdinaTypography.bodyMd(
                                        color: cs.onSurfaceVariant,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              OrdinaSwitch(
                                value: _hasReminder,
                                onChanged: (v) =>
                                    setState(() => _hasReminder = v),
                              ),
                            ],
                          ),
                          if (_hasReminder) ...[
                            const SizedBox(height: 14),
                            Divider(
                              color: cs.outlineVariant.withValues(alpha: 0.35),
                              height: 1,
                            ),
                            const SizedBox(height: 14),
                            Row(
                              children: [
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        'Mulai Tanggal',
                                        style: OrdinaTypography.labelMd(
                                          color: cs.onSurfaceVariant,
                                        ),
                                      ),
                                      const SizedBox(height: 6),
                                      InkWell(
                                        borderRadius: BorderRadius.circular(
                                          OrdinaRadii.sm,
                                        ),
                                        onTap: _pickDate,
                                        child: Container(
                                          padding: const EdgeInsets.symmetric(
                                            horizontal: 12,
                                            vertical: 11,
                                          ),
                                          decoration: BoxDecoration(
                                            color: cs.surface,
                                            borderRadius: BorderRadius.circular(
                                              OrdinaRadii.sm,
                                            ),
                                            border: Border.all(
                                              color: cs.outlineVariant
                                                  .withValues(alpha: 0.55),
                                            ),
                                          ),
                                          child: Row(
                                            children: [
                                              Icon(
                                                Icons.calendar_today_outlined,
                                                size: 16,
                                                color: cs.onSurfaceVariant,
                                              ),
                                              const SizedBox(width: 8),
                                              Expanded(
                                                child: Text(
                                                  OrdinaFormatters
                                                      .formatDateShort(
                                                    _selectedDate,
                                                  ),
                                                  style:
                                                      OrdinaTypography.bodyMd(
                                                    color: cs.onSurface,
                                                  ),
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        'Jam Pengingat',
                                        style: OrdinaTypography.labelMd(
                                          color: cs.onSurfaceVariant,
                                        ),
                                      ),
                                      const SizedBox(height: 6),
                                      InkWell(
                                        borderRadius: BorderRadius.circular(
                                          OrdinaRadii.sm,
                                        ),
                                        onTap: _pickTime,
                                        child: Container(
                                          padding: const EdgeInsets.symmetric(
                                            horizontal: 12,
                                            vertical: 11,
                                          ),
                                          decoration: BoxDecoration(
                                            color: cs.surface,
                                            borderRadius: BorderRadius.circular(
                                              OrdinaRadii.sm,
                                            ),
                                            border: Border.all(
                                              color: cs.outlineVariant
                                                  .withValues(alpha: 0.55),
                                            ),
                                          ),
                                          child: Row(
                                            children: [
                                              const Icon(
                                                Icons.access_time_rounded,
                                                size: 16,
                                                color: OrdinaColors.primary,
                                              ),
                                              const SizedBox(width: 8),
                                              Text(
                                                formattedTime,
                                                style: OrdinaTypography.monoMd(
                                                  color: cs.onSurface,
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 14),
                            Container(
                              padding: const EdgeInsets.all(12),
                              decoration: BoxDecoration(
                                color: OrdinaColors.primaryTint
                                    .withValues(alpha: 0.7),
                                borderRadius:
                                    BorderRadius.circular(OrdinaRadii.sm),
                              ),
                              child: Row(
                                children: [
                                  const Icon(
                                    Icons.notifications_active_rounded,
                                    size: 20,
                                    color: OrdinaColors.primary,
                                  ),
                                  const SizedBox(width: 10),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          'Mode Alarm Berbunyi',
                                          style: OrdinaTypography.labelLg(
                                            color: OrdinaColors.primary,
                                          ),
                                        ),
                                        Text(
                                          'Bunyi looping & layar penuh saat jatuh tempo',
                                          style: OrdinaTypography.labelSm(
                                            color: cs.onSurfaceVariant,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  OrdinaSwitch(
                                    value: _isAlarmMode,
                                    onChanged: (v) =>
                                        setState(() => _isAlarmMode = v),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                    const SizedBox(height: 14),

                    // Pengulangan Periodik
                    OrdinaCard(
                      key: _recurrenceCardKey,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Container(
                                width: 40,
                                height: 40,
                                decoration: BoxDecoration(
                                  color: OrdinaColors.tertiaryTint,
                                  borderRadius:
                                      BorderRadius.circular(OrdinaRadii.sm),
                                ),
                                child: const Icon(
                                  Icons.event_repeat_rounded,
                                  color: OrdinaColors.tertiary,
                                  size: 20,
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      'Berulang Periodik',
                                      style: OrdinaTypography.titleMd(
                                        color: cs.onSurface,
                                      ),
                                    ),
                                    Text(
                                      'Atur jadwal berulang otomatis',
                                      style: OrdinaTypography.bodyMd(
                                        color: cs.onSurfaceVariant,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 14),
                          Wrap(
                            spacing: 8,
                            runSpacing: 8,
                            children: TodoRecurrence.values.map((rec) {
                              final selected = _recurrence == rec;
                              final label = switch (rec) {
                                TodoRecurrence.once => 'Sekali',
                                TodoRecurrence.daily => 'Harian',
                                TodoRecurrence.weekly => 'Mingguan',
                                TodoRecurrence.monthly => 'Bulanan',
                                TodoRecurrence.yearly => 'Tahunan',
                                TodoRecurrence.custom => 'Kustom',
                              };
                              return Material(
                                color: selected
                                    ? OrdinaColors.primary
                                    : cs.surfaceContainerLow,
                                shape: const StadiumBorder(),
                                child: InkWell(
                                  customBorder: const StadiumBorder(),
                                  onTap: () => setState(() => _recurrence = rec),
                                  child: Padding(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 14,
                                      vertical: 7,
                                    ),
                                    child: Text(
                                      label,
                                      style: OrdinaTypography.labelMd(
                                        color: selected
                                            ? OrdinaColors.onPrimary
                                            : cs.onSurfaceVariant,
                                      ),
                                    ),
                                  ),
                                ),
                              );
                            }).toList(),
                          ),
                          if (_recurrence == TodoRecurrence.weekly) ...[
                            const SizedBox(height: 14),
                            Divider(
                              color: cs.outlineVariant.withValues(alpha: 0.35),
                              height: 1,
                            ),
                            const SizedBox(height: 12),
                            Text(
                              'Ulangi setiap hari:',
                              style: OrdinaTypography.labelMd(
                                color: cs.onSurfaceVariant,
                              ),
                            ),
                            const SizedBox(height: 10),
                            Row(
                              children: List.generate(7, (idx) {
                                final day = idx + 1;
                                final active = _weekdays.contains(day);
                                return Expanded(
                                  child: Padding(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 2,
                                    ),
                                    child: InkWell(
                                      borderRadius: BorderRadius.circular(999),
                                      onTap: () {
                                        setState(() {
                                          if (active && _weekdays.length > 1) {
                                            _weekdays.remove(day);
                                          } else {
                                            _weekdays.add(day);
                                          }
                                        });
                                      },
                                      child: Container(
                                        height: 36,
                                        decoration: BoxDecoration(
                                          color: active
                                              ? OrdinaColors.primaryTint
                                              : cs.surfaceContainerLow,
                                          borderRadius:
                                              BorderRadius.circular(999),
                                          border: active
                                              ? Border.all(
                                                  color: OrdinaColors.primary
                                                      .withValues(alpha: 0.4),
                                                )
                                              : null,
                                        ),
                                        alignment: Alignment.center,
                                        child: Text(
                                          OrdinaFormatters.dayShort(day),
                                          style: OrdinaTypography.labelSm(
                                            color: active
                                                ? OrdinaColors.primary
                                                : cs.onSurfaceVariant,
                                          ),
                                        ),
                                      ),
                                    ),
                                  ),
                                );
                              }),
                            ),
                          ],
                          if (_recurrence == TodoRecurrence.custom) ...[
                            const SizedBox(height: 14),
                            Divider(
                              color: cs.outlineVariant.withValues(alpha: 0.35),
                              height: 1,
                            ),
                            const SizedBox(height: 12),
                            Text(
                              'Ulangi setiap:',
                              style: OrdinaTypography.labelMd(
                                color: cs.onSurfaceVariant,
                              ),
                            ),
                            const SizedBox(height: 10),
                            Row(
                              children: [
                                // Stepper - [N] +
                                Container(
                                  decoration: BoxDecoration(
                                    color: cs.surface,
                                    borderRadius:
                                        BorderRadius.circular(OrdinaRadii.sm),
                                    border: Border.all(
                                      color: cs.outlineVariant
                                          .withValues(alpha: 0.55),
                                    ),
                                  ),
                                  child: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      IconButton(
                                        visualDensity: VisualDensity.compact,
                                        onPressed: _repeatInterval > 1
                                            ? () =>
                                                _setInterval(_repeatInterval - 1)
                                            : null,
                                        icon: const Icon(
                                          Icons.remove_rounded,
                                          size: 18,
                                        ),
                                      ),
                                      SizedBox(
                                        width: 44,
                                        child: TextField(
                                          controller: _intervalCtrl,
                                          keyboardType: TextInputType.number,
                                          textAlign: TextAlign.center,
                                          style: OrdinaTypography.monoMd(
                                            color: cs.onSurface,
                                          ),
                                          decoration: const InputDecoration(
                                            filled: false,
                                            isDense: true,
                                            border: InputBorder.none,
                                            enabledBorder: InputBorder.none,
                                            focusedBorder: InputBorder.none,
                                            contentPadding: EdgeInsets.zero,
                                          ),
                                          onChanged: (raw) {
                                            final parsed = int.tryParse(raw);
                                            if (parsed != null && parsed >= 1) {
                                              setState(
                                                () => _repeatInterval =
                                                    parsed.clamp(1, 365),
                                              );
                                            }
                                          },
                                        ),
                                      ),
                                      IconButton(
                                        visualDensity: VisualDensity.compact,
                                        onPressed: _repeatInterval < 365
                                            ? () =>
                                                _setInterval(_repeatInterval + 1)
                                            : null,
                                        icon: const Icon(
                                          Icons.add_rounded,
                                          size: 18,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                const SizedBox(width: 10),
                                // Unit pills: Hari / Minggu / Bulan
                                Expanded(
                                  child: Row(
                                    children: TodoRepeatUnit.values.map((u) {
                                      final active = _repeatUnit == u;
                                      final uLabel = switch (u) {
                                        TodoRepeatUnit.days => 'Hari',
                                        TodoRepeatUnit.weeks => 'Minggu',
                                        TodoRepeatUnit.months => 'Bulan',
                                      };
                                      return Expanded(
                                        child: Padding(
                                          padding: const EdgeInsets.symmetric(
                                            horizontal: 2,
                                          ),
                                          child: InkWell(
                                            borderRadius:
                                                BorderRadius.circular(999),
                                            onTap: () => setState(
                                              () => _repeatUnit = u,
                                            ),
                                            child: Container(
                                              padding:
                                                  const EdgeInsets.symmetric(
                                                vertical: 9,
                                              ),
                                              decoration: BoxDecoration(
                                                color: active
                                                    ? OrdinaColors.primaryTint
                                                    : cs.surfaceContainerLow,
                                                borderRadius:
                                                    BorderRadius.circular(999),
                                                border: active
                                                    ? Border.all(
                                                        color: OrdinaColors
                                                            .primary
                                                            .withValues(
                                                          alpha: 0.4,
                                                        ),
                                                      )
                                                    : null,
                                              ),
                                              alignment: Alignment.center,
                                              child: Text(
                                                uLabel,
                                                style: OrdinaTypography.labelSm(
                                                  color: active
                                                      ? OrdinaColors.primary
                                                      : cs.onSurfaceVariant,
                                                ),
                                                maxLines: 1,
                                                overflow: TextOverflow.ellipsis,
                                              ),
                                            ),
                                          ),
                                        ),
                                      );
                                    }).toList(),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 10),
                            Wrap(
                              spacing: 6,
                              runSpacing: 6,
                              children: [
                                (2, TodoRepeatUnit.days, '2 hari'),
                                (3, TodoRepeatUnit.days, '3 hari'),
                                (4, TodoRepeatUnit.days, '4 hari'),
                                (2, TodoRepeatUnit.weeks, '2 minggu'),
                                (3, TodoRepeatUnit.months, '3 bulan'),
                              ].map((preset) {
                                final active = _repeatInterval == preset.$1 &&
                                    _repeatUnit == preset.$2;
                                return InkWell(
                                  borderRadius: BorderRadius.circular(999),
                                  onTap: () {
                                    setState(() {
                                      _repeatInterval = preset.$1;
                                      _repeatUnit = preset.$2;
                                      _intervalCtrl.text = '${preset.$1}';
                                    });
                                  },
                                  child: Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 10,
                                      vertical: 5,
                                    ),
                                    decoration: BoxDecoration(
                                      color: active
                                          ? OrdinaColors.tertiaryTint
                                          : cs.surfaceContainerLow,
                                      borderRadius: BorderRadius.circular(999),
                                    ),
                                    child: Text(
                                      'Per ${preset.$3}',
                                      style: OrdinaTypography.labelSm(
                                        color: active
                                            ? OrdinaColors.tertiary
                                            : cs.onSurfaceVariant,
                                      ),
                                    ),
                                  ),
                                );
                              }).toList(),
                            ),
                            const SizedBox(height: 10),
                            Container(
                              width: double.infinity,
                              padding: const EdgeInsets.symmetric(
                                horizontal: 12,
                                vertical: 8,
                              ),
                              decoration: BoxDecoration(
                                color: OrdinaColors.tertiaryTint
                                    .withValues(alpha: 0.65),
                                borderRadius:
                                    BorderRadius.circular(OrdinaRadii.sm),
                              ),
                              child: Text(
                                'Jadwal berulang setiap $_repeatInterval ${switch (_repeatUnit) {
                                  TodoRepeatUnit.days => 'hari',
                                  TodoRepeatUnit.weeks => 'minggu',
                                  TodoRepeatUnit.months => 'bulan',
                                }} sekali mulai ${OrdinaFormatters.formatDateShort(_selectedDate)}',
                                style: OrdinaTypography.labelMd(
                                  color: OrdinaColors.tertiary,
                                ),
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                    const SizedBox(height: 14),

                    // Prioritas
                    OrdinaCard(
                      key: _priorityCardKey,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Prioritas',
                            style: OrdinaTypography.titleMd(color: cs.onSurface),
                          ),
                          const SizedBox(height: 12),
                          Row(
                            children: TodoPriority.values.map((p) {
                              final active = _priority == p;
                              final label = switch (p) {
                                TodoPriority.low => 'Rendah',
                                TodoPriority.medium => 'Sedang',
                                TodoPriority.high => 'Penting',
                              };
                              return Expanded(
                                child: Padding(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 4,
                                  ),
                                  child: InkWell(
                                    borderRadius: BorderRadius.circular(999),
                                    onTap: () => setState(() => _priority = p),
                                    child: Container(
                                      padding: const EdgeInsets.symmetric(
                                        vertical: 10,
                                      ),
                                      decoration: BoxDecoration(
                                        color: active
                                            ? OrdinaColors.primaryTint
                                            : cs.surfaceContainerLow,
                                        borderRadius:
                                            BorderRadius.circular(999),
                                        border: active
                                            ? Border.all(
                                                color: OrdinaColors.primary
                                                    .withValues(alpha: 0.35),
                                              )
                                            : null,
                                      ),
                                      alignment: Alignment.center,
                                      child: Text(
                                        label,
                                        style: OrdinaTypography.labelMd(
                                          color: active
                                              ? OrdinaColors.primary
                                              : cs.onSurfaceVariant,
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                              );
                            }).toList(),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),

            // Fixed Bottom Submit Bar
            Container(
              padding: const EdgeInsets.fromLTRB(
                OrdinaSpacing.pageMargin,
                14,
                OrdinaSpacing.pageMargin,
                16,
              ),
              decoration: BoxDecoration(
                color: cs.surfaceContainerLowest,
                border: Border(
                  top: BorderSide(
                    color: cs.outlineVariant.withValues(alpha: 0.35),
                  ),
                ),
                boxShadow: OrdinaTheme.bottomBarShadow,
              ),
              child: OrdinaPrimaryButton(
                label: _isEdit ? 'Simpan Perubahan' : 'Simpan Tugas',
                icon: Icons.check_rounded,
                onPressed: _save,
              ),
            ),
          ],
        ),
      ),
    ),
    );
  }
}
