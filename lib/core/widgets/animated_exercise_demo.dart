import 'dart:math' as math;
import 'package:material_ui/material_ui.dart';
import '../l10n/app_strings.dart';
import '../theme/vitality_theme.dart';

/// Live animated humanised anatomical exercise demonstration.
/// Renders exercise-specific biomechanics for each of the 60 exercises
/// using Scarlet Red (#E03C31) for primary targeted muscles and
/// Crystal Blue (#38BDF8) for secondary supporting structures & motion cues.
class AnimatedExerciseDemo extends StatefulWidget {
  const AnimatedExerciseDemo({
    super.key,
    required this.exerciseId,
    required this.pose,
    required this.anatomyPrimary,
    required this.anatomySecondary,
    this.size = 210,
    this.isPlaying = true,
    this.language = AppLanguage.en,
    this.showLegend = true,
  });

  final String exerciseId;
  final String pose;
  final List<String> anatomyPrimary;
  final List<String> anatomySecondary;
  final double size;
  final bool isPlaying;
  final AppLanguage language;
  final bool showLegend;

  @override
  State<AnimatedExerciseDemo> createState() => _AnimatedExerciseDemoState();
}

class _AnimatedExerciseDemoState extends State<AnimatedExerciseDemo>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2600),
    );
    if (widget.isPlaying) {
      _controller.repeat();
    }
  }

  @override
  void didUpdateWidget(covariant AnimatedExerciseDemo oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.isPlaying && !_controller.isAnimating) {
      _controller.repeat();
    } else if (!widget.isPlaying && _controller.isAnimating) {
      _controller.stop();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  String _phaseKey(double t) {
    final id = widget.exerciseId;
    final forward = t < 0.5;
    if (id == 'chair_squats' || id == 'sit_to_stand' || id == 'supported_split_squat') {
      return forward ? 'squat_down' : 'squat_up';
    }
    if (id == 'glute_bridges' || id == 'glute_bridge_march') {
      return forward ? 'bridge_up' : 'bridge_down';
    }
    if (id == 'wall_push_ups' || id == 'incline_push_ups') {
      return forward ? 'push_in' : 'push_out';
    }
    if (id.contains('walk') ||
        id == 'marching_in_place' ||
        id == 'stationary_cycling' ||
        id == 'step_touch_cardio' ||
        id == 'knee_lifts_warm_up' ||
        id == 'toe_taps_heel_digs' ||
        id == 'standing_march_pause') {
      return 'march';
    }
    if (id.contains('stretch') ||
        id == 'diaphragmatic_breathing' ||
        id == 'childs_pose_supported' ||
        id == 'supine_knee_to_chest' ||
        id == 'supine_gentle_twist' ||
        id == 'seated_forward_unwind' ||
        id == 'modified_plank') {
      return 'breathe';
    }
    return forward ? 'extend' : 'return';
  }

  @override
  Widget build(BuildContext context) {
    final strings = AppStrings(widget.language);
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        AnimatedBuilder(
          animation: _controller,
          builder: (context, _) {
            final t = _controller.value;
            final wave = 0.5 - 0.5 * math.cos(t * 2 * math.pi);
            final cue = strings.phaseLabel(_phaseKey(t));

            return Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: widget.size,
                  height: widget.size,
                  decoration: BoxDecoration(
                    color: VitalityColors.surface,
                    borderRadius: BorderRadius.circular(24),
                    border: Border.all(color: VitalityColors.border),
                  ),
                  child: CustomPaint(
                    painter: _ExerciseAnimPainter(
                      exerciseId: widget.exerciseId,
                      pose: widget.pose,
                      wave: wave,
                      rawT: t,
                      primaryZones:
                          widget.anatomyPrimary.map((e) => e.toLowerCase()).toSet(),
                      secondaryZones: widget.anatomySecondary
                          .map((e) => e.toLowerCase())
                          .toSet(),
                    ),
                  ),
                ),
                const SizedBox(height: 8),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
                  decoration: BoxDecoration(
                    color: VitalityColors.secondary,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(
                        Icons.motion_photos_on_rounded,
                        size: 14,
                        color: VitalityColors.primaryDark,
                      ),
                      const SizedBox(width: 6),
                      Flexible(
                        child: Text(
                          cue,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            color: VitalityColors.textPrimary,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            );
          },
        ),
        if (widget.showLegend) ...[
          const SizedBox(height: 8),
          Wrap(
            spacing: 14,
            runSpacing: 4,
            alignment: WrapAlignment.center,
            children: [
              _MiniDot(
                color: VitalityColors.anatomyScarlet,
                label: strings.tr('legend_primary'),
              ),
              _MiniDot(
                color: VitalityColors.anatomyCrystalBlue,
                label: strings.tr('legend_support'),
              ),
              _MiniDot(
                color: VitalityColors.anatomyGrey,
                label: strings.tr('legend_neutral'),
              ),
            ],
          ),
        ],
      ],
    );
  }
}

