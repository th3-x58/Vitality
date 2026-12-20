import 'package:material_ui/material_ui.dart';
import 'package:flutter_svg/flutter_svg.dart';
import '../theme/vitality_theme.dart';

/// Displays an exercise's bundled anatomical SVG illustration with optional
/// primary (Warm Yellow) / secondary (Deep Maroon) colour key.
class ExerciseIllustration extends StatelessWidget {
  const ExerciseIllustration({
    super.key,
    required this.assetPath,
    this.size = 160,
    this.borderRadius = 16,
    this.showLegend = false,
  });

  final String assetPath;
  final double size;
  final double borderRadius;
  final bool showLegend;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(borderRadius),
          child: Container(
            width: size,
            height: size,
            decoration: BoxDecoration(
              color: VitalityColors.surfaceElevated,
              borderRadius: BorderRadius.circular(borderRadius),
              border: Border.all(color: VitalityColors.border, width: 1),
            ),
            child: SvgPicture.asset(
              assetPath,
              fit: BoxFit.contain,
            ),
          ),
        ),
        if (showLegend) ...[
          const SizedBox(height: 8),
          const Wrap(
            spacing: 14,
            runSpacing: 4,
            alignment: WrapAlignment.center,
            children: [
              _LegendItem(
                color: VitalityColors.anatomyScarlet,
                label: 'Primary targeted',
              ),
              _LegendItem(
                color: VitalityColors.anatomyCrystalBlue,
                label: 'Secondary support',
              ),
              _LegendItem(
                color: VitalityColors.anatomyGrey,
                label: 'Neutral',
              ),
            ],
          ),
        ],
      ],
    );
  }
}

class _LegendItem extends StatelessWidget {
  const _LegendItem({required this.color, required this.label});

  final Color color;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 10,
          height: 10,
          decoration: BoxDecoration(
            color: color,
            shape: BoxShape.circle,
            border: Border.all(color: const Color(0x33242424)),
          ),
        ),
        const SizedBox(width: 5),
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
