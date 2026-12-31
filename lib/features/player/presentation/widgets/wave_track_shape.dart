import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

/// Slider track whose played part ripples like a wave while music plays and
/// lies flat when paused. Part of Ondule's visual identity.
class WaveTrackShape extends SliderTrackShape with BaseSliderTrackShape {
  const new({
    required this.amplitude,
    required this.phase,
    this.wavelength = 22,
  });

  final double amplitude;
  final double phase;
  final double wavelength;

  @override
  void paint(
    PaintingContext context,
    Offset offset, {
    required RenderBox parentBox,
    required SliderThemeData sliderTheme,
    required Animation<double> enableAnimation,
    required Offset thumbCenter,
    required TextDirection textDirection,
    Offset? secondaryOffset,
    bool isEnabled = false,
    bool isDiscrete = false,
  }) {
    final rect = getPreferredRect(
      parentBox: parentBox,
      offset: offset,
      sliderTheme: sliderTheme,
      isEnabled: isEnabled,
      isDiscrete: isDiscrete,
    );
    final canvas = context.canvas;
    final height = rect.height;
    final y = rect.center.dy;
    final inactive = Paint()
      ..color = sliderTheme.inactiveTrackColor ?? Colors.grey
      ..strokeWidth = height
      ..strokeCap = StrokeCap.round;
    final active = Paint()
      ..color = sliderTheme.activeTrackColor ?? Colors.black
      ..strokeWidth = height
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;

    if (thumbCenter.dx < rect.right) {
      canvas.drawLine(
        Offset(thumbCenter.dx, y),
        Offset(rect.right, y),
        inactive,
      );
    }
    final end = thumbCenter.dx;
    if (end <= rect.left) return;
    final path = Path()..moveTo(rect.left, y);
    for (var x = rect.left; x <= end; x += 1.5) {
      final t = (x - rect.left) / wavelength * 2 * math.pi;
      // Taper near the thumb so the wave meets it smoothly.
      final taper = ((end - x) / 12).clamp(0.0, 1.0);
      path.lineTo(x, y + math.sin(t - phase) * amplitude * taper);
    }
    path.lineTo(end, y);
    canvas.drawPath(path, active);
  }
}
