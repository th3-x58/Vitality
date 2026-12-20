import 'package:fl_chart/fl_chart.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import '../../core/theme/vitality_theme.dart';
import '../../core/widgets/anatomical_body_map.dart';
import '../../core/widgets/apple_music_components.dart';
import '../../core/widgets/exercise_illustration.dart';
import '../../models/user_profile.dart';
import '../../models/workout_log.dart';
import '../../models/workout_plan.dart';
import '../../state/vitality_providers.dart';

class TrackerTab extends ConsumerStatefulWidget {
  const TrackerTab({super.key});

  @override
  ConsumerState<TrackerTab> createState() => _TrackerTabState();
}

class _TrackerTabState extends ConsumerState<TrackerTab> {
  int _modeIndex = 0; // 0 = DAILY, 1 = WEEKLY
  DateTime _selectedDate = DateTime.now();

  String get _selectedDateIso => DateFormat('yyyy-MM-dd').format(_selectedDate);

  @override
  Widget build(BuildContext context) {
    final appState = ref.watch(vitalityAppProvider);
    final strings = ref.watch(appStringsProvider);

    if (appState.isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    return ListView(
      padding: const EdgeInsets.only(bottom: 120),
      children: [
        EditorialHeader(
          eyebrow: 'Progress & Insights',
          title: strings.tr('tab_tracker'),
          subtitle: _modeIndex == 0
              ? DateFormat('EEEE, MMM d, yyyy').format(_selectedDate)
              : strings.tr('gentle_motto'),
          trailing: IconButton(
            tooltip: 'Pick a previous date',
            icon: const Icon(
              Icons.calendar_month_outlined,
              color: VitalityColors.primaryDark,
            ),
            onPressed: () => _pickDate(context),
          ),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: AppleSegmentedPill(
            options: [strings.tr('daily'), strings.tr('weekly')],
            selectedIndex: _modeIndex,
            onChanged: (idx) => setState(() => _modeIndex = idx),
          ),
        ),
        const SizedBox(height: 14),
        if (_modeIndex == 0)
          _DailyTrackerView(
            selectedDate: _selectedDate,
            selectedDateIso: _selectedDateIso,
            sessions: appState.sessions,
            logs: appState.exerciseLogs,
            plan: appState.weeklyPlan,
            onSelectDate: (d) => setState(() => _selectedDate = d),
            onDeleteLog: (id) =>
                ref.read(vitalityAppProvider.notifier).deleteExerciseLog(id),
          )
        else
          _WeeklyTrackerView(
            sessions: appState.sessions,
            logs: appState.exerciseLogs,
            plan: appState.weeklyPlan,
            weightHistory: appState.weightHistory,
            onSelectDate: (d) => setState(() {
              _selectedDate = d;
              _modeIndex = 0;
            }),
          ),
      ],
    );
  }

  Future<void> _pickDate(BuildContext context) async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime(2024),
      lastDate: DateTime.now().add(const Duration(days: 1)),
    );
    if (picked != null) {
      setState(() {
        _selectedDate = picked;
        _modeIndex = 0;
      });
    }
  }
}

class _DailyTrackerView extends StatelessWidget {
  const _DailyTrackerView({
    required this.selectedDate,
    required this.selectedDateIso,
    required this.sessions,
    required this.logs,
    required this.plan,
    required this.onSelectDate,
    required this.onDeleteLog,
  });

  final DateTime selectedDate;
  final String selectedDateIso;
  final List<WorkoutSessionLog> sessions;
  final List<ExerciseLogEntry> logs;
  final WeeklyPlan? plan;
  final ValueChanged<DateTime> onSelectDate;
  final Future<void> Function(int id) onDeleteLog;