class _MiniDot extends StatelessWidget {
  const _MiniDot({required this.color, required this.label});
  final Color color;
  final String label;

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
        const SizedBox(width: 4),
        Text(
          label,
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

class _ExerciseAnimPainter extends CustomPainter {
  _ExerciseAnimPainter({
    required this.exerciseId,
    required this.pose,
    required this.wave,
    required this.rawT,
    required this.primaryZones,
    required this.secondaryZones,
  });

  final String exerciseId;
  final String pose;
  final double wave;
  final double rawT;
  final Set<String> primaryZones;
  final Set<String> secondaryZones;

  Color _c(String zone) {
    if (primaryZones.contains(zone)) return VitalityColors.anatomyScarlet;
    if (secondaryZones.contains(zone)) return VitalityColors.anatomyCrystalBlue;
    return VitalityColors.anatomyGrey;
  }

  @override
  void paint(Canvas canvas, Size size) {
    final s = size.width / 220.0;
    Offset pt(double x, double y) => Offset(x * s, y * s);

    // Cool light backdrop & floor line
    canvas.drawRRect(
      RRect.fromRectAndRadius(Offset.zero & size, Radius.circular(22 * s)),
      Paint()..color = const Color(0xFFF6F9FD),
    );
    canvas.drawLine(
      pt(24, 188),
      pt(196, 188),
      Paint()
        ..color = const Color(0xFFC5D5E8)
        ..strokeWidth = 2 * s
        ..strokeCap = StrokeCap.round,
    );

    void limb(Offset a, Offset b, double w, Color color) {
      canvas.drawLine(
        a,
        b,
        Paint()
          ..color = color
          ..strokeWidth = w * s
          ..strokeCap = StrokeCap.round,
      );
      canvas.drawLine(
        a,
        b,
        Paint()
          ..color = const Color(0x281B2838)
          ..strokeWidth = (w * 0.14) * s
          ..strokeCap = StrokeCap.round,
      );
    }

    void head(Offset c, [double r = 10.5, Color? fill]) {
      canvas.drawCircle(
        c,
        r * s,
        Paint()..color = fill ?? VitalityColors.anatomyGrey,
      );
      canvas.drawCircle(
        c,
        r * s,
        Paint()
          ..color = const Color(0xFF7B8C9E)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.4 * s,
      );
    }

    void propRect(double x, double y, double w, double h, [Color? color]) {
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTWH(x * s, y * s, w * s, h * s),
          Radius.circular(4 * s),
        ),
        Paint()..color = color ?? const Color(0xFFD5E1EE),
      );
    }

    void crystalCue(Offset a, Offset b) {
      canvas.drawLine(
        a,
        b,
        Paint()
          ..color = VitalityColors.anatomyCrystalBlue
          ..strokeWidth = 2.4 * s
          ..strokeCap = StrokeCap.round,
      );
      final ang = math.atan2(b.dy - a.dy, b.dx - a.dx);
      final p1 = Offset(
        b.dx - 6 * s * math.cos(ang - 0.5),
        b.dy - 6 * s * math.sin(ang - 0.5),
      );
      final p2 = Offset(
        b.dx - 6 * s * math.cos(ang + 0.5),
        b.dy - 6 * s * math.sin(ang + 0.5),
      );
      final path = Path()
        ..moveTo(b.dx, b.dy)
        ..lineTo(p1.dx, p1.dy)
        ..lineTo(p2.dx, p2.dy)
        ..close();
      canvas.drawPath(path, Paint()..color = VitalityColors.anatomyCrystalBlue);
    }

    void orbitGuide(Offset c, double rx, double ry) {
      canvas.drawOval(
        Rect.fromCenter(center: c, width: rx * 2 * s, height: ry * 2 * s),
        Paint()
          ..color = VitalityColors.anatomyCrystalBlue.withValues(alpha: 0.45)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.8 * s,
      );
    }

    void pulse(Offset c) {
      canvas.drawCircle(
        c,
        (6 + wave * 7) * s,
        Paint()
          ..color = VitalityColors.anatomyCrystalBlue
              .withValues(alpha: 0.45 * (1 - wave))
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2 * s,
      );
    }

    final cQuad = _c('quads');
    final cHam = _c('hamstrings');
    final cCalf = _c('calves');
    final cGlute = _c('glutes');
    final cHip = _c('hips');
    final cCore = _c('core');
    final cChest = _c('chest');
    final cBack = _c('upper_back');
    final cLowBack = _c('lower_back');
    final cShoulder = _c('shoulders');
    final cArm = _c('arms');
    final cNeck = _c('neck');
    final cAnkle = _c('ankles');
    final cWrist = _c('wrists');
    final cGrey = VitalityColors.anatomyGrey;

    final alt = math.sin(rawT * 2 * math.pi); // -1 .. +1
    final ang = rawT * 2 * math.pi;

    switch (exerciseId) {
      // 1. WARM-UP
      case 'marching_in_place':
        final lUp = math.max(0.0, alt);
        final rUp = math.max(0.0, -alt);
        final hip = pt(110, 112);
        final sh = pt(110, 68);
        limb(hip, pt(98, 146 - lUp * 22), 11, cQuad);
        limb(pt(98, 146 - lUp * 22), pt(98, 182 - lUp * 34), 9, cCalf);
        limb(hip, pt(122, 146 - rUp * 22), 11, cQuad);
        limb(pt(122, 146 - rUp * 22), pt(122, 182 - rUp * 34), 9, cCalf);
        limb(hip, sh, 15, cCore);
        limb(sh, pt(88, 92 - rUp * 20), 7.5, cShoulder);
        limb(sh, pt(132, 92 - lUp * 20), 7.5, cShoulder);
        head(pt(110, 48));
        crystalCue(pt(142, 170 - lUp * 20), pt(142, 144 - lUp * 20));
        break;

      case 'arm_swings_shoulder_rolls':
        final hip = pt(110, 114);
        final shLift = math.sin(ang) * 4;
        final sh = pt(110, 68 - shLift);
        limb(hip, pt(98, 182), 11, cGrey);
        limb(hip, pt(122, 182), 11, cGrey);
        limb(hip, sh, 16, cBack);
        final lx = 80 + math.cos(ang) * 20;
        final ly = 72 + math.sin(ang) * 28;
        final rx = 140 - math.cos(ang) * 20;
        final ry = 72 + math.sin(ang) * 28;
        orbitGuide(pt(74, 74), 22, 26);
        orbitGuide(pt(146, 74), 22, 26);
        limb(pt(96, 68 - shLift), pt(lx, ly), 7.5, cShoulder);
        limb(pt(124, 68 - shLift), pt(rx, ry), 7.5, cShoulder);
        head(pt(110, 48));
        break;

      case 'standing_trunk_twists':
        final hip = pt(110, 116);
        final twist = alt * 18;
        final shL = pt(94 - twist * 0.4, 70);
        final shR = pt(126 + twist * 0.4, 70);
        limb(hip, pt(96, 182), 11, cHip);
        limb(hip, pt(124, 182), 11, cHip);
        limb(hip, pt(110 + twist * 0.25, 70), 16, cCore);
        limb(shL, pt(102 + twist, 90), 7.5, cArm);
        limb(shR, pt(118 + twist, 90), 7.5, cArm);
        head(pt(110 + twist * 0.35, 50));
        crystalCue(pt(90, 102), pt(132, 102));
        break;

      case 'knee_lifts_warm_up':
        final lUp = math.max(0.0, alt);
        final rUp = math.max(0.0, -alt);
        final hip = pt(110, 114);
        final sh = pt(110, 68);
        limb(hip, pt(98, 146 - lUp * 34), 11.5, cHip);
        limb(pt(98, 146 - lUp * 34), pt(98, 182 - lUp * 44), 9, cQuad);
        limb(hip, pt(122, 146 - rUp * 34), 11.5, cHip);
        limb(pt(122, 146 - rUp * 34), pt(122, 182 - rUp * 44), 9, cQuad);
        limb(hip, sh, 15, cCore);
        limb(sh, pt(88, 96), 7.5, cGrey);
        limb(sh, pt(132, 96), 7.5, cGrey);
        head(pt(110, 48));
        pulse(pt(98, 146 - lUp * 34));
        break;

      case 'toe_taps_heel_digs':
        final tap = wave;
        final hip = pt(108, 112);
        final sh = pt(108, 68);
        limb(hip, pt(98, 182), 11, cGrey);
        final heel = pt(118 + tap * 26, 182 - (1 - tap) * 6);
        limb(hip, heel, 10.5, cCalf);
        limb(heel, pt(heel.dx / s + 8, heel.dy / s - 5), 6, cAnkle);
        limb(hip, sh, 15, cGrey);
        limb(sh, pt(88, 98), 7.5, cGrey);
        limb(sh, pt(128, 98), 7.5, cGrey);
        head(pt(108, 48));
        crystalCue(pt(120, 174), pt(146, 174));
        break;

      // 2. JOINT MOBILITY
      case 'ankle_circles':
        propRect(48, 118, 34, 6);
        propRect(50, 76, 5, 112);
        propRect(78, 124, 5, 64);
        final hip = pt(112, 112);
        final sh = pt(112, 68);
        limb(hip, pt(104, 182), 11, cGrey);
        limb(hip, pt(126, 152), 11, cGrey);
        final footC = pt(126, 166);
        orbitGuide(pt(132, 172), 13, 9);
        final toe = pt(132 + math.cos(ang) * 12, 172 + math.sin(ang) * 8);
        limb(pt(126, 152), footC, 9, cCalf);
        limb(footC, toe, 7, cAnkle);
        limb(hip, sh, 15, cGrey);
        limb(sh, pt(76, 98), 7, cGrey);
        head(pt(112, 48));
        break;

      case 'hip_circles':
        final hx = 110 + math.cos(ang) * 14;
        final hy = 114 + math.sin(ang) * 8;
        orbitGuide(pt(110, 114), 16, 8);
        limb(pt(hx, hy), pt(96, 182), 11, cGrey);
        limb(pt(hx, hy), pt(124, 182), 11, cGrey);
        limb(pt(hx, hy), pt(110, 68), 16, cHip);
        limb(pt(110, 70), pt(hx - 10, hy - 4), 7, cGrey);
        limb(pt(110, 70), pt(hx + 10, hy - 4), 7, cGrey);
        head(pt(110, 48));
        break;

      case 'cat_cow':
        propRect(30, 180, 160, 8);
        final arch = alt * 18; // +up = Cat, -down = Cow
        final hip = pt(74, 128);
        final sh = pt(146, 124);
        final mid = pt(110, 126 - arch);
        limb(hip, mid, 14, cLowBack);
        limb(mid, sh, 14, cBack);
        limb(hip, pt(72, 166), 10, cGrey);
        limb(pt(72, 166), pt(48, 178), 8, cGrey);
        limb(sh, pt(148, 178), 7.5, cGrey);
        head(pt(164, 118 + arch * 0.35));
        crystalCue(pt(110, 126), pt(110, 126 - arch * 1.1));
        break;

      case 'thoracic_rotations':
        propRect(72, 130, 56, 8);
        propRect(72, 82, 8, 106);
        propRect(120, 138, 6, 50);
        final rot = alt * 20;
        final hip = pt(98, 126);
        final sh = pt(100, 78);
        limb(hip, pt(140, 132), 11.5, cGrey);
        limb(pt(140, 132), pt(140, 182), 9, cGrey);
        limb(hip, sh, 15, cBack);
        limb(sh, pt(104 + rot, 86), 7.5, cCore);
        head(pt(100 + rot * 0.2, 58));
        crystalCue(pt(90, 96), pt(124, 96));
        break;

      case 'wrist_elbow_mobility':
        final flex = wave;
        final hip = pt(110, 118);
        final sh = pt(110, 72);
        limb(hip, pt(98, 182), 11, cGrey);
        limb(hip, pt(122, 182), 11, cGrey);
        limb(hip, sh, 15, cGrey);
        final lElb = pt(82, 98);
        final rElb = pt(138, 98);
        final lHand = pt(72 - flex * 12, 82 + flex * 22);
        final rHand = pt(148 + flex * 12, 82 + flex * 22);
        limb(pt(94, 74), lElb, 7.5, cArm);
        limb(lElb, lHand, 6.5, cWrist);
        limb(pt(126, 74), rElb, 7.5, cArm);
        limb(rElb, rHand, 6.5, cWrist);
        orbitGuide(rHand, 9, 9);
        orbitGuide(lHand, 9, 9);
        head(pt(110, 52));
        break;

      // 3. DYNAMIC STRETCHING
      case 'leg_swings_forward':
        propRect(50, 44, 10, 144);
        final hip = pt(108, 110);
        final sh = pt(108, 66);
        final swingAngle = alt * 0.75; // radians
        final foot = pt(
          108 + math.sin(swingAngle) * 68,
          110 + math.cos(swingAngle) * 70,
        );
        limb(hip, pt(102, 182), 11, cGrey);
        limb(hip, foot, 11, cHam);
        limb(hip, sh, 15, cHip);
        limb(sh, pt(60, 82), 7, cGrey);
        head(pt(108, 46));
        crystalCue(pt(108, 174), foot);
        break;

      case 'world_greatest_stretch_mod':
        final dip = wave;
        final hip = pt(108 + dip * 12, 116 + dip * 10);
        final sh = pt(112 + dip * 10, 72 + dip * 8);
        limb(hip, pt(146, 134), 11.5, cQuad);
        limb(pt(146, 134), pt(148, 182), 9, cCalf);
        limb(hip, pt(74, 176), 11, cHip);
        limb(hip, sh, 15, cBack);
        limb(sh, pt(112 + dip * 14, 34), 7.5, cShoulder);
        head(pt(114 + dip * 10, 54 + dip * 8));
        crystalCue(pt(118, 76), pt(118 + dip * 14, 30));
        break;

      case 'dynamic_chest_opener':
        final open = wave;
        final hip = pt(110, 114);
        final sh = pt(110, 68);
        limb(hip, pt(98, 182), 11, cGrey);
        limb(hip, pt(122, 182), 11, cGrey);
        limb(hip, sh, 16, cChest);
        final spread = 12 + open * 46;
        limb(pt(96, 70), pt(110 - spread, 74), 7.5, cBack);
        limb(pt(124, 70), pt(110 + spread, 74), 7.5, cBack);
        head(pt(110, 48));
        crystalCue(pt(124, 74), pt(110 + spread, 74));
        crystalCue(pt(96, 74), pt(110 - spread, 74));
        break;

      case 'inchworm_walkout':
        propRect(30, 180, 160, 8);
        final walk = wave;
        final foot = pt(56, 178);
        final hip = pt(64 + walk * 18, 114 + walk * 34);
        final sh = pt(96 + walk * 56, 116 + walk * 20);
        final hands = pt(86 + walk * 84, 176);
        limb(foot, hip, 11, cHam);
        limb(hip, sh, 14, cCore);
        limb(sh, hands, 8, cShoulder);
        head(pt(sh.dx / s + 12, sh.dy / s - 12));
        crystalCue(pt(88, 170), pt(168, 170));
        break;

      case 'side_bends_reach':
        final bend = alt * 18;
        final hip = pt(110, 114);
        final sh = pt(110 + bend, 68);
        limb(hip, pt(98, 182), 11, cGrey);
        limb(hip, pt(122, 182), 11, cGrey);
        limb(hip, sh, 16, cCore);
        if (bend >= 0) {
          limb(sh, pt(126 + bend * 1.4, 34), 7.5, cShoulder);
          limb(sh, pt(132 + bend * 0.5, 108), 7, cGrey);
        } else {
          limb(sh, pt(94 + bend * 1.4, 34), 7.5, cShoulder);
          limb(sh, pt(88 + bend * 0.5, 108), 7, cGrey);
        }
        head(pt(110 + bend * 1.15, 48));
        crystalCue(pt(110, 32), pt(110 + bend * 1.5, 36));
        break;

      // 4. STATIC STRETCHING
      case 'hamstring_stretch':
        propRect(56, 134, 48, 8);
        propRect(58, 90, 6, 98);
        propRect(96, 142, 6, 46);
        final lean = wave * 18;
        final hip = pt(92, 128);
        final sh = pt(98 + lean, 80 + lean * 0.65);
        limb(hip, pt(168, 178), 11.5, cHam);
        limb(hip, pt(106, 182), 10, cGrey);
        limb(hip, sh, 15, cLowBack);
        limb(sh, pt(144 + lean * 0.8, 148), 7, cArm);
        head(pt(sh.dx / s + 6, sh.dy / s - 16));
        crystalCue(pt(132, 126), pt(162, 158));
        break;

      case 'calf_stretch':
        propRect(166, 38, 14, 150);
        final lean = wave * 10;
        final hip = pt(104 + lean * 0.5, 118);
        final sh = pt(124 + lean, 74);
        limb(hip, pt(136, 148), 11, cQuad);
        limb(pt(136, 148), pt(138, 182), 9, cGrey);
        // Back straight leg stretching calf
        limb(hip, pt(64, 182), 10.5, cCalf);
        limb(hip, sh, 15, cGrey);
        limb(sh, pt(166, 86), 7.5, cGrey);
        head(pt(sh.dx / s + 2, 56));
        crystalCue(pt(90, 150), pt(68, 178));
        break;

      case 'hip_flexor_stretch':
        final shift = wave * 14;
        final hip = pt(104 + shift, 122);
        final sh = pt(106 + shift, 74);
        limb(hip, pt(144, 136), 11.5, cQuad);
        limb(pt(144, 136), pt(144, 182), 9, cCalf);
        limb(hip, pt(74, 178), 11, cHip);
        limb(hip, sh, 15, cCore);
        limb(sh, pt(108 + shift, 38), 7, cShoulder);
        head(pt(106 + shift, 54));
        crystalCue(pt(92, 122), pt(132, 122));
        break;

      case 'chest_doorway_stretch':
        propRect(156, 36, 12, 152);
        final lean = wave * 14;
        final hip = pt(96 + lean * 0.5, 116);
        final sh = pt(104 + lean, 72);
        limb(hip, pt(88, 182), 11, cGrey);
        limb(hip, pt(118, 182), 11, cGrey);
        limb(hip, sh, 16, cChest);
        limb(sh, pt(154, 78), 7.5, cShoulder);
        limb(pt(154, 78), pt(154, 54), 6.5, cArm);
        head(pt(sh.dx / s, 52));
        crystalCue(pt(100, 90), pt(134, 90));
        break;

      case 'upper_trapezius_neck_stretch':
        propRect(72, 130, 76, 8);
        propRect(72, 82, 8, 106);
        propRect(140, 138, 6, 50);
        final tilt = alt * 9;
        final hip = pt(110, 126);
        final sh = pt(110, 78);
        limb(hip, pt(110, 182), 12, cGrey);
        limb(hip, sh, 16, cBack);
        limb(sh, pt(88, 108), 7, cGrey);
        limb(sh, pt(132, 108), 7, cGrey);
        limb(sh, pt(110 + tilt * 0.5, 64), 6, cNeck);
        head(pt(110 + tilt, 52), 11, cNeck);
        crystalCue(pt(96, 40), pt(124, 40));
        break;

      // 5. CORE STABILITY
      case 'bird_dog':
        propRect(30, 180, 160, 8);
        final hip = pt(82, 128);
        final sh = pt(142, 124);
        limb(hip, sh, 14, cCore);
        limb(hip, pt(82, 166), 9.5, cGrey);
        limb(pt(82, 166), pt(58, 178), 7.5, cGrey);
        limb(sh, pt(142, 178), 7.5, cShoulder);
        final armEnd = pt(142 + wave * 46, 122 - wave * 6);
        final legEnd = pt(82 - wave * 50, 126 - wave * 4);
        limb(sh, armEnd, 7, cShoulder);
        limb(hip, legEnd, 10, cGlute);
        head(pt(158, 114));
        crystalCue(pt(148, 108), pt(188, 108));
        crystalCue(pt(76, 112), pt(34, 112));
        break;

      case 'dead_bug':
        propRect(30, 180, 160, 8);
        final sh = pt(64, 168);
        final hip = pt(124, 168);
        limb(sh, hip, 14, cCore);
        head(pt(46, 166));
        limb(hip, pt(128, 128), 10, cQuad);
        limb(pt(128, 128), pt(160, 128), 8, cCalf);
        final extLeg = pt(124 + wave * 56, 148 + wave * 16);
        limb(hip, extLeg, 10, cQuad);
        limb(sh, pt(68, 122), 7, cShoulder);
        final extArm = pt(64 - wave * 34, 126 + wave * 30);
        limb(sh, extArm, 7, cShoulder);
        pulse(extLeg);
        break;

      case 'modified_plank':
        propRect(142, 122, 42, 10);
        propRect(148, 132, 7, 56);
        propRect(172, 132, 7, 56);
        final brace = wave * 2;
        final foot = pt(50, 182);
        final hip = pt(94, 138 + brace);
        final sh = pt(136, 94 + brace);
        limb(foot, hip, 11, cQuad);
        limb(hip, sh, 14, cCore);
        limb(sh, pt(154, 122), 7.5, cShoulder);
        head(pt(148, 78 + brace));
        pulse(pt(112, 118));
        break;

      case 'glute_bridge_march':
        propRect(30, 180, 160, 8);
        final sh = pt(64, 170);
        final hip = pt(116, 142);
        final knee = pt(154, 138);
        final foot = pt(158, 178);
        limb(sh, hip, 14, cCore);
        limb(hip, knee, 11.5, cGlute);
        limb(knee, foot, 9, cCalf);
        final lift = wave * 26;
        final liftedKnee = pt(136, 138 - lift);
        limb(hip, liftedKnee, 10.5, cQuad);
        limb(liftedKnee, pt(164, 138 - lift), 8, cCalf);
        head(pt(44, 167));
        crystalCue(pt(146, 148), pt(146, 112));
        break;

      case 'pallof_band_hold':
        propRect(36, 48, 8, 140);
        final press = wave * 28;
        final hip = pt(124, 116);
        final sh = pt(124, 70);
        limb(hip, pt(110, 182), 11, cGrey);
        limb(hip, pt(138, 182), 11, cGrey);
        limb(hip, sh, 16, cCore);
        final hands = pt(124 + press, 86);
        canvas.drawLine(
          pt(42, 86),
          hands,
          Paint()
            ..color = VitalityColors.anatomyCrystalBlue
            ..strokeWidth = 3 * s,
        );
        limb(sh, hands, 8, cShoulder);
        head(pt(124, 50));
        crystalCue(pt(128, 76), pt(156, 76));
        break;

      // 6. LOWER-BODY STRENGTH
      case 'chair_squats':
      case 'sit_to_stand':
        propRect(48, 128, 38, 6);
        propRect(48, 86, 6, 102);
        propRect(80, 134, 5, 54);
        final dip = exerciseId == 'sit_to_stand' ? (1 - wave) : wave;
        final hip = pt(102 - dip * 24, 108 + dip * 20);
        final knee = pt(116 + dip * 14, 146 - dip * 2);
        final ankle = pt(116, 184);
        final sh = pt(106 - dip * 10, 66 + dip * 22);
        final hand = pt(136 + dip * 14, 90 + dip * 4);
        limb(hip, knee, 12, cQuad);
        limb(knee, ankle, 9, cCalf);
        limb(hip, sh, 15, cGlute);
        limb(sh, hand, 8, cArm);
        head(pt(sh.dx / s + 2, sh.dy / s - 16));
        crystalCue(
          pt(154, exerciseId == 'sit_to_stand' ? 132 : 84),
          pt(154, exerciseId == 'sit_to_stand' ? 84 : 132),
        );
        break;

      case 'glute_bridges':
        propRect(30, 180, 160, 8);
        final sh = pt(64, 170);
        final hip = pt(116, 168 - wave * 28);
        final knee = pt(154, 138);
        final foot = pt(158, 178);
        limb(sh, hip, 14, cLowBack);
        limb(hip, knee, 12, cGlute);
        limb(knee, foot, 9, cCalf);
        head(pt(44, 167));
        crystalCue(pt(116, 172), pt(116, 134));
        break;

      case 'calf_raises':
        propRect(48, 44, 10, 144);
        final lift = wave * 15;
        final ankle = pt(114, 180 - lift);
        final knee = pt(114, 136 - lift);
        final hip = pt(112, 96 - lift);
        final sh = pt(112, 54 - lift);
        limb(ankle, knee, 10.5, cCalf);
        limb(knee, hip, 11.5, cQuad);
        limb(hip, sh, 14, cGrey);
        limb(sh, pt(60, 76 - lift * 0.5), 7, cGrey);
        head(pt(112, 38 - lift));
        crystalCue(pt(138, 182), pt(138, 152));
        break;

      case 'supported_step_ups':
        propRect(112, 146, 62, 42);
        final up = wave;
        final hip = pt(96 + up * 36, 108 - up * 26);
        final sh = pt(96 + up * 36, 64 - up * 26);
        final leadKnee = pt(138, 114 - up * 12);
        limb(hip, leadKnee, 11.5, cQuad);
        limb(leadKnee, pt(138, 146), 9, cCalf);
        limb(hip, pt(88 + up * 32, 182 - up * 36), 10, cGlute);
        limb(hip, sh, 14, cCore);
        head(pt(sh.dx / s, sh.dy / s - 16));
        crystalCue(pt(166, 142), pt(166, 102));
        break;

      case 'standing_hip_abduction':
        propRect(48, 116, 34, 6);
        propRect(50, 76, 5, 112);
        propRect(78, 122, 5, 66);
        final out = wave * 34;
        final hip = pt(106, 114);
        final sh = pt(106, 68);
        limb(hip, pt(100, 182), 11, cGrey);
        limb(hip, pt(118 + out, 182 - wave * 12), 11, cHip);
        limb(hip, sh, 15, cGlute);
        limb(sh, pt(76, 98), 7, cGrey);
        head(pt(106, 48));
        crystalCue(pt(122, 166), pt(154, 156));
        break;

      // 7. UPPER-BODY STRENGTH
      case 'wall_push_ups':
        propRect(166, 36, 14, 152);
        final lean = wave * 16;
        final foot = pt(82, 184);
        final hip = pt(98 + lean * 0.6, 126);
        final sh = pt(114 + lean, 74);
        limb(foot, hip, 11, cGrey);
        limb(hip, sh, 14, cCore);
        limb(sh, pt(140 + lean * 0.4, 92), 8, cArm);
        limb(pt(140 + lean * 0.4, 92), pt(166, 82), 7.5, cChest);
        head(pt(118 + lean, 56));
        crystalCue(pt(116, 56), pt(144, 64));
        break;

      case 'incline_push_ups':
        propRect(142, 122, 42, 10);
        propRect(148, 132, 7, 56);
        propRect(172, 132, 7, 56);
        final dip = wave * 18;
        final foot = pt(52, 182);
        final sh = pt(126 + dip * 0.3, 86 + dip);
        limb(foot, sh, 13, cCore);
        limb(sh, pt(148, 122), 7.5, cChest);
        head(pt(136 + dip * 0.3, 68 + dip));
        crystalCue(pt(118, 66), pt(128, 96));
        break;

      case 'band_bicep_curls':
        final curl = wave;
        final hip = pt(110, 116);
        final sh = pt(110, 70);
        limb(hip, pt(96, 182), 11, cGrey);
        limb(hip, pt(124, 182), 11, cGrey);
        limb(hip, sh, 15, cGrey);
        // Band underfoot
        canvas.drawLine(
          pt(96, 182),
          pt(80, 114 - curl * 30),
          Paint()
            ..color = VitalityColors.anatomyCrystalBlue
            ..strokeWidth = 2.6 * s,
        );
        canvas.drawLine(
          pt(124, 182),
          pt(140, 114 - curl * 30),
          Paint()
            ..color = VitalityColors.anatomyCrystalBlue
            ..strokeWidth = 2.6 * s,
        );
        limb(pt(94, 72), pt(84, 100), 8, cArm);
        limb(pt(84, 100), pt(80, 114 - curl * 34), 7, cArm);
        limb(pt(126, 72), pt(136, 100), 8, cArm);
        limb(pt(136, 100), pt(140, 114 - curl * 34), 7, cArm);
        head(pt(110, 50));
        crystalCue(pt(148, 114), pt(148, 82));
        break;

      case 'band_overhead_press':
        final up = wave * 42;
        final hip = pt(110, 116);
        final sh = pt(110, 70);
        limb(hip, pt(96, 182), 11, cGrey);
        limb(hip, pt(124, 182), 11, cGrey);
        limb(hip, sh, 15, cCore);
        limb(pt(94, 72), pt(82, 78 - up), 8, cShoulder);
        limb(pt(126, 72), pt(138, 78 - up), 8, cShoulder);
        head(pt(110, 50));
        crystalCue(pt(148, 78), pt(148, 36));
        break;

      case 'tricep_chair_dips_mod':
        propRect(72, 130, 62, 8);
        propRect(72, 82, 7, 106);
        propRect(127, 138, 6, 50);
        final lift = wave * 12;
        final hip = pt(104, 126 - lift);
        final sh = pt(104, 80 - lift);
        limb(hip, pt(142, 132), 11.5, cGrey);
        limb(pt(142, 132), pt(142, 182), 9, cGrey);
        limb(hip, sh, 15, cGrey);
        limb(sh, pt(88, 106 - lift * 0.5), 8, cArm);
        limb(pt(88, 106 - lift * 0.5), pt(94, 128), 7, cArm);
        head(pt(104, 60 - lift));
        crystalCue(pt(64, 126), pt(64, 102));
        break;

      // 8. BACK STRENGTHENING
      case 'band_seated_row':
        propRect(30, 180, 160, 8);
        final pull = wave * 28;
        final hip = pt(78, 168);
        final sh = pt(76 - wave * 4, 104);
        limb(hip, pt(164, 174), 10.5, cGrey);
        limb(hip, sh, 14, cBack);
        final elbow = pt(74 - wave * 16, 126);
        final hand = pt(118 - pull, 126);
        canvas.drawLine(
          pt(164, 170),
          hand,
          Paint()
            ..color = VitalityColors.anatomyCrystalBlue
            ..strokeWidth = 3 * s,
        );
        limb(sh, elbow, 8, cArm);
        limb(elbow, hand, 7, cArm);
        head(pt(sh.dx / s, 86));
        crystalCue(pt(122, 114), pt(86, 114));
        break;

      case 'prone_y_t_raises':
        final lift = wave;
        final hip = pt(96, 124);
        final sh = pt(124, 92);
        limb(hip, pt(94, 182), 11, cGrey);
        limb(hip, sh, 15, cBack);
        final armEnd = pt(124 - lift * 24, 134 - lift * 42);
        limb(sh, armEnd, 7.5, cShoulder);
        head(pt(136, 76));
        crystalCue(pt(106, 128), pt(98, 92));
        break;

      case 'superman_alternating':
        propRect(30, 180, 160, 8);
        final lift = wave * 16;
        final hip = pt(94, 170);
        final sh = pt(142, 168 - lift * 0.4);
        limb(hip, sh, 13, cLowBack);
        limb(hip, pt(48, 174 - lift), 10, cGlute);
        limb(sh, pt(180, 162 - lift), 7.5, cBack);
        head(pt(154, 154 - lift * 0.4));
        crystalCue(pt(54, 176), pt(54, 150));
        crystalCue(pt(174, 172), pt(174, 146));
        break;

      case 'wall_angels':
        propRect(98, 36, 24, 152);
        final up = wave * 34;
        final hip = pt(110, 118);
        final sh = pt(110, 74);
        limb(hip, pt(98, 182), 11, cGrey);
        limb(hip, pt(122, 182), 11, cGrey);
        limb(hip, sh, 15, cBack);
        limb(pt(94, 74), pt(74, 74 - up * 0.3), 7.5, cShoulder);
        limb(pt(74, 74 - up * 0.3), pt(70, 56 - up), 6.5, cShoulder);
        limb(pt(126, 74), pt(146, 74 - up * 0.3), 7.5, cShoulder);
        limb(pt(146, 74 - up * 0.3), pt(150, 56 - up), 6.5, cShoulder);
        head(pt(110, 54));
        crystalCue(pt(158, 68), pt(158, 28));
        break;

      case 'band_pull_aparts':
        final spread = 16 + wave * 36;
        final hip = pt(110, 116);
        final sh = pt(110, 70);
        limb(hip, pt(98, 182), 11, cGrey);
        limb(hip, pt(122, 182), 11, cGrey);
        limb(hip, sh, 15, cBack);
        limb(pt(94, 72), pt(110 - spread, 74), 7.5, cShoulder);
        limb(pt(126, 72), pt(110 + spread, 74), 7.5, cShoulder);
        canvas.drawLine(
          pt(110 - spread, 74),
          pt(110 + spread, 74),
          Paint()
            ..color = VitalityColors.anatomyCrystalBlue
            ..strokeWidth = 3.2 * s,
        );
        head(pt(110, 50));
        crystalCue(pt(126, 62), pt(150, 62));
        crystalCue(pt(94, 62), pt(70, 62));
        break;

      // 9. FUNCTIONAL MOVEMENTS
      case 'supported_split_squat':
        propRect(48, 116, 34, 6);
        propRect(50, 76, 5, 112);
        propRect(78, 122, 5, 66);
        final drop = wave * 24;
        final hip = pt(112, 116 + drop * 0.7);
        final sh = pt(112, 70 + drop * 0.7);
        limb(hip, pt(146, 134 + drop * 0.4), 11.5, cQuad);
        limb(pt(146, 134 + drop * 0.4), pt(146, 182), 9, cCalf);
        limb(hip, pt(88, 148 + drop * 0.8), 11, cGlute);
        limb(pt(88, 148 + drop * 0.8), pt(78, 182), 8.5, cCalf);
        limb(hip, sh, 15, cCore);
        limb(sh, pt(76, 98 + drop * 0.4), 7, cGrey);
        head(pt(112, 50 + drop * 0.7));
        crystalCue(pt(162, 108), pt(162, 140));
        break;

      case 'hip_hinge_drill':
        final hinge = wave;
        final hip = pt(106 - hinge * 18, 114);
        final sh = pt(108 + hinge * 28, 68 + hinge * 28);
        limb(hip, pt(112, 148), 11.5, cHam);
        limb(pt(112, 148), pt(112, 182), 9, cGrey);
        limb(hip, sh, 15, cLowBack);
        limb(sh, pt(sh.dx / s - 6, hip.dy / s + 6), 7, cGrey);
        head(pt(sh.dx / s + 8, sh.dy / s - 14));
        crystalCue(pt(106, 114), pt(74, 114));
        break;

      case 'farmer_carry_walk':
        final stride = alt * 18;
        final hip = pt(110, 112);
        final sh = pt(110, 68);
        limb(hip, pt(110 + stride, 180), 10.5, cGlute);
        limb(hip, pt(110 - stride, 180), 10.5, cCalf);
        limb(hip, sh, 16, cCore);
        limb(pt(94, 70), pt(86, 114), 7.5, cArm);
        limb(pt(126, 70), pt(134, 114), 7.5, cArm);
        propRect(79, 112, 14, 10, VitalityColors.anatomyCrystalBlue);
        propRect(127, 112, 14, 10, VitalityColors.anatomyCrystalBlue);
        head(pt(110, 48));
        break;

      case 'diagonal_woodchop':
        final chop = wave;
        final hip = pt(110, 114);
        final sh = pt(110 + (chop - 0.5) * 12, 70);
        limb(hip, pt(94, 182), 11, cHip);
        limb(hip, pt(126, 182), 11, cHip);
        limb(hip, sh, 16, cCore);
        final hands = pt(80 + chop * 68, 128 - chop * 74);
        limb(sh, hands, 8, cShoulder);
        head(pt(sh.dx / s, 50));
        crystalCue(pt(82, 126), pt(146, 56));
        break;

      // 10. CARDIOVASCULAR
      case 'gentle_walking':
      case 'brisk_walking':
      case 'interval_brisk_walk':
        final speed = exerciseId == 'gentle_walking' ? 1.0 : 1.5;
        final sw = math.sin(ang * speed) *
            (exerciseId == 'gentle_walking' ? 20 : 28);
        final lean = exerciseId == 'gentle_walking' ? 4.0 : 10.0;
        final hip = pt(110, 112);
        final sh = pt(110 + lean, 68);
        limb(hip, pt(110 + sw, 180 - (sw > 0 ? sw * 0.4 : 0)), 10.5, cQuad);
        limb(hip, pt(110 - sw, 180 - (sw < 0 ? -sw * 0.4 : 0)), 10.5, cCalf);
        limb(hip, sh, 15, cCore);
        limb(sh, pt(110 - sw * 0.75, 94), 7.5, cArm);
        limb(sh, pt(110 + sw * 0.75, 94), 7.5, cArm);
        head(pt(112 + lean, 48));
        crystalCue(pt(138, 62), pt(168, 62));
        break;

      case 'stationary_cycling':
        canvas.drawCircle(
          pt(78, 152),
          22 * s,
          Paint()
            ..color = const Color(0xFFD5E1EE)
            ..style = PaintingStyle.stroke
            ..strokeWidth = 4 * s,
        );
        propRect(86, 108, 22, 6);
        final pedal = pt(
          120 + math.cos(ang) * 16,
          152 + math.sin(ang) * 16,
        );
        final hip = pt(96, 102);
        final sh = pt(118, 66);
        final knee = pt(116 + math.cos(ang) * 8, 126 + math.sin(ang) * 6);
        limb(hip, knee, 11.5, cQuad);
        limb(knee, pedal, 9, cCalf);
        limb(hip, sh, 14, cCore);
        limb(sh, pt(146, 84), 7, cGrey);
        head(pt(122, 48));
        orbitGuide(pt(120, 152), 16, 16);
        break;

      case 'step_touch_cardio':
        final side = alt * 26;
        final hip = pt(110 + side * 0.6, 114);
        final sh = pt(110 + side * 0.6, 68);
        limb(hip, pt(94 + side * 0.4, 182), 10.5, cQuad);
        limb(hip, pt(126 + side, 180), 10.5, cHip);
        limb(hip, sh, 15, cCore);
        limb(sh, pt(86 + side * 0.5, 86 - wave * 12), 7.5, cArm);
        limb(sh, pt(134 + side * 0.5, 86 - wave * 12), 7.5, cArm);
        head(pt(110 + side * 0.6, 48));
        crystalCue(pt(88, 174), pt(136, 174));
        break;

      // 11. BALANCE & COORDINATION
      case 'heel_to_toe_walking':
        propRect(46, 44, 10, 144);
        final step = wave;
        final hip = pt(108, 112);
        final sh = pt(108, 68);
        limb(hip, pt(104, 182), 10.5, cAnkle);
        final frontFoot = pt(114 + step * 18, 182 - (1 - step) * 8);
        limb(hip, frontFoot, 10.5, cHip);
        limb(hip, sh, 15, cCore);
        limb(sh, pt(82, 92), 7, cGrey);
        limb(sh, pt(134, 92), 7, cGrey);
        head(pt(108, 48));
        crystalCue(pt(106, 176), pt(134, 176));
        break;

      case 'supported_single_leg_balance':
        propRect(48, 116, 34, 6);
        propRect(50, 76, 5, 112);
        propRect(78, 122, 5, 66);
        final hip = pt(110, 112);
        final sh = pt(110, 68);
        limb(hip, pt(104, 182), 11, cAnkle);
        final lift = 18 + wave * 10;
        limb(hip, pt(130, 138 - lift * 0.3), 11, cHip);
        limb(pt(130, 138 - lift * 0.3), pt(124, 170 - lift), 8.5, cGrey);
        limb(hip, sh, 15, cCore);
        limb(sh, pt(76, 98), 7, cGrey);
        limb(sh, pt(132, 92), 7, cGrey);
        head(pt(110, 48));
        pulse(pt(104, 182));
        break;

      case 'weight_shifts_lateral':
        final shift = alt * 18;
        final hip = pt(110 + shift, 114);
        final sh = pt(110 + shift * 0.9, 68);
        limb(hip, pt(90, 182), 11, cHip);
        limb(hip, pt(130, 182), 11, cHip);
        limb(hip, sh, 15, cCore);
        limb(sh, pt(88 + shift, 96), 7, cGrey);
        limb(sh, pt(132 + shift, 96), 7, cGrey);
        head(pt(110 + shift * 0.9, 48));
        crystalCue(pt(92, 114), pt(128, 114));
        break;

      case 'clock_reach_balance':
        propRect(48, 116, 34, 6);
        propRect(50, 76, 5, 112);
        propRect(78, 122, 5, 66);
        final reach = wave * 34;
        final hip = pt(110, 114);
        final sh = pt(110, 68);
        limb(hip, pt(102, 148), 11.5, cQuad);
        limb(pt(102, 148), pt(102, 182), 9, cAnkle);
        limb(hip, pt(122 + reach, 180), 10, cHip);
        limb(hip, sh, 15, cCore);
        limb(sh, pt(76, 98), 7, cGrey);
        head(pt(110, 48));
        crystalCue(pt(120, 174), pt(156, 174));
        break;

      case 'standing_march_pause':
        final hold = wave > 0.35 ? 1.0 : wave / 0.35;
        final hip = pt(110, 112);
        final sh = pt(110, 68);
        limb(hip, pt(102, 182), 11, cGrey);
        limb(hip, pt(124, 146 - hold * 34), 11, cHip);
        limb(pt(124, 146 - hold * 34), pt(124, 182 - hold * 44), 8.5, cQuad);
        limb(hip, sh, 15, cCore);
        limb(sh, pt(88, 92 - hold * 22), 7.5, cArm);
        limb(sh, pt(132, 96), 7, cGrey);
        head(pt(110, 48));
        if (wave > 0.35) pulse(pt(124, 112));
        break;

      // 12. COOL-DOWN & RECOVERY
      case 'diaphragmatic_breathing':
        propRect(72, 130, 76, 8);
        propRect(72, 82, 8, 106);
        propRect(140, 138, 6, 50);
        final expand = wave * 6;
        final hip = pt(110, 126);
        final sh = pt(110, 78);
        limb(hip, pt(110, 182), 12, cGrey);
        limb(hip, sh, 16 + expand, cCore);
        limb(sh, pt(110, 104), 7, cGrey);
        head(pt(110, 56));
        pulse(pt(110, 102));
        break;

      case 'childs_pose_supported':
        propRect(30, 180, 160, 8);
        final sink = wave * 8;
        final foot = pt(56, 178);
        final hip = pt(76, 156 + sink);
        final sh = pt(132, 164 + sink);
        limb(foot, hip, 11, cGlute);
        limb(hip, sh, 14, cLowBack);
        limb(sh, pt(178, 176), 7, cShoulder);
        head(pt(144, 170 + sink), 9.5);
        crystalCue(pt(114, 144), pt(84, 152));
        break;

      case 'supine_knee_to_chest':
        propRect(30, 180, 160, 8);
        final pull = wave * 18;
        final sh = pt(64, 170);
        final hip = pt(124, 170);
        limb(sh, hip, 14, cLowBack);
        limb(hip, pt(178, 174), 10, cGrey);
        final knee = pt(120 - pull, 134);
        limb(hip, knee, 11, cGlute);
        limb(sh, knee, 7, cArm);
        head(pt(46, 168));
        crystalCue(pt(132, 124), pt(104, 132));
        break;

      case 'supine_gentle_twist':
        propRect(30, 180, 160, 8);
        final twist = alt * 22;
        final sh = pt(64, 170);
        final hip = pt(124, 170);
        limb(sh, hip, 14, cLowBack);
        limb(hip, pt(146, 134 + twist.abs() * 0.4), 11, cGlute);
        limb(pt(146, 134 + twist.abs() * 0.4), pt(164 + twist * 0.6, 164), 9, cHip);
        limb(sh, pt(72, 138), 7, cChest);
        head(pt(46, 168));
        crystalCue(pt(138, 128), pt(166, 148));
        break;

      case 'seated_forward_unwind':
      default:
        propRect(72, 130, 56, 8);
        propRect(72, 82, 8, 106);
        propRect(120, 138, 6, 50);
        final fold = wave * 28;
        final hip = pt(98, 126);
        final sh = pt(104 + fold, 78 + fold * 0.9);
        limb(hip, pt(140, 132), 11.5, cGrey);
        limb(pt(140, 132), pt(140, 182), 9, cGrey);
        limb(hip, sh, 15, cBack);
        limb(sh, pt(134 + fold * 0.4, 130), 7, cShoulder);
        head(pt(sh.dx / s + 6, sh.dy / s - 14));
        crystalCue(pt(112, 74), pt(134, 104));
        break;
    }
  }

  @override
  bool shouldRepaint(covariant _ExerciseAnimPainter oldDelegate) {
    return oldDelegate.wave != wave ||
        oldDelegate.rawT != rawT ||
        oldDelegate.exerciseId != exerciseId;
  }
}
