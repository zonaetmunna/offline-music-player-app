import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

/// Ondule's mark: three stacked ripples. Drawn, not an image, so it takes any
/// colour and stays sharp at every size.
class WaveMark extends StatelessWidget {
  const new({required this.size, this.color, super.key});

  final double size;
  final Color? color;

  @override
  Widget build(BuildContext context) => CustomPaint(
    size: Size.square(size),
    painter: _WaveMarkPainter(color ?? Theme.of(context).colorScheme.primary),
  );
}

class _WaveMarkPainter extends CustomPainter {
  const new(this.color);

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final stroke = size.width * 0.09;
    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeWidth = stroke;
    for (var row = 0; row < 3; row++) {
      final y = size.height * (0.3 + row * 0.2);
      final amplitude = size.height * (0.07 - row * 0.012);
      final path = Path()..moveTo(stroke, y);
      for (var x = stroke; x <= size.width - stroke; x += 1) {
        final t = (x - stroke) / (size.width - stroke * 2);
        path.lineTo(x, y + math.sin(t * math.pi * 2) * amplitude);
      }
      paint.color = color.withValues(alpha: 1 - row * 0.28);
      canvas.drawPath(path, paint);
    }
  }

  @override
  bool shouldRepaint(_WaveMarkPainter oldDelegate) =>
      oldDelegate.color != color;
}