  @override
  Widget build(BuildContext context) {
    final dayLogs = logs.where((l) => l.dateIso == selectedDateIso).toList()
      ..sort((a, b) => a.startedAtEpochMs.compareTo(b.startedAtEpochMs));
    final daySessions =
        sessions.where((s) => s.dateIso == selectedDateIso).toList();

    final completed = dayLogs.where((l) => l.isCompleted).toList();
    final skipped = dayLogs.where((l) => !l.isCompleted).toList();

    final totalSeconds =
        completed.fold<int>(0, (sum, e) => sum + e.durationSeconds);
    final walkingSeconds = completed
        .where(
          (e) =>
              e.exerciseId.contains('walk') ||
              e.category == 'Cardiovascular exercises',
        )
        .fold<int>(0, (sum, e) => sum + e.durationSeconds);
    final strengthSeconds = completed
        .where(
          (e) =>
              e.category.contains('strength') ||
              e.category == 'Core stability' ||
              e.category == 'Functional movements',
        )
        .fold<int>(0, (sum, e) => sum + e.durationSeconds);
    final mobilitySeconds = completed
        .where(
          (e) =>
              e.category == 'Joint mobility' ||
              e.category.contains('stretching') ||
              e.category == 'Warm-up exercises' ||
              e.category == 'Cool-down and recovery' ||
              e.category == 'Balance and coordination',
        )
        .fold<int>(0, (sum, e) => sum + e.durationSeconds);

    final totalSets =
        completed.fold<int>(0, (sum, e) => sum + e.setsCompleted);
    final totalReps =
        completed.fold<int>(0, (sum, e) => sum + e.repsCompleted);
    final estCalories =
        completed.fold<double>(0, (sum, e) => sum + e.estimatedCalories);

    final plannedForWeekday = plan?.dayForWeekday(selectedDate.weekday);
    final plannedCount = daySessions.isNotEmpty
        ? daySessions.first.plannedExerciseCount
        : (plannedForWeekday?.exercises.length ?? 0);
    final completionPct = plannedCount == 0
        ? (completed.isEmpty ? 0.0 : 100.0)
        : ((completed.length / plannedCount) * 100.0).clamp(0.0, 100.0);

    final primaryZones = <String>{};
    final secondaryZones = <String>{};
    final benefits = <String>{};
    for (final e in completed) {
      primaryZones.addAll(e.anatomyPrimary);
      secondaryZones.addAll(e.anatomySecondary);
      if (e.benefits.isNotEmpty) benefits.add(e.benefits.first);
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Quick 7-day selector strip
        SizedBox(
          height: 64,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 20),
            itemCount: 7,
            separatorBuilder: (_, _) => const SizedBox(width: 8),
            itemBuilder: (_, idx) {
              final d = DateTime.now().subtract(Duration(days: 6 - idx));
              final iso = DateFormat('yyyy-MM-dd').format(d);
              final isSelected = iso == selectedDateIso;
              final hasActivity = logs.any((l) => l.dateIso == iso && l.isCompleted);
              return GestureDetector(
                onTap: () => onSelectDate(d),
                child: Container(
                  width: 50,
                  decoration: BoxDecoration(
                    color: isSelected
                        ? VitalityColors.primary
                        : VitalityColors.surface,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(
                      color: isSelected
                          ? VitalityColors.primary
                          : VitalityColors.border,
                    ),
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        DateFormat('E').format(d).substring(0, 2),
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                          color: isSelected
                              ? VitalityColors.secondary
                              : VitalityColors.textSecondary,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        '${d.day}',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w800,
                          color: isSelected
                              ? Colors.white
                              : VitalityColors.textPrimary,
                        ),
                      ),
                      Container(
                        width: 6,
                        height: 6,
                        margin: const EdgeInsets.only(top: 2),
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: hasActivity
                              ? (isSelected
                                  ? VitalityColors.secondary
                                  : VitalityColors.success)
                              : Colors.transparent,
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
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: VitalityCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      DateFormat('MMM d, yyyy').format(selectedDate),
                      style: Theme.of(context).textTheme.titleLarge,
                    ),
                    VitalityBadge(
                      label: '${completionPct.round()}% complete',
                      backgroundColor: completionPct > 0
                          ? VitalityColors.successSoft
                          : VitalityColors.surfaceElevated,
                      textColor: completionPct > 0
                          ? VitalityColors.success
                          : VitalityColors.textSecondary,
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                Wrap(
                  spacing: 14,
                  runSpacing: 12,
                  children: [
                    _KpiTile(
                      label: 'Total Exercise',
                      value: '${(totalSeconds / 60).round()} min',
                    ),
                    _KpiTile(
                      label: 'Walking / Cardio',
                      value: '${(walkingSeconds / 60).round()} min',
                    ),
                    _KpiTile(
                      label: 'Strength',
                      value: '${(strengthSeconds / 60).round()} min',
                    ),
                    _KpiTile(
                      label: 'Mobility & Recovery',
                      value: '${(mobilitySeconds / 60).round()} min',
                    ),
                    _KpiTile(
                      label: 'Completed / Skipped',
                      value: '${completed.length} / ${skipped.length}',
                    ),
                    _KpiTile(
                      label: 'Sets · Reps',
                      value: '$totalSets · $totalReps',
                    ),
                    if (estCalories > 0)
                      _KpiTile(
                        label: 'Energy (Estimate)',
                        value: '~${estCalories.round()} kcal',
                      ),
                  ],
                ),
              ],
            ),
          ),
        ),
        const SectionHeading(title: 'Regions Trained & Benefits'),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: VitalityCard(
            child: completed.isEmpty
                ? const Text(
                    'No completed exercises recorded for this date yet. Start a workout from Action Plan to populate your anatomical activity map.',
                  )
                : Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      AnatomicalBodyMap(
                        primaryZones: primaryZones,
                        secondaryZones: secondaryZones,
                        height: 215,
                      ),
                      const SizedBox(height: 12),
                      const Text(
                        'Recorded session benefits:',
                        style: TextStyle(
                          fontWeight: FontWeight.w700,
                          color: VitalityColors.primary,
                        ),
                      ),
                      const SizedBox(height: 4),
                      for (final b in benefits.take(5))
                        Padding(
                          padding: const EdgeInsets.only(bottom: 3),
                          child: Text('• $b'),
                        ),
                    ],
                  ),
          ),
        ),
        const SectionHeading(title: 'Daily Activity Timeline'),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: dayLogs.isEmpty
              ? const VitalityCard(
                  child: Text('No recorded activity timeline for this date.'),
                )
              : VitalityCard(
                  child: Column(
                    children: List.generate(dayLogs.length, (i) {
                      final entry = dayLogs[i];
                      final timeStr = DateFormat('HH:mm').format(
                        DateTime.fromMillisecondsSinceEpoch(
                          entry.startedAtEpochMs,
                        ),
                      );
                      final detail = entry.isCompleted
                          ? (entry.repsCompleted > 0
                              ? '${entry.setsCompleted} sets (${entry.repsCompleted} reps)'
                              : '${(entry.durationSeconds / 60).ceil()} min')
                          : 'Skipped';
                      return Padding(
                        padding: EdgeInsets.only(
                          bottom: i == dayLogs.length - 1 ? 0 : 10,
                        ),
                        child: Row(
                          children: [
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 9,
                                vertical: 4,
                              ),
                              decoration: BoxDecoration(
                                color: VitalityColors.primaryTint,
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: Text(
                                timeStr,
                                style: const TextStyle(
                                  fontWeight: FontWeight.w700,
                                  fontSize: 12,
                                  color: VitalityColors.primary,
                                ),
                              ),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Text(
                                '${entry.exerciseName} — $detail',
                                style: TextStyle(
                                  fontWeight: FontWeight.w600,
                                  color: entry.isCompleted
                                      ? VitalityColors.textPrimary
                                      : VitalityColors.textSecondary,
                                ),
                              ),
                            ),
                          ],
                        ),
                      );
                    }),
                  ),
                ),
        ),
        if (completed.isNotEmpty) ...[
          const SectionHeading(title: 'Completed Exercises'),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Column(
              children: completed.map((entry) {
                return Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: VitalityCard(
                    padding: const EdgeInsets.all(12),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        ExerciseIllustration(
                          assetPath: entry.illustrationAsset,
                          size: 62,
                          borderRadius: 12,
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                entry.exerciseName,
                                style: const TextStyle(
                                  fontWeight: FontWeight.w700,
                                  fontSize: 15,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                '${(entry.durationSeconds / 60).ceil()} min · ${entry.setsCompleted} sets'
                                '${entry.repsCompleted > 0 ? ' · ${entry.repsCompleted} reps' : ''}',
                                style: const TextStyle(
                                  fontSize: 12.5,
                                  fontWeight: FontWeight.w600,
                                  color: VitalityColors.primary,
                                ),
                              ),
                              Text(
                                'Regions: ${entry.bodyRegions.join(', ')}',
                                style: Theme.of(context).textTheme.bodyMedium,
                              ),
                              if (entry.benefits.isNotEmpty)
                                Text(
                                  entry.benefits.first,
                                  style: const TextStyle(
                                    fontSize: 12,
                                    color: VitalityColors.textSecondary,
                                  ),
                                ),
                            ],
                          ),
                        ),
                        if (entry.id != null)
                          IconButton(
                            tooltip: 'Delete record',
                            icon: const Icon(
                              Icons.delete_outline_rounded,
                              size: 20,
                              color: VitalityColors.textSecondary,
                            ),
                            onPressed: () => onDeleteLog(entry.id!),
                          ),
                      ],
                    ),
                  ),
                );
              }).toList(),
            ),
          ),
        ],
      ],
    );
  }
}

