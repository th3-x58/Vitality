import 'package:material_ui/material_ui.dart';
import '../../core/l10n/app_strings.dart';
import '../../core/theme/vitality_theme.dart';
import '../../core/widgets/animated_exercise_demo.dart';
import '../../core/widgets/apple_music_components.dart';
import '../../models/exercise.dart';
import '../../models/workout_plan.dart';

/// Enlarged pop-up dialog when tapping any exercise card (no cluttered `i` icon).
Future<void> showExerciseDetailSheet(
  BuildContext context, {
  required Exercise exercise,
  PlannedExercise? planned,
  AppLanguage language = AppLanguage.en,
  VoidCallback? onStartSingle,
}) {
  return showGeneralDialog<void>(
    context: context,
    barrierDismissible: true,
    barrierLabel: 'Close',
    barrierColor: const Color(0x661B2838),
    transitionDuration: const Duration(milliseconds: 240),
    pageBuilder: (ctx, _, _) => SafeArea(
      child: Center(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 20),
          child: Material(
            color: VitalityColors.background,
            borderRadius: BorderRadius.circular(28),
            clipBehavior: Clip.antiAlias,
            child: ConstrainedBox(
              constraints: BoxConstraints(
                maxWidth: 520,
                maxHeight: MediaQuery.of(ctx).size.height * 0.86,
              ),
              child: _ExerciseDetailBody(
                exercise: exercise,
                planned: planned,
                language: language,
                onStartSingle: onStartSingle,
              ),
            ),
          ),
        ),
      ),
    ),
    transitionBuilder: (ctx, anim, _, child) {
      final curved = CurvedAnimation(parent: anim, curve: Curves.easeOutBack);
      return FadeTransition(
        opacity: anim,
        child: ScaleTransition(
          scale: Tween<double>(begin: 0.9, end: 1.0).animate(curved),
          child: child,
        ),
      );
    },
  );
}

class _ExerciseDetailBody extends StatelessWidget {
  const _ExerciseDetailBody({
    required this.exercise,
    required this.planned,
    required this.language,
    this.onStartSingle,
  });

  final Exercise exercise;
  final PlannedExercise? planned;
  final AppLanguage language;
  final VoidCallback? onStartSingle;

  @override
  Widget build(BuildContext context) {
    final strings = AppStrings(language);
    final loc = exercise.localized(language.code);
    final sets = planned?.sets ?? exercise.sets;
    final reps = planned?.repetitions ?? exercise.repetitions;
    final duration = planned?.durationSeconds ?? exercise.durationSeconds;
    final rest = planned?.restSeconds ?? exercise.restSeconds;
    final exTitle = loc.name;
    final catTitle = strings.categoryName(exercise.category);

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 14, 12, 6),
          child: Row(
            children: [
              Expanded(
                child: Text(
                  catTitle.toUpperCase(),
                  style: Theme.of(context).textTheme.labelSmall?.copyWith(
                        color: VitalityColors.primaryDark,
                        letterSpacing: 1.0,
                      ),
                ),
              ),
              IconButton(
                onPressed: () => Navigator.pop(context),
                icon: const Icon(Icons.close_rounded),
              ),
            ],
          ),
        ),
        Flexible(
          child: ListView(
            key: const Key('exercise_detail_list'),
            padding: const EdgeInsets.fromLTRB(20, 4, 20, 22),
            children: [
              Center(
                child: AnimatedExerciseDemo(
                  exerciseId: exercise.id,
                  pose: exercise.pose,
                  anatomyPrimary: exercise.anatomyPrimary,
                  anatomySecondary: exercise.anatomySecondary,
                  size: 204,
                  language: language,
                  showLegend: true,
                ),
              ),
              const SizedBox(height: 14),
              Text(
                exTitle,
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.headlineMedium,
              ),
              const SizedBox(height: 10),
              Wrap(
                alignment: WrapAlignment.center,
                spacing: 8,
                runSpacing: 8,
                children: [
                  VitalityBadge(
                    label: '$sets sets',
                    icon: Icons.repeat_rounded,
                  ),
                  if (reps != null)
                    VitalityBadge(
                      label: '$reps reps',
                      icon: Icons.fitness_center_outlined,
                    )
                  else
                    VitalityBadge(
                      label: duration >= 60
                          ? '${(duration / 60).round()} min'
                          : '${duration}s hold',
                      icon: Icons.timer_outlined,
                    ),
                  VitalityBadge(
                    label: '${rest}s rest',
                    icon: Icons.hourglass_bottom_rounded,
                    backgroundColor: VitalityColors.surfaceElevated,
                  ),
                ],
              ),
              if (planned?.cautionNote != null) ...[
                const SizedBox(height: 12),
                VitalityCard(
                  color: VitalityColors.warningSoft,
                  borderColor: VitalityColors.anatomyScarlet,
                  padding: const EdgeInsets.all(12),
                  child: Row(
                    children: [
                      const Icon(
                        Icons.health_and_safety_outlined,
                        color: VitalityColors.warning,
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          planned!.cautionNote!,
                          style: const TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
              const SizedBox(height: 16),
              _CompactSection(
                title: strings.tr('how_to_do'),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      loc.startingPosition,
                      style: const TextStyle(fontWeight: FontWeight.w600),
                    ),
                    const SizedBox(height: 8),
                    for (var i = 0; i < loc.executionInstructions.length; i++)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 5),
                        child: Text('${i + 1}. ${loc.executionInstructions[i]}'),
                      ),
                    const SizedBox(height: 4),
                    Text(
                      '${strings.tr('breathing')}: ${loc.breathingInstructions}',
                      style: Theme.of(context).textTheme.bodyMedium,
                    ),
                  ],
                ),
              ),
              _CompactSection(
                title: strings.tr('targeted_benefits'),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '${loc.primaryMuscles.join(', ')} · ${loc.bodyRegions.join(', ')}',
                      style: const TextStyle(fontWeight: FontWeight.w600),
                    ),
                    const SizedBox(height: 6),
                    for (final b in loc.benefits)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 3),
                        child: Text('• $b'),
                      ),
                  ],
                ),
              ),
              _CompactSection(
                title: strings.tr('safety_mistakes'),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    for (final s in loc.safetyPrecautions)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 3),
                        child: Text('• $s'),
                      ),
                    const SizedBox(height: 6),
                    Text(
                      '${strings.tr('avoid_mistakes')}: ${loc.commonMistakes.join(' · ')}',
                      style: Theme.of(context).textTheme.bodyMedium,
                    ),
                    const SizedBox(height: 6),
                    Text('${strings.tr('easier')}: ${loc.easierVariation}'),
                    const SizedBox(height: 4),
                    Text('${strings.tr('harder')}: ${loc.harderVariation}'),
                  ],
                ),
              ),
            ],
          ),
        ),
        if (onStartSingle != null)
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 4, 20, 18),
            child: SizedBox(
              width: double.infinity,
              child: AppleMusicActionButton(
                label: strings.tr('start_workout'),
                icon: Icons.play_arrow_rounded,
                onPressed: () {
                  Navigator.pop(context);
                  onStartSingle!();
                },
              ),
            ),
          ),
      ],
    );
  }
}

class _CompactSection extends StatelessWidget {
  const _CompactSection({required this.title, required this.child});

  final String title;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: VitalityCard(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              style: const TextStyle(
                fontSize: 13.5,
                fontWeight: FontWeight.w700,
                color: VitalityColors.primaryDark,
              ),
            ),
            const SizedBox(height: 6),
            child,
          ],
        ),
      ),
    );
  }
}
