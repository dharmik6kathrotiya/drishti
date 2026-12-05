import 'dart:math';

import 'package:flutter/material.dart';

/// The Moon's disc with its lit part drawn from the Sun-Moon elongation
/// (0 = New, 180 = Full). Seen from the northern hemisphere the waxing Moon is
/// lit on the right; [southern] mirrors it.
class MoonPhaseDisc extends StatelessWidget {
  const MoonPhaseDisc({super.key, required this.elongation, this.size = 96, this.southern = false, this.label});

  final double elongation;
  final double size;
  final bool southern;
  final String? label;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final dark = Theme.of(context).brightness == Brightness.dark;
    return Semantics(
      label: label,
      image: true,
      child: SizedBox.square(
        dimension: size,
        child: CustomPaint(
          painter: MoonPhasePainter(
            elongation: elongation,
            southern: southern,
            lit: dark ? const Color(0xFFF3EBD3) : const Color(0xFFFFF4CC),
            shadow: dark ? const Color(0xFF2A2F45) : const Color(0xFF3B4052),
            rim: scheme.outline,
          ),
        ),
      ),
    );
  }
}

class MoonPhasePainter extends CustomPainter {
  MoonPhasePainter({
    required this.elongation,
    required this.lit,
    required this.shadow,
    required this.rim,
    this.southern = false,
  });

  final double elongation;
  final Color lit;
  final Color shadow;
  final Color rim;
  final bool southern;

  /// Outline of the lit part for a disc of radius [r] centred at the origin.
  /// The lit limb is a half circle; the terminator is a half ellipse whose
  /// x-radius is r·cos(elongation).
  static Path litPath(double elongation, double r, {bool southern = false}) {
    final e = elongation % 360 * pi / 180;
    final waxing = e < pi;
    // +1: lit limb on the right (waxing, northern view).
    final side = (waxing ? 1.0 : -1.0) * (southern ? -1.0 : 1.0);
    final term = cos(e);
    const steps = 48;
    final path = Path();
    for (var i = 0; i <= steps; i++) {
      final t = -pi / 2 + pi * i / steps; // top to bottom along the limb
      final p = Offset(side * r * cos(t), r * sin(t));
      i == 0 ? path.moveTo(p.dx, p.dy) : path.lineTo(p.dx, p.dy);
    }
    for (var i = steps; i >= 0; i--) {
      final t = -pi / 2 + pi * i / steps; // back up along the terminator
      path.lineTo(side * term * r * cos(t), r * sin(t));
    }
    return path..close();
  }

  @override
  void paint(Canvas canvas, Size size) {
    final r = min(size.width, size.height) / 2 - 1;
    canvas.save();
    canvas.translate(size.width / 2, size.height / 2);
    canvas.drawCircle(Offset.zero, r, Paint()..color = shadow);
    canvas.drawPath(litPath(elongation, r, southern: southern), Paint()..color = lit);
    canvas.drawCircle(
      Offset.zero,
      r,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1
        ..color = rim,
    );
    canvas.restore();
  }

  @override
  bool shouldRepaint(MoonPhasePainter old) =>
      old.elongation != elongation || old.lit != lit || old.shadow != shadow || old.southern != southern;
}
