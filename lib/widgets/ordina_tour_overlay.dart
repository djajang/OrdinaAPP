import 'package:material_ui/material_ui.dart';

import '../theme/ordina_theme.dart';

class OrdinaTourIds {
  OrdinaTourIds._();

  static const String beranda = 'beranda';
  static const String keuangan = 'keuangan';
  static const String daftarTodo = 'daftar_todo';
  static const String catatKeuangan = 'catat_keuangan';
  static const String tambahTodo = 'tambah_todo';
  static const String dompet = 'dompet';
  static const String anggaran = 'anggaran';
}

class TourStepItem {
  const TourStepItem({
    required this.targetKey,
    required this.title,
    required this.description,
    required this.icon,
    this.highlightRadius = 20,
    this.padding = const EdgeInsets.all(6),
  });

  final GlobalKey targetKey;
  final String title;
  final String description;
  final IconData icon;
  final double highlightRadius;
  final EdgeInsets padding;
}

/// Wraps any screen with a first-visit contextual spotlight tour.
class ProcessTourWrapper extends StatelessWidget {
  const ProcessTourWrapper({
    super.key,
    required this.showTour,
    required this.tourTitle,
    required this.steps,
    required this.onFinish,
    required this.child,
  });

  final bool showTour;
  final String tourTitle;
  final List<TourStepItem> steps;
  final VoidCallback onFinish;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    if (!showTour || steps.isEmpty) return child;
    return Stack(
      children: [
        child,
        Positioned.fill(
          child: OrdinaTourOverlay(
            tourLabel: tourTitle,
            steps: steps,
            onFinish: onFinish,
          ),
        ),
      ],
    );
  }
}

/// Interactive spotlight coach-mark tour shown automatically on first visit
/// to each core process (and replayable anytime from Pengaturan).
class OrdinaTourOverlay extends StatefulWidget {
  const OrdinaTourOverlay({
    super.key,
    required this.steps,
    required this.onFinish,
    this.tourLabel = 'Tur Aplikasi',
  });

  final List<TourStepItem> steps;
  final VoidCallback onFinish;
  final String tourLabel;

  @override
  State<OrdinaTourOverlay> createState() => _OrdinaTourOverlayState();
}