class _WeeklyTrackerView extends StatelessWidget {
  const _WeeklyTrackerView({
    required this.sessions,
    required this.logs,
    required this.plan,
    required this.weightHistory,
    required this.onSelectDate,
  });

  final List<WorkoutSessionLog> sessions;
  final List<ExerciseLogEntry> logs;
  final WeeklyPlan? plan;
  final List<WeightLogEntry> weightHistory;
  final ValueChanged<DateTime> onSelectDate;

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    final monday = DateTime(now.year, now.month, now.day)
        .subtract(Duration(days: now.weekday - 1));
    final weekDays = List.generate(7, (i) => monday.add(Duration(days: i)));
    final weekIsos = weekDays
        .map((d) => DateFormat('yyyy-MM-dd').format(d))
        .toList();
    final weekSet = weekIsos.toSet();

    final weekLogs =
        logs.where((l) => weekSet.contains(l.dateIso) && l.isCompleted).toList();
    final weekSessions =
        sessions.where((s) => weekSet.contains(s.dateIso)).toList();

    final totalMinutes = (weekLogs.fold<int>(
              0,
              (s, e) => s + e.durationSeconds,
            ) /
            60)
        .round();
    final walkingMinutes = (weekLogs
                .where(
                  (e) =>
                      e.exerciseId.contains('walk') ||
                      e.category == 'Cardiovascular exercises',
                )
                .fold<int>(0, (s, e) => s + e.durationSeconds) /
            60)
        .round();

