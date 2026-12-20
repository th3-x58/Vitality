import 'dart:ui';
import 'package:material_ui/material_ui.dart';
import '../theme/vitality_theme.dart';

/// Calm editorial header with generous whitespace and subtle uppercase eyebrow.
class EditorialHeader extends StatelessWidget {
  const EditorialHeader({
    super.key,
    required this.eyebrow,
    required this.title,
    this.subtitle,
    this.trailing,
  });

  final String eyebrow;
  final String title;
  final String? subtitle;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(22, 16, 22, 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  eyebrow.toUpperCase(),
                  style: Theme.of(context).textTheme.labelSmall?.copyWith(
                        color: VitalityColors.primaryDark,
                        letterSpacing: 1.0,
                      ),
                ),
                const SizedBox(height: 4),
                Text(
                  title,
                  style: Theme.of(context).textTheme.displaySmall,
                ),
                if (subtitle != null) ...[
                  const SizedBox(height: 4),
                  Text(
                    subtitle!,
                    style: Theme.of(context).textTheme.bodyMedium,
                  ),
                ],
              ],
            ),
          ),
          if (trailing != null) ...[
            const SizedBox(width: 12),
            trailing!,
          ],
        ],
      ),
    );
  }
}

/// Clean section heading with generous breathing room.
class SectionHeading extends StatelessWidget {
  const SectionHeading({
    super.key,
    required this.title,
    this.actionLabel,
    this.onAction,
  });

  final String title;
  final String? actionLabel;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(22, 22, 22, 10),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Expanded(
            child: Text(
              title,
              style: Theme.of(context).textTheme.titleLarge,
            ),
          ),
          if (actionLabel != null && onAction != null)
            TextButton(
              onPressed: onAction,
              style: TextButton.styleFrom(
                foregroundColor: VitalityColors.primaryDark,
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                minimumSize: Size.zero,
                tapTargetSize: MaterialTapTargetSize.shrinkWrap,
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    actionLabel!,
                    style: const TextStyle(
                      fontWeight: FontWeight.w600,
                      fontSize: 14,
                    ),
                  ),
                  const SizedBox(width: 2),
                  const Icon(Icons.chevron_right_rounded, size: 18),
                ],
              ),
            ),
        ],
      ),
    );
  }
}

/// Soft Pure White rounded card (20-24px) with ultra-subtle border & shadow.
class VitalityCard extends StatelessWidget {
  const VitalityCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(18),
    this.color = VitalityColors.surface,
    this.onTap,
    this.borderRadius = 22,
    this.borderColor = VitalityColors.border,
  });

  final Widget child;
  final EdgeInsetsGeometry padding;
  final Color color;
  final VoidCallback? onTap;
  final double borderRadius;
  final Color borderColor;

  @override
  Widget build(BuildContext context) {
    final shape = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(borderRadius),
      side: BorderSide(color: borderColor, width: 1),
    );

    return DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(borderRadius),
        boxShadow: const [
          BoxShadow(
            color: Color(0x081B2838),
            blurRadius: 14,
            offset: Offset(0, 4),
          ),
        ],
      ),
      child: Material(
        color: color,
        shape: shape,
        clipBehavior: Clip.antiAlias,
        child: onTap == null
            ? Padding(padding: padding, child: child)
            : InkWell(
                onTap: onTap,
                child: Padding(padding: padding, child: child),
              ),
      ),
    );
  }
}

/// Soft pill-shaped action button in Sage Green / Pale Mint.
class AppleMusicActionButton extends StatelessWidget {
  const AppleMusicActionButton({
    super.key,
    required this.label,
    required this.icon,
    required this.onPressed,
    this.isPrimary = true,
    this.isCompact = false,
  });

  final String label;
  final IconData icon;
  final VoidCallback? onPressed;
  final bool isPrimary;
  final bool isCompact;

