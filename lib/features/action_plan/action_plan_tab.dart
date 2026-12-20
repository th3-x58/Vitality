import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/l10n/app_strings.dart';
import '../../core/theme/vitality_theme.dart';
import '../../core/widgets/apple_music_components.dart';
import '../../core/widgets/exercise_illustration.dart';
import '../../models/exercise.dart';
import '../../models/workout_plan.dart';
import '../../state/vitality_providers.dart';
import 'exercise_detail_sheet.dart';
import 'workout_player_screen.dart';

class ActionPlanTab extends ConsumerStatefulWidget {
  const ActionPlanTab({super.key});

  @override
  ConsumerState<ActionPlanTab> createState() => _ActionPlanTabState();
}

class _ActionPlanTabState extends ConsumerState<ActionPlanTab> {
  late int _selectedDayIndex;

  @override
  void initState() {
    super.initState();
    _selectedDayIndex = DateTime.now().weekday;
  }

  String _greeting(AppLanguage lang) {
    final hour = DateTime.now().hour;
    return switch (lang) {
      AppLanguage.hi => hour < 12
          ? 'सुप्रभात'
          : (hour < 17 ? 'नमस्कार' : 'शुभ संध्या'),
      AppLanguage.mr => hour < 12
          ? 'सुप्रभात'
          : (hour < 17 ? 'नमस्कार' : 'शुभ संध्या'),
      AppLanguage.en => hour < 12
          ? 'Good Morning'
          : (hour < 17 ? 'Good Afternoon' : 'Good Evening'),
    };
  }