    final activeDateSet = weekLogs.map((e) => e.dateIso).toSet();
    final strengthDays = weekLogs
        .where((e) => e.category.contains('strength'))
        .map((e) => e.dateIso)
        .toSet()
        .length;
    final mobilityDays = weekLogs
        .where((e) => e.category == 'Joint mobility')
        .map((e) => e.dateIso)
        .toSet()
        .length;
    final flexibilityDays = weekLogs
        .where((e) => e.category.contains('stretching'))
        .map((e) => e.dateIso)
        .toSet()
        .length;
    final coreDays = weekLogs
        .where((e) => e.category == 'Core stability')
        .map((e) => e.dateIso)
        .toSet()
        .length;

    final plannedDaysCount = plan?.activeDaysCount ?? 5;
    final consistencyPct = plannedDaysCount == 0
        ? 0
        : ((activeDateSet.length / plannedDaysCount) * 100)
            .clamp(0, 100)
            .round();

    final minutesByDay = List.generate(7, (i) {
      final iso = weekIsos[i];
      final secs = weekLogs
          .where((l) => l.dateIso == iso)
          .fold<int>(0, (s, e) => s + e.durationSeconds);
      return secs / 60.0;
    });

    final completionByDay = List.generate(7, (i) {
      final iso = weekIsos[i];
      final daySess = weekSessions.where((s) => s.dateIso == iso).toList();
      if (daySess.isNotEmpty) return daySess.first.completionPercentage;
      final completedCount = weekLogs.where((l) => l.dateIso == iso).length;
      final planned = plan?.dayForWeekday(i + 1).exercises.length ?? 0;
      if (planned == 0 || completedCount == 0) return 0.0;
      return ((completedCount / planned) * 100.0).clamp(0.0, 100.0);
    });