class _OrdinaTourOverlayState extends State<OrdinaTourOverlay> {
  int _index = 0;
  Rect? _targetRect;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _focusAndMeasure());
  }

  Future<void> _focusAndMeasure() async {
    if (!mounted || widget.steps.isEmpty) return;
    final step = widget.steps[_index];
    final ctx = step.targetKey.currentContext;
    if (ctx == null) {
      if (mounted) setState(() => _targetRect = null);
      return;
    }

    try {
      await Scrollable.ensureVisible(
        ctx,
        duration: const Duration(milliseconds: 220),
        curve: Curves.easeOutCubic,
        alignment: 0.3,
      );
    } catch (_) {
      // Target is not inside a Scrollable (e.g., BottomNav / FAB) — safe to ignore.
    }

    if (!mounted) return;
    WidgetsBinding.instance.addPostFrameCallback((_) => _measureOnly());
  }

  void _measureOnly() {
    if (!mounted || widget.steps.isEmpty) return;
    final step = widget.steps[_index];
    final ctx = step.targetKey.currentContext;
    if (ctx == null) {
      setState(() => _targetRect = null);
      return;
    }

    final renderObject = ctx.findRenderObject();
    if (renderObject is! RenderBox || !renderObject.hasSize) {
      setState(() => _targetRect = null);
      return;
    }

    final offset = renderObject.localToGlobal(Offset.zero);
    final raw = offset & renderObject.size;
    final padded = Rect.fromLTRB(
      raw.left - step.padding.left,
      raw.top - step.padding.top,
      raw.right + step.padding.right,
      raw.bottom + step.padding.bottom,
    );

    if (mounted) {
      setState(() => _targetRect = padded);
    }
  }

  void _goTo(int next) {
    if (next < 0) return;
    if (next >= widget.steps.length) {
      widget.onFinish();
      return;
    }
    setState(() => _index = next);
    WidgetsBinding.instance.addPostFrameCallback((_) => _focusAndMeasure());
  }

  @override
  Widget build(BuildContext context) {
    final step = widget.steps[_index];
    final size = MediaQuery.of(context).size;
    final padding = MediaQuery.of(context).padding;
    final cs = Theme.of(context).colorScheme;
    final isLast = _index == widget.steps.length - 1;

    final rect = _targetRect;
    final showAbove = rect != null && rect.center.dy > size.height * 0.50;

    final double? tooltipTop;
    final double? tooltipBottom;
    if (rect == null) {
      tooltipTop = (size.height * 0.28).clamp(padding.top + 24, size.height - 300.0);
      tooltipBottom = null;
    } else if (showAbove) {
      tooltipTop = null;
      tooltipBottom = (size.height - rect.top + 16)
          .clamp(padding.bottom + 24, size.height - padding.top - 260);
    } else {
      tooltipTop = (rect.bottom + 16)
          .clamp(padding.top + 16, size.height - padding.bottom - 280);
      tooltipBottom = null;
    }

    return Material(
      color: Colors.transparent,
      child: Stack(
        children: [
          Positioned.fill(
            child: GestureDetector(
              onTap: () => _goTo(_index + 1),
              child: CustomPaint(
                painter: _SpotlightScrimPainter(
                  holeRect: rect,
                  borderRadius: step.highlightRadius,
                ),
              ),
            ),
          ),
          AnimatedPositioned(
            duration: const Duration(milliseconds: 220),
            curve: Curves.easeOutCubic,
            left: 20,
            right: 20,
            top: tooltipTop,
            bottom: tooltipBottom,
            child: Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: cs.surfaceContainerLowest,
                borderRadius: BorderRadius.circular(OrdinaRadii.xl),
                boxShadow: const [
                  BoxShadow(
                    color: Color(0x330B1C30),
                    blurRadius: 28,
                    offset: Offset(0, 10),
                  ),
                ],
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Container(
                        width: 40,
                        height: 40,
                        decoration: BoxDecoration(
                          color: OrdinaColors.primaryTint,
                          borderRadius: BorderRadius.circular(OrdinaRadii.sm),
                        ),
                        child: Icon(
                          step.icon,
                          size: 20,
                          color: OrdinaColors.primary,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              '${widget.tourLabel} • ${_index + 1} dari ${widget.steps.length}',
                              style: OrdinaTypography.labelSm(
                                color: OrdinaColors.primary,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              step.title,
                              style: OrdinaTypography.titleLg(
                                color: cs.onSurface,
                              ),
                            ),
                          ],
                        ),
                      ),
                      TextButton(
                        onPressed: widget.onFinish,
                        style: TextButton.styleFrom(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 4,
                          ),
                          minimumSize: Size.zero,
                          tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                        ),
                        child: Text(
                          'Lewati',
                          style: OrdinaTypography.labelMd(
                            color: cs.onSurfaceVariant,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Text(
                    step.description,
                    style: OrdinaTypography.bodyMd(color: cs.onSurfaceVariant),
                  ),
                  const SizedBox(height: 18),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Row(
                        children: List.generate(widget.steps.length, (i) {
                          final active = i == _index;
                          return AnimatedContainer(
                            duration: const Duration(milliseconds: 160),
                            margin: const EdgeInsets.only(right: 5),
                            width: active ? 18 : 6,
                            height: 6,
                            decoration: BoxDecoration(
                              color: active
                                  ? OrdinaColors.primary
                                  : OrdinaColors.outlineVariant,
                              borderRadius: BorderRadius.circular(999),
                            ),
                          );
                        }),
                      ),
                      Row(
                        children: [
                          if (_index > 0) ...[
                            TextButton(
                              onPressed: () => _goTo(_index - 1),
                              style: TextButton.styleFrom(
                                foregroundColor: cs.onSurfaceVariant,
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 12,
                                  vertical: 8,
                                ),
                              ),
                              child: Text(
                                'Kembali',
                                style: OrdinaTypography.labelMd(
                                  color: cs.onSurfaceVariant,
                                ),
                              ),
                            ),
                            const SizedBox(width: 4),
                          ],
                          ElevatedButton(
                            onPressed: () => _goTo(_index + 1),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: OrdinaColors.primary,
                              foregroundColor: Colors.white,
                              elevation: 0,
                              padding: const EdgeInsets.symmetric(
                                horizontal: 18,
                                vertical: 10,
                              ),
                              shape: const StadiumBorder(),
                            ),
                            child: Text(
                              isLast ? 'Selesai' : 'Lanjut',
                              style: OrdinaTypography.labelLg(
                                color: Colors.white,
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
        ],
      ),
    );
  }
}

class _SpotlightScrimPainter extends CustomPainter {
  const _SpotlightScrimPainter({
    required this.holeRect,
    required this.borderRadius,
  });

  final Rect? holeRect;
  final double borderRadius;

  @override
  void paint(Canvas canvas, Size size) {
    final fullRect = Offset.zero & size;
    final scrimPaint = Paint()..color = const Color(0xBA0B1C30);

    if (holeRect == null) {
      canvas.drawRect(fullRect, scrimPaint);
      return;
    }

    final rrect = RRect.fromRectAndRadius(
      holeRect!,
      Radius.circular(borderRadius),
    );

    final path = Path()
      ..fillType = PathFillType.evenOdd
      ..addRect(fullRect)
      ..addRRect(rrect);

    canvas.drawPath(path, scrimPaint);

    final ringPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.5
      ..color = OrdinaColors.inversePrimary;
    canvas.drawRRect(rrect, ringPaint);
  }

  @override
  bool shouldRepaint(covariant _SpotlightScrimPainter oldDelegate) {
    return oldDelegate.holeRect != holeRect ||
        oldDelegate.borderRadius != borderRadius;
  }
}