  @override
  Widget build(BuildContext context) {
    final appState = ref.watch(vitalityAppProvider);
    final lang = ref.watch(languageProvider);
    final strings = ref.watch(appStringsProvider);

    if (appState.isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    final profile = appState.profile;
    final plan = appState.weeklyPlan;

    if (profile == null || plan == null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: VitalityCard(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(
                  Icons.spa_outlined,
                  size: 46,
                  color: VitalityColors.primaryDark,
                ),
                const SizedBox(height: 12),
                Text(
                  'Complete Your Personal Profile',
                  style: Theme.of(context).textTheme.titleLarge,
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 8),
                Text(
                  'Share your goals and comfort preferences to build a calm, sustainable weekly routine.',
                  style: Theme.of(context).textTheme.bodyMedium,
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 16),
                AppleMusicActionButton(
                  label: 'Set Up Profile',
                  icon: Icons.person_outline_rounded,
                  onPressed: () =>
                      ref.read(tabIndexProvider.notifier).setTab(0),
                ),
              ],
            ),
          ),
        ),
      );
    }

    final todayIso = DateFormat('yyyy-MM-dd').format(DateTime.now());
    final todayWeekday = DateTime.now().weekday;
    final todayWorkout = plan.dayForWeekday(todayWeekday);
    final selectedDay = plan.dayForWeekday(_selectedDayIndex);

    final todaySessions =
        appState.sessions.where((s) => s.dateIso == todayIso).toList();
    final todayCompletion = todaySessions.isNotEmpty
        ? todaySessions.first.completionPercentage
        : 0.0;

    final weekDates = _currentWeekDateIsos();
    final completedThisWeekDays = appState.sessions
        .where((s) =>
            weekDates.contains(s.dateIso) && s.completedExerciseCount > 0)
        .map((s) => s.dayIndex)
        .toSet();

    final namePart =
        profile.name.trim().isEmpty ? '' : ', ${profile.name.trim()}';

    return ListView(
      padding: const EdgeInsets.only(bottom: 120),
      children: [
        EditorialHeader(
          eyebrow: 'Vyayam · ${DateFormat('EEEE, MMM d').format(DateTime.now())}',
          title: '${_greeting(lang)}$namePart',
          subtitle: strings.tr('gentle_motto'),
          trailing: _CompactLangPill(
            current: lang,
            onChanged: (l) => ref.read(languageProvider.notifier).setLanguage(l),
          ),
        ),
        // Calm Gentle Progress Today Hero Card with Circular Ring
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: _GentleTodayCard(
            day: todayWorkout,
            completionPct: todayCompletion,
            weeklyDoneCount: completedThisWeekDays.length,
            weeklyPlannedCount: plan.activeDaysCount,
            strings: strings,
            onStartWorkout: () => _launchWorkout(context, todayWorkout),
            onViewTracker: () => ref.read(tabIndexProvider.notifier).setTab(2),
          ),
        ),
        if (plan.safetyBanner != null) ...[
          const SizedBox(height: 12),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: VitalityCard(
              color: VitalityColors.warningSoft,
              borderColor: VitalityColors.anatomyScarlet,
              padding: const EdgeInsets.all(14),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Icon(
                    Icons.health_and_safety_outlined,
                    color: VitalityColors.warning,
                    size: 20,
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      plan.safetyBanner!,
                      style: const TextStyle(fontSize: 12.5, height: 1.4),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
        SectionHeading(
          title: strings.tr('weekly_programme'),
          actionLabel: '${strings.tr('library')} (${appState.exercises.length})',
          onAction: () => _openExerciseLibrary(context, appState.exercises, lang),
        ),
        // Clean minimal 7-day pill selector (replaces heavy multi-line cards)
        SizedBox(
          height: 70,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 20),
            itemCount: plan.days.length,
            separatorBuilder: (_, _) => const SizedBox(width: 8),
            itemBuilder: (_, idx) {
              final d = plan.days[idx];
              final isSelected = d.dayIndex == _selectedDayIndex;
              final isDone = completedThisWeekDays.contains(d.dayIndex);
              final isToday = d.dayIndex == todayWeekday;
              return GestureDetector(
                onTap: () => setState(() => _selectedDayIndex = d.dayIndex),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 180),
                  width: 64,
                  padding: const EdgeInsets.symmetric(vertical: 8),
                  decoration: BoxDecoration(
                    color: isSelected
                        ? VitalityColors.primary
                        : VitalityColors.surface,
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(
                      color: isSelected
                          ? VitalityColors.primaryDark
                          : (isToday
                              ? VitalityColors.primary
                              : VitalityColors.border),
                      width: isToday ? 1.5 : 1,
                    ),
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        d.dayName.substring(0, 3),
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                          color: isSelected
                              ? VitalityColors.textPrimary
                              : VitalityColors.textSecondary,
                        ),
                      ),
                      const SizedBox(height: 6),
                      if (isDone)
                        const Icon(
                          Icons.check_circle_rounded,
                          size: 16,
                          color: VitalityColors.success,
                        )
                      else if (d.isRestDay)
                        const Icon(
                          Icons.spa_outlined,
                          size: 15,
                          color: VitalityColors.textTertiary,
                        )
                      else
                        Container(
                          width: 7,
                          height: 7,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: isSelected
                                ? VitalityColors.textPrimary
                                : VitalityColors.primary,
                          ),
                        ),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
        const SizedBox(height: 14),
        // Calm, decluttered Selected Day Card
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: VitalityCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            selectedDay.dayName,
                            style: const TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w700,
                              color: VitalityColors.primaryDark,
                              letterSpacing: 0.9,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            selectedDay.title,
                            style: Theme.of(context).textTheme.titleLarge,
                          ),
                        ],
                      ),
                    ),
                    VitalityBadge(
                      label: '${selectedDay.plannedMinutes} min',
                      backgroundColor: VitalityColors.secondary,
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                Text(
                  '${selectedDay.exercises.length} exercises · ${selectedDay.mainObjectives.join(' · ')}',
                  style: Theme.of(context).textTheme.bodyMedium,
                ),
                if (selectedDay.dayIndex != todayWeekday) ...[
                  const SizedBox(height: 14),
                  SizedBox(
                    width: double.infinity,
                    child: AppleMusicActionButton(
                      label: '${strings.tr('start_workout')} · ${selectedDay.dayName}',
                      icon: Icons.play_arrow_rounded,
                      onPressed: () => _launchWorkout(context, selectedDay),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
        SectionHeading(title: strings.tr('exercise_sequence')),
        Padding(
          padding: const EdgeInsets.fromLTRB(22, 0, 22, 8),
          child: Text(
            strings.tr('tap_to_preview'),
            style: Theme.of(context).textTheme.bodyMedium,
          ),
        ),
        // Clean Exercise List (NO `i` button — tap anywhere on row to enlarge animation & guide)
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: VitalityCard(
            padding: const EdgeInsets.symmetric(vertical: 4),
            child: Column(
              children: List.generate(selectedDay.exercises.length, (i) {
                final item = selectedDay.exercises[i];
                final ex = item.exercise;
                final loc = ex.localized(lang.code);
                final exName = loc.name;
                final subtitle = ex.isTimeBased
                    ? '${item.sets} × ${item.durationSeconds >= 60 ? '${(item.durationSeconds / 60).round()} min' : '${item.durationSeconds}s'}'
                    : '${item.sets} × ${item.repetitions ?? 10} reps';
                return Column(
                  children: [
                    ListTile(
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 6,
                      ),
                      leading: ExerciseIllustration(
                        assetPath: ex.illustrationAsset,
                        size: 52,
                        borderRadius: 14,
                      ),
                      title: Text(
                        exName,
                        style: const TextStyle(
                          fontWeight: FontWeight.w600,
                          fontSize: 15,
                        ),
                      ),
                      subtitle: Text(
                        subtitle,
                        style: const TextStyle(
                          color: VitalityColors.primaryDark,
                          fontWeight: FontWeight.w600,
                          fontSize: 12.5,
                        ),
                      ),
                      trailing: const Icon(
                        Icons.open_in_full_rounded,
                        size: 18,
                        color: VitalityColors.textTertiary,
                      ),
                      onTap: () => showExerciseDetailSheet(
                        context,
                        exercise: ex,
                        planned: item,
                        language: lang,
                        onStartSingle: () => _launchWorkout(
                          context,
                          selectedDay,
                          initialIndex: i,
                        ),
                      ),
                    ),
                    if (i < selectedDay.exercises.length - 1)
                      const Divider(indent: 78, endIndent: 14),
                  ],
                );
              }),
            ),
          ),
        ),
      ],
    );
  }

  void _launchWorkout(
    BuildContext context,
    WorkoutDay day, {
    int initialIndex = 0,
  }) {
    if (day.exercises.isEmpty) return;
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => WorkoutPlayerScreen(
          workoutDay: day,
          initialExerciseIndex: initialIndex,
        ),
      ),
    );
  }

  void _openExerciseLibrary(
    BuildContext context,
    List<Exercise> all,
    AppLanguage lang,
  ) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => _ExerciseLibraryScreen(exercises: all, language: lang),
      ),
    );
  }

  Set<String> _currentWeekDateIsos() {
    final now = DateTime.now();
    final monday = now.subtract(Duration(days: now.weekday - 1));
    return List.generate(
      7,
      (i) => DateFormat('yyyy-MM-dd').format(monday.add(Duration(days: i))),
    ).toSet();
  }
}