    final categoryCounts = <String, int>{};
    final regionCounts = <String, int>{};
    final primaryZones = <String>{};
    final secondaryZones = <String>{};
    final benefits = <String>{};

    for (final e in weekLogs) {
      categoryCounts[e.category] = (categoryCounts[e.category] ?? 0) + 1;
      for (final r in e.bodyRegions) {
        regionCounts[r] = (regionCounts[r] ?? 0) + 1;
      }
      primaryZones.addAll(e.anatomyPrimary);
      secondaryZones.addAll(e.anatomySecondary);
      if (e.benefits.isNotEmpty) benefits.add(e.benefits.first);
    }

    // Personal records from real history
    final bestRepsByExercise = <String, int>{};
    for (final e in logs.where((l) => l.isCompleted && l.repsCompleted > 0)) {
      final prev = bestRepsByExercise[e.exerciseName] ?? 0;
      if (e.repsCompleted > prev) bestRepsByExercise[e.exerciseName] = e.repsCompleted;
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Calm Weekly Summary Card (Gentle Progress palette)
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: VitalityCard(
            color: VitalityColors.secondary,
            borderColor: VitalityColors.primary,
            padding: const EdgeInsets.all(18),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const VitalityBadge(
                  label: 'WEEKLY SUMMARY',
                  backgroundColor: VitalityColors.surface,
                ),
                const SizedBox(height: 12),
                Text(
                  'You completed ${activeDateSet.length} out of $plannedDaysCount planned workout days.',
                  style: const TextStyle(
                    color: VitalityColors.textPrimary,
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'You accumulated $totalMinutes minutes of mindful movement.',
                  style: const TextStyle(
                    color: VitalityColors.textSecondary,
                    fontSize: 14,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'You trained core stability on $coreDays day${coreDays == 1 ? '' : 's'}.',
                  style: const TextStyle(
                    color: VitalityColors.textSecondary,
                    fontSize: 14,
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 14),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: VitalityCard(
            child: Wrap(
              spacing: 14,
              runSpacing: 12,
              children: [
                _KpiTile(label: 'Active Minutes', value: '$totalMinutes min'),
                _KpiTile(label: 'Walking', value: '$walkingMinutes min'),
                _KpiTile(label: 'Workout Days', value: '${activeDateSet.length}'),
                _KpiTile(label: 'Consistency', value: '$consistencyPct%'),
                _KpiTile(label: 'Strength Sessions', value: '$strengthDays'),
                _KpiTile(label: 'Mobility Sessions', value: '$mobilityDays'),
                _KpiTile(label: 'Flexibility', value: '$flexibilityDays'),
              ],
            ),
          ),
        ),
        const SectionHeading(title: '1. Daily Exercise Duration (min)'),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: VitalityCard(
            child: SizedBox(
              height: 180,
              child: BarChart(
                BarChartData(
                  gridData: const FlGridData(show: false),
                  borderData: FlBorderData(show: false),
                  titlesData: FlTitlesData(
                    topTitles: const AxisTitles(
                      sideTitles: SideTitles(showTitles: false),
                    ),
                    rightTitles: const AxisTitles(
                      sideTitles: SideTitles(showTitles: false),
                    ),
                    leftTitles: AxisTitles(
                      sideTitles: SideTitles(
                        showTitles: true,
                        reservedSize: 30,
                        getTitlesWidget: (v, _) => Text(
                          '${v.toInt()}',
                          style: const TextStyle(fontSize: 10),
                        ),
                      ),
                    ),
                    bottomTitles: AxisTitles(
                      sideTitles: SideTitles(
                        showTitles: true,
                        getTitlesWidget: (v, _) {
                          const labels = ['M', 'T', 'W', 'T', 'F', 'S', 'S'];
                          final idx = v.toInt();
                          if (idx < 0 || idx >= 7) return const SizedBox();
                          return Text(
                            labels[idx],
                            style: const TextStyle(
                              fontWeight: FontWeight.w700,
                              fontSize: 11,
                            ),
                          );
                        },
                      ),
                    ),
                  ),
                  barGroups: List.generate(7, (i) {
                    return BarChartGroupData(
                      x: i,
                      barRods: [
                        BarChartRodData(
                          toY: minutesByDay[i],
                          width: 18,
                          borderRadius: BorderRadius.circular(6),
                          color: minutesByDay[i] > 0
                              ? VitalityColors.primary
                              : VitalityColors.border,
                        ),
                      ],
                    );
                  }),
                ),
              ),
            ),
          ),
        ),
        const SectionHeading(title: '2. Weekly Workout Completion (%)'),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: VitalityCard(
            child: SizedBox(
              height: 170,
              child: BarChart(
                BarChartData(
                  maxY: 100,
                  gridData: const FlGridData(show: false),
                  borderData: FlBorderData(show: false),
                  titlesData: FlTitlesData(
                    topTitles: const AxisTitles(
                      sideTitles: SideTitles(showTitles: false),
                    ),
                    rightTitles: const AxisTitles(
                      sideTitles: SideTitles(showTitles: false),
                    ),
                    leftTitles: AxisTitles(
                      sideTitles: SideTitles(
                        showTitles: true,
                        reservedSize: 34,
                        getTitlesWidget: (v, _) => Text(
                          '${v.toInt()}%',
                          style: const TextStyle(fontSize: 10),
                        ),
                      ),
                    ),
                    bottomTitles: AxisTitles(
                      sideTitles: SideTitles(
                        showTitles: true,
                        getTitlesWidget: (v, _) {
                          const labels = ['M', 'T', 'W', 'T', 'F', 'S', 'S'];
                          final idx = v.toInt();
                          if (idx < 0 || idx >= 7) return const SizedBox();
                          return Text(
                            labels[idx],
                            style: const TextStyle(
                              fontWeight: FontWeight.w700,
                              fontSize: 11,
                            ),
                          );
                        },
                      ),
                    ),
                  ),
                  barGroups: List.generate(7, (i) {
                    return BarChartGroupData(
                      x: i,
                      barRods: [
                        BarChartRodData(
                          toY: completionByDay[i],
                          width: 18,
                          borderRadius: BorderRadius.circular(6),
                          color: completionByDay[i] > 0
                              ? VitalityColors.accent
                              : VitalityColors.border,
                        ),
                      ],
                    );
                  }),
                ),
              ),
            ),
          ),
        ),
        const SectionHeading(title: '3. Exercise Category Distribution'),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: VitalityCard(
            child: categoryCounts.isEmpty
                ? const Text(
                    'Complete exercises this week to see category distribution.',
                  )
                : Column(
                    children: categoryCounts.entries.map((entry) {
                      final total = weekLogs.length;
                      final ratio = total == 0 ? 0.0 : entry.value / total;
                      return Padding(
                        padding: const EdgeInsets.only(bottom: 10),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text(
                                  entry.key,
                                  style: const TextStyle(
                                    fontWeight: FontWeight.w600,
                                    fontSize: 13,
                                  ),
                                ),
                                Text(
                                  '${entry.value} (${(ratio * 100).round()}%)',
                                  style: const TextStyle(
                                    fontWeight: FontWeight.w700,
                                    fontSize: 12.5,
                                    color: VitalityColors.primary,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 4),
                            ClipRRect(
                              borderRadius: BorderRadius.circular(6),
                              child: LinearProgressIndicator(
                                value: ratio,
                                minHeight: 8,
                                backgroundColor: VitalityColors.surfaceElevated,
                                color: VitalityColors.primary,
                              ),
                            ),
                          ],
                        ),
                      );
                    }).toList(),
                  ),
          ),
        ),
        const SectionHeading(title: '4. Weekly Activity Consistency & Calendar'),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: VitalityCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: List.generate(7, (i) {
                    final d = weekDays[i];
                    final iso = weekIsos[i];
                    final active = activeDateSet.contains(iso);
                    final isFuture = d.isAfter(now);
                    final isRest = plan?.dayForWeekday(i + 1).isRestDay ?? false;

                    Color bg;
                    Color fg;
                    if (active) {
                      bg = VitalityColors.success;
                      fg = Colors.white;
                    } else if (isFuture || isRest) {
                      bg = VitalityColors.surfaceElevated;
                      fg = VitalityColors.textSecondary;
                    } else {
                      bg = VitalityColors.warningSoft;
                      fg = VitalityColors.warning;
                    }
                    return GestureDetector(
                      onTap: () => onSelectDate(d),
                      child: Column(
                        children: [
                          Text(
                            DateFormat('E').format(d).substring(0, 2),
                            style: const TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          const SizedBox(height: 6),
                          CircleAvatar(
                            radius: 18,
                            backgroundColor: bg,
                            child: Text(
                              '${d.day}',
                              style: TextStyle(
                                fontWeight: FontWeight.w800,
                                fontSize: 13,
                                color: fg,
                              ),
                            ),
                          ),
                        ],
                      ),
                    );
                  }),
                ),
                const SizedBox(height: 12),
                const Text(
                  'Tap any day above to inspect exercises completed or missed on that date. Green = completed, amber = missed planned day.',
                  style: TextStyle(
                    fontSize: 12,
                    color: VitalityColors.textSecondary,
                  ),
                ),
              ],
            ),
          ),
        ),
        const SectionHeading(title: 'Body Regions Trained This Week'),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: VitalityCard(
            child: weekLogs.isEmpty
                ? const Text(
                    'Weekly anatomical highlights appear here once exercises are logged.',
                  )
                : Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      AnatomicalBodyMap(
                        primaryZones: primaryZones,
                        secondaryZones: secondaryZones,
                        height: 220,
                      ),
                      const SizedBox(height: 10),
                      Wrap(
                        spacing: 8,
                        runSpacing: 6,
                        children: regionCounts.entries
                            .map(
                              (e) => VitalityBadge(
                                label: '${e.key} (${e.value})',
                                backgroundColor: VitalityColors.primaryTint,
                                textColor: VitalityColors.primary,
                              ),
                            )
                            .toList(),
                      ),
                      if (benefits.isNotEmpty) ...[
                        const SizedBox(height: 12),
                        for (final b in benefits.take(5))
                          Padding(
                            padding: const EdgeInsets.only(bottom: 3),
                            child: Text('• $b'),
                          ),
                      ],
                    ],
                  ),
          ),
        ),
        if (bestRepsByExercise.isNotEmpty || weightHistory.isNotEmpty) ...[
          const SectionHeading(title: 'Progress History & Personal Records'),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: VitalityCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (bestRepsByExercise.isNotEmpty) ...[
                    const Text(
                      'Personal Volume Records',
                      style: TextStyle(
                        fontWeight: FontWeight.w700,
                        color: VitalityColors.primary,
                      ),
                    ),
                    const SizedBox(height: 6),
                    for (final entry in bestRepsByExercise.entries.take(5))
                      Padding(
                        padding: const EdgeInsets.only(bottom: 4),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Expanded(child: Text(entry.key)),
                            Text(
                              '${entry.value} reps',
                              style: const TextStyle(
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ],
                        ),
                      ),
                  ],
                  if (weightHistory.isNotEmpty) ...[
                    if (bestRepsByExercise.isNotEmpty) const Divider(),
                    const SizedBox(height: 6),
                    const Text(
                      'Body Weight History',
                      style: TextStyle(
                        fontWeight: FontWeight.w700,
                        color: VitalityColors.primary,
                      ),
                    ),
                    const SizedBox(height: 8),
                    for (final w in weightHistory.reversed.take(5))
                      Padding(
                        padding: const EdgeInsets.only(bottom: 4),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(w.dateIso),
                            Text(
                              '${w.weightKg.toStringAsFixed(1)} kg',
                              style: const TextStyle(
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ],
                        ),
                      ),
                  ],
                ],
              ),
            ),
          ),
        ],
      ],
    );
  }
}

class _KpiTile extends StatelessWidget {
  const _KpiTile({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 138,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label.toUpperCase(),
            style: const TextStyle(
              fontSize: 10.5,
              fontWeight: FontWeight.w700,
              letterSpacing: 0.6,
              color: VitalityColors.textSecondary,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            value,
            style: const TextStyle(
              fontSize: 17,
              fontWeight: FontWeight.w800,
              color: VitalityColors.textPrimary,
            ),
          ),
        ],
      ),
    );
  }
}
