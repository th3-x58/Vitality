import 'package:material_ui/material_ui.dart';
import '../theme/vitality_theme.dart';

/// Humanised front + back anatomical illustration used in the Tracker
/// Benefit-Based Visualisation to highlight body regions trained today or this week.
class AnatomicalBodyMap extends StatelessWidget {
  const AnatomicalBodyMap({
    super.key,
    required this.primaryZones,
    this.secondaryZones = const {},
    this.height = 240,
  });

  final Set<String> primaryZones;
  final Set<String> secondaryZones;
  final double height;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        SizedBox(
          height: height,
          width: double.infinity,
          child: CustomPaint(
            painter: _AnatomyBodyPainter(
              primaryZones: primaryZones.map((e) => e.toLowerCase()).toSet(),
              secondaryZones: secondaryZones.map((e) => e.toLowerCase()).toSet(),
            ),
          ),
        ),
        const SizedBox(height: 8),
        const Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            _DotLabel(color: VitalityColors.anatomyScarlet, text: 'Primary trained'),
            SizedBox(width: 14),
            _DotLabel(color: VitalityColors.anatomyCrystalBlue, text: 'Supporting'),
            SizedBox(width: 14),
            _DotLabel(color: VitalityColors.anatomyGrey, text: 'Rested'),
          ],
        ),
      ],
    );
  }
}

class _DotLabel extends StatelessWidget {
  const _DotLabel({required this.color, required this.text});

  final Color color;
  final String text;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 9,
          height: 9,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
        const SizedBox(width: 5),
        Text(
          text,
          style: const TextStyle(
            fontSize: 11,
            fontWeight: FontWeight.w600,
            color: VitalityColors.textSecondary,
          ),
        ),
      ],
    );
  }
}

class _AnatomyBodyPainter extends CustomPainter {
  _AnatomyBodyPainter({
    required this.primaryZones,
    required this.secondaryZones,
  });

  final Set<String> primaryZones;
  final Set<String> secondaryZones;

  Color _colorFor(List<String> keys) {
    for (final k in keys) {
      if (primaryZones.contains(k)) return VitalityColors.anatomyScarlet;
    }
    for (final k in keys) {
      if (secondaryZones.contains(k)) return VitalityColors.anatomyCrystalBlue;
    }
    return VitalityColors.anatomyGrey;
  }

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    final outlinePaint = Paint()
      ..color = const Color(0xFF8C857B)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.4;

    void drawFigure(double cx, bool isBack) {
      final scale = h / 230.0;
      double sx(double dx) => cx + dx * scale;
      double sy(double y) => y * scale;

      void drawOval(double dx, double y, double rx, double ry, Color fill) {
        final rect = Rect.fromCenter(
          center: Offset(sx(dx), sy(y)),
          width: rx * 2 * scale,
          height: ry * 2 * scale,
        );
        canvas.drawOval(rect, Paint()..color = fill);
        canvas.drawOval(rect, outlinePaint);
      }

      void drawRRect(double dx, double y, double width, double height, double radius, Color fill) {
        final rrect = RRect.fromRectAndRadius(
          Rect.fromCenter(
            center: Offset(sx(dx), sy(y)),
            width: width * scale,
            height: height * scale,
          ),
          Radius.circular(radius * scale),
        );
        canvas.drawRRect(rrect, Paint()..color = fill);
        canvas.drawRRect(rrect, outlinePaint);
      }

      // Label Front / Back
      final tp = TextPainter(
        text: TextSpan(
          text: isBack ? 'BACK' : 'FRONT',
          style: const TextStyle(
            fontSize: 10,
            fontWeight: FontWeight.w700,
            letterSpacing: 1.0,
            color: VitalityColors.textSecondary,
          ),
        ),
        textDirection: TextDirection.ltr,
      )..layout();
      tp.paint(canvas, Offset(cx - tp.width / 2, sy(214)));

      // Head & Neck
      drawOval(0, 20, 12, 13, VitalityColors.anatomyGrey);
      drawRRect(0, 36, 10, 10, 4, _colorFor(['neck']));

      // Torso base
      drawRRect(0, 74, 38, 66, 12, VitalityColors.anatomyGrey);

      if (!isBack) {
        // Chest & Core
        final chestColor = _colorFor(['chest']);
        drawOval(-9, 54, 8, 7, chestColor);
        drawOval(9, 54, 8, 7, chestColor);
        drawRRect(0, 82, 22, 34, 8, _colorFor(['core']));
        // Hip flexors / Hips
        drawRRect(0, 106, 34, 14, 7, _colorFor(['hips']));
      } else {
        // Upper back & Lower back
        drawRRect(0, 60, 30, 26, 9, _colorFor(['upper_back']));
        drawRRect(0, 88, 24, 20, 7, _colorFor(['lower_back']));
        // Glutes
        final gluteColor = _colorFor(['glutes', 'hips']);
        drawOval(-9, 110, 10, 10, gluteColor);
        drawOval(9, 110, 10, 10, gluteColor);
      }

      // Shoulders & Arms
      final shoulderColor = _colorFor(['shoulders']);
      final armColor = _colorFor(['arms', 'elbows']);
      final wristColor = _colorFor(['wrists']);
      for (final side in [-1.0, 1.0]) {
        drawOval(side * 24, 48, 8, 8, shoulderColor);
        drawRRect(side * 27, 70, 9, 28, 5, armColor);
        drawRRect(side * 29, 98, 7.5, 24, 4, armColor);
        drawOval(side * 30, 115, 4.5, 5, wristColor);
      }

      // Thighs (Quads front, Hamstrings back)
      final thighColor = isBack
          ? _colorFor(['hamstrings'])
          : _colorFor(['quads', 'knees']);
      final calfColor = _colorFor(['calves']);
      final ankleColor = _colorFor(['ankles']);
      for (final side in [-1.0, 1.0]) {
        drawRRect(side * 11, 138, 14, 40, 7, thighColor);
        drawRRect(side * 11, 178, 11, 34, 5.5, calfColor);
        drawOval(side * 11, 200, 7, 4.5, ankleColor);
      }
    }

    drawFigure(w * 0.28, false);
    drawFigure(w * 0.72, true);
  }

  @override
  bool shouldRepaint(covariant _AnatomyBodyPainter oldDelegate) {
    return oldDelegate.primaryZones != primaryZones ||
        oldDelegate.secondaryZones != secondaryZones;
  }
}