  @override
  Widget build(BuildContext context) {
    final bgColor =
        isPrimary ? VitalityColors.primaryDark : VitalityColors.secondary;
    final fgColor = isPrimary ? Colors.white : VitalityColors.primaryDark;

    return FilledButton.icon(
      onPressed: onPressed,
      icon: Icon(icon, size: isCompact ? 18 : 20),
      label: Text(
        label,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
      ),
      style: FilledButton.styleFrom(
        backgroundColor: bgColor,
        foregroundColor: fgColor,
        minimumSize: Size(0, isCompact ? 42 : 50),
        padding: EdgeInsets.symmetric(
          horizontal: isCompact ? 16 : 22,
          vertical: isCompact ? 10 : 14,
        ),
        shape: const StadiumBorder(),
        elevation: 0,
      ),
    );
  }
}

/// Circular progress ring inspired by Gentler Streak's calm progress dial.
class GentleProgressRing extends StatelessWidget {
  const GentleProgressRing({
    super.key,
    required this.progress, // 0.0 .. 1.0
    required this.centerText,
    this.size = 74,
    this.strokeWidth = 7,
    this.activeColor = VitalityColors.primary,
    this.trackColor = VitalityColors.secondary,
  });

  final double progress;
  final String centerText;
  final double size;
  final double strokeWidth;
  final Color activeColor;
  final Color trackColor;

  @override
  Widget build(BuildContext context) {
    final clamped = progress.clamp(0.0, 1.0);
    return SizedBox(
      width: size,
      height: size,
      child: Stack(
        alignment: Alignment.center,
        children: [
          SizedBox(
            width: size,
            height: size,
            child: CircularProgressIndicator(
              value: clamped,
              strokeWidth: strokeWidth,
              strokeCap: StrokeCap.round,
              backgroundColor: trackColor,
              color: VitalityColors.primaryDark,
            ),
          ),
          Text(
            centerText,
            style: const TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w700,
              color: VitalityColors.textPrimary,
            ),
          ),
        ],
      ),
    );
  }
}

/// Frosted Warm Ivory bottom navigation container.
class FrostedSurface extends StatelessWidget {
  const FrostedSurface({
    super.key,
    required this.child,
    this.borderRadius = BorderRadius.zero,
    this.showTopBorder = true,
  });

  final Widget child;
  final BorderRadius borderRadius;
  final bool showTopBorder;

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: borderRadius,
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 18, sigmaY: 18),
        child: Container(
          decoration: BoxDecoration(
            color: VitalityColors.background.withValues(alpha: 0.9),
            border: showTopBorder
                ? const Border(
                    top: BorderSide(color: VitalityColors.border, width: 0.8),
                  )
                : Border.all(color: VitalityColors.border, width: 0.8),
            borderRadius: borderRadius,
          ),
          child: child,
        ),
      ),
    );
  }
}

/// Soft pill 2-option switcher (DAILY / WEEKLY).
class AppleSegmentedPill extends StatelessWidget {
  const AppleSegmentedPill({
    super.key,
    required this.options,
    required this.selectedIndex,
    required this.onChanged,
  });

  final List<String> options;
  final int selectedIndex;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: VitalityColors.surface,
        borderRadius: BorderRadius.circular(28),
        border: Border.all(color: VitalityColors.border),
      ),
      child: Row(
        children: List.generate(options.length, (i) {
          final isSelected = i == selectedIndex;
          return Expanded(
            child: GestureDetector(
              onTap: () => onChanged(i),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                curve: Curves.easeOutCubic,
                padding: const EdgeInsets.symmetric(vertical: 10),
                decoration: BoxDecoration(
                  color: isSelected
                      ? VitalityColors.secondary
                      : Colors.transparent,
                  borderRadius: BorderRadius.circular(24),
                ),
                alignment: Alignment.center,
                child: Text(
                  options[i],
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 0.6,
                    color: isSelected
                        ? VitalityColors.textPrimary
                        : VitalityColors.textSecondary,
                  ),
                ),
              ),
            ),
          );
        }),
      ),
    );
  }
}

/// Soft rounded badge pill.
class VitalityBadge extends StatelessWidget {
  const VitalityBadge({
    super.key,
    required this.label,
    this.backgroundColor = VitalityColors.secondary,
    this.textColor = VitalityColors.textPrimary,
    this.icon,
  });

  final String label;
  final Color backgroundColor;
  final Color textColor;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 5),
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[
            Icon(icon, size: 13, color: textColor),
            const SizedBox(width: 5),
          ],
          Text(
            label,
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: textColor,
            ),
          ),
        ],
      ),
    );
  }
}