class _CompactLangPill extends StatelessWidget {
  const _CompactLangPill({required this.current, required this.onChanged});

  final AppLanguage current;
  final ValueChanged<AppLanguage> onChanged;

  @override
  Widget build(BuildContext context) {
    return PopupMenuButton<AppLanguage>(
      initialValue: current,
      onSelected: onChanged,
      itemBuilder: (_) => AppLanguage.values
          .map(
            (l) => PopupMenuItem(
              value: l,
              child: Text('${l.nativeName} (${l.shortLabel})'),
            ),
          )
          .toList(),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 7),
        decoration: BoxDecoration(
          color: VitalityColors.surface,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: VitalityColors.border),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(
              Icons.translate_rounded,
              size: 15,
              color: VitalityColors.primaryDark,
            ),
            const SizedBox(width: 5),
            Text(
              current.shortLabel,
              style: const TextStyle(
                fontSize: 12.5,
                fontWeight: FontWeight.w700,
                color: VitalityColors.textPrimary,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _GentleTodayCard extends StatelessWidget {
  const _GentleTodayCard({
    required this.day,
    required this.completionPct,
    required this.weeklyDoneCount,
    required this.weeklyPlannedCount,
    required this.strings,
    required this.onStartWorkout,
    required this.onViewTracker,
  });

  final WorkoutDay day;
  final double completionPct;
  final int weeklyDoneCount;
  final int weeklyPlannedCount;
  final AppStrings strings;
  final VoidCallback onStartWorkout;
  final VoidCallback onViewTracker;

  @override
  Widget build(BuildContext context) {
    return VitalityCard(
      color: VitalityColors.surface,
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    VitalityBadge(
                      label: strings.tr('todays_workout'),
                      backgroundColor: VitalityColors.secondary,
                    ),
                    const SizedBox(height: 10),
                    Text(
                      day.title,
                      style: Theme.of(context).textTheme.headlineMedium,
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '${day.plannedMinutes} min · ${day.exercises.length} moves',
                      style: Theme.of(context).textTheme.bodyMedium,
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 14),
              GentleProgressRing(
                progress: completionPct / 100.0,
                centerText: '${completionPct.round()}%',
                size: 72,
              ),
            ],
          ),
          const SizedBox(height: 18),
          Row(
            children: [
              Expanded(
                flex: 3,
                child: AppleMusicActionButton(
                  label: completionPct >= 100
                      ? strings.tr('train_again')
                      : strings.tr('start_workout'),
                  icon: Icons.play_arrow_rounded,
                  onPressed: onStartWorkout,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                flex: 2,
                child: OutlinedButton(
                  onPressed: onViewTracker,
                  child: Text('$weeklyDoneCount/$weeklyPlannedCount wk'),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _ExerciseLibraryScreen extends StatefulWidget {
  const _ExerciseLibraryScreen({
    required this.exercises,
    required this.language,
  });

  final List<Exercise> exercises;
  final AppLanguage language;

  @override
  State<_ExerciseLibraryScreen> createState() => _ExerciseLibraryScreenState();
}

class _ExerciseLibraryScreenState extends State<_ExerciseLibraryScreen> {
  String _selectedCategory = 'All';
  String _query = '';

  @override
  Widget build(BuildContext context) {
    final strings = AppStrings(widget.language);
    final categories = [
      'All',
      ...{for (final e in widget.exercises) e.category},
    ];
    final filtered = widget.exercises.where((e) {
      final catOk =
          _selectedCategory == 'All' || e.category == _selectedCategory;
      final qOk = _query.trim().isEmpty ||
          e.name.toLowerCase().contains(_query.toLowerCase()) ||
          strings
              .exerciseName(e.id, e.name)
              .toLowerCase()
              .contains(_query.toLowerCase()) ||
          e.primaryMuscles.any(
            (m) => m.toLowerCase().contains(_query.toLowerCase()),
          );
      return catOk && qOk;
    }).toList();

    return Scaffold(
      backgroundColor: VitalityColors.background,
      appBar: AppBar(
        title: Text('${strings.tr('library')} (${widget.exercises.length})'),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
            child: TextField(
              onChanged: (v) => setState(() => _query = v),
              decoration: const InputDecoration(
                prefixIcon: Icon(Icons.search_rounded),
                hintText: 'Search exercise or muscle...',
              ),
            ),
          ),
          SizedBox(
            height: 44,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16),
              itemCount: categories.length,
              separatorBuilder: (_, _) => const SizedBox(width: 8),
              itemBuilder: (_, i) {
                final c = categories[i];
                final label = c == 'All' ? 'All' : strings.categoryName(c);
                return ChoiceChip(
                  label: Text(label),
                  selected: c == _selectedCategory,
                  onSelected: (_) => setState(() => _selectedCategory = c),
                );
              },
            ),
          ),
          const SizedBox(height: 8),
          Expanded(
            child: ListView.separated(
              padding: const EdgeInsets.all(16),
              itemCount: filtered.length,
              separatorBuilder: (_, _) => const SizedBox(height: 10),
              itemBuilder: (ctx, idx) {
                final ex = filtered[idx];
                return VitalityCard(
                  padding: const EdgeInsets.all(12),
                  onTap: () => showExerciseDetailSheet(
                    ctx,
                    exercise: ex,
                    language: widget.language,
                  ),
                  child: Row(
                    children: [
                      ExerciseIllustration(
                        assetPath: ex.illustrationAsset,
                        size: 56,
                        borderRadius: 14,
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              strings.exerciseName(ex.id, ex.name),
                              style: const TextStyle(
                                fontWeight: FontWeight.w600,
                                fontSize: 15,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              strings.categoryName(ex.category),
                              style: const TextStyle(
                                fontSize: 12,
                                color: VitalityColors.primaryDark,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const Icon(
                        Icons.open_in_full_rounded,
                        size: 18,
                        color: VitalityColors.textTertiary,
                      ),
                    ],
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
