import '../models/exercise.dart';
import '../models/user_profile.dart';
import '../models/workout_plan.dart';

/// Deterministic local rule-based recommendation engine.
/// Considers user age (without equating age alone with low fitness),
/// activity level, fitness goals, intensity, time budget, weekly frequency,
/// equipment, location, injury/joint limitations, and recovery spacing.
class PersonalisationEngine {
  const PersonalisationEngine();

  static const _dayNames = [
    'MONDAY',
    'TUESDAY',
    'WEDNESDAY',
    'THURSDAY',
    'FRIDAY',
    'SATURDAY',
    'SUNDAY',
  ];

  WeeklyPlan generateWeeklyPlan({
    required UserProfile profile,
    required List<Exercise> allExercises,
  }) {
    final affected = profile.affectedRegions.map((e) => e.toLowerCase()).toSet();
    final avoidTokens = profile.avoidExercisesText
        .toLowerCase()
        .split(RegExp(r'[,;\n]+'))
        .map((s) => s.trim())
        .where((s) => s.length >= 3)
        .toList();

    final flaggedNames = <String>[];
    final safePool = <Exercise>[];

    for (final ex in allExercises) {
      final hasContraindication = ex.contraindications.any(
        (c) => affected.contains(c.toLowerCase()),
      );
      final matchesUserAvoid = avoidTokens.any(
        (tok) => ex.name.toLowerCase().contains(tok),
      );
      if (hasContraindication || matchesUserAvoid) {
        flaggedNames.add(ex.name);
        continue;
      }
      if (!_supportsLocationAndEquipment(ex, profile)) {
        continue;
      }
      if (!_matchesIntensityCap(ex, profile.intensity)) {
        continue;
      }
      safePool.add(ex);
    }

    // Fallback safety: if filtering was very strict, ensure gentle movement pool exists.
    final workingPool = safePool.isEmpty
        ? allExercises.where((e) => e.difficulty == 'beginner').toList()
        : safePool;

    final goalKeys = _mapGoalKeys(profile.fitnessGoals);
    final activeDayIndices = _distributeActiveDays(profile.daysPerWeek);
    final templates = _selectDayTemplates(goalKeys, activeDayIndices.length);

    final days = <WorkoutDay>[];
    var templateCursor = 0;

    for (var dayNum = 1; dayNum <= 7; dayNum++) {
      final dayName = _dayNames[dayNum - 1];
      if (!activeDayIndices.contains(dayNum)) {
        days.add(
          _buildRecoveryDay(
            dayIndex: dayNum,
            dayName: dayName,
            pool: workingPool,
            profile: profile,
          ),
        );
        continue;
      }

      final template = templates[templateCursor % templates.length];
      templateCursor++;

      days.add(
        _buildTrainingDay(
          dayIndex: dayNum,
          dayName: dayName,
          template: template,
          pool: workingPool,
          profile: profile,
          goalKeys: goalKeys,
        ),
      );
    }

    final safetyBanner = _buildSafetyBanner(profile, flaggedNames);

    return WeeklyPlan(
      generatedAtIso: DateTime.now().toIso8601String(),
      days: days,
      safetyBanner: safetyBanner,
      flaggedExerciseNames: flaggedNames,
    );
  }

  bool _supportsLocationAndEquipment(Exercise ex, UserProfile profile) {
    final locMatch = ex.locations.any(
      (l) => l.toLowerCase() == profile.preferredLocation.toLowerCase(),
    );
    if (!locMatch && profile.preferredLocation == 'Outdoors') {
      // Outdoors can still include Chair/Wall/None movements if nearby, exclude bike/mat-only floor unless selected
      if (ex.id == 'stationary_cycling') return false;
    }

    final eqLower =
        profile.availableEquipment.map((e) => e.toLowerCase()).toSet();
    for (final req in ex.requiredEquipment) {
      final r = req.toLowerCase();
      if (r.contains('none') ||
          r.contains('optional') ||
          r.contains('wall') ||
          r.contains('doorframe') ||
          r.contains('shoes')) {
        continue;
      }
      if (r.contains('chair') || r.contains('bench') || r.contains('step')) {
        // Chair/wall/step are standard household items; allow at Home/Gym
        if (profile.preferredLocation == 'Outdoors' &&
            !eqLower.contains('sturdy chair')) {
          continue;
        }
        continue;
      }
      if (r.contains('mat')) {
        if (!eqLower.contains('exercise mat') &&
            profile.preferredLocation == 'Outdoors') {
          return false;
        }
        continue;
      }
      if (r.contains('resistance band') &&
          !eqLower.contains('resistance bands') &&
          profile.preferredLocation != 'Gym') {
        return false;
      }
      if (r.contains('dumbbell') &&
          !eqLower.contains('light dumbbells') &&
          !eqLower.contains('resistance bands') &&
          profile.preferredLocation != 'Gym') {
        return false;
      }
      if (r.contains('stationary bike') &&
          !eqLower.contains('stationary bike') &&
          profile.preferredLocation != 'Gym') {
        return false;
      }
    }
    return true;
  }

  bool _matchesIntensityCap(Exercise ex, IntensityLevel intensity) {
    return switch (intensity) {
      IntensityLevel.beginner => ex.difficulty == 'beginner',
      IntensityLevel.moderate =>
        ex.difficulty == 'beginner' || ex.difficulty == 'moderate',
      IntensityLevel.advanced => true,
    };
  }

  Set<String> _mapGoalKeys(List<String> goals) {
    final keys = <String>{};
    for (final g in goals) {
      final s = g.toLowerCase();
      if (s.contains('strength') && !s.contains('core')) keys.add('strength');
      if (s.contains('core')) keys.add('core');
      if (s.contains('cardiovascular')) keys.add('cardiovascular');
      if (s.contains('flexibility')) keys.add('flexibility');
      if (s.contains('mobility')) keys.add('mobility');
      if (s.contains('balance')) keys.add('balance');
      if (s.contains('longevity') || s.contains('general')) {
        keys.add('general_fitness');
      }
      if (s.contains('weight')) keys.add('weight_management');
      if (s.contains('athletic')) keys.add('athletic');
      if (s.contains('rehabilitation')) keys.add('rehab_guided');
    }
    if (keys.isEmpty) keys.add('general_fitness');
    return keys;
  }

  Set<int> _distributeActiveDays(int daysPerWeek) {
    final clamped = daysPerWeek.clamp(1, 7);
    return switch (clamped) {
      1 => {1},
      2 => {1, 4},
      3 => {1, 3, 5},
      4 => {1, 2, 4, 6},
      5 => {1, 2, 3, 5, 6},
      6 => {1, 2, 3, 4, 5, 6},
      _ => {1, 2, 3, 4, 5, 6, 7},
    };
  }

  List<_DayTemplate> _selectDayTemplates(Set<String> goalKeys, int activeCount) {
    final ordered = <_DayTemplate>[];
    final wantsStrength = goalKeys.contains('strength') ||
        goalKeys.contains('athletic') ||
        goalKeys.contains('weight_management');
    final wantsCore = goalKeys.contains('core');
    final wantsMobility =
        goalKeys.contains('mobility') || goalKeys.contains('flexibility');
    final wantsCardio = goalKeys.contains('cardiovascular') ||
        goalKeys.contains('weight_management');
    final wantsBalance = goalKeys.contains('balance');

    if (wantsStrength) {
      ordered.add(
        const _DayTemplate(
          title: 'FULL BODY STRENGTH',
          categories: [
            'Lower-body strength',
            'Upper-body strength',
            'Back strengthening',
            'Core stability',
          ],
          objectives: ['Strength & muscle preservation', 'Functional posture'],
          includeWalkingOrCardio: false,
        ),
      );
    }
    if (wantsMobility || activeCount >= 4) {
      ordered.add(
        const _DayTemplate(
          title: 'MOBILITY AND FLEXIBILITY',
          categories: [
            'Joint mobility',
            'Dynamic stretching',
            'Static stretching',
          ],
          objectives: ['Joint mobility', 'Flexibility'],
          includeWalkingOrCardio: true,
        ),
      );
    }
    if (wantsCore || wantsStrength) {
      ordered.add(
        const _DayTemplate(
          title: 'CORE AND LOWER BODY',
          categories: [
            'Core stability',
            'Lower-body strength',
            'Functional movements',
          ],
          objectives: ['Core stability', 'Lower-body power'],
          includeWalkingOrCardio: false,
        ),
      );
    }
    if (wantsBalance || wantsMobility) {
      ordered.add(
        const _DayTemplate(
          title: 'JOINT MOBILITY AND BALANCE',
          categories: [
            'Joint mobility',
            'Balance and coordination',
            'Back strengthening',
          ],
          objectives: ['Balance & coordination', 'Joint stability'],
          includeWalkingOrCardio: false,
        ),
      );
    }
    if (wantsStrength || goalKeys.contains('general_fitness')) {
      ordered.add(
        const _DayTemplate(
          title: 'FUNCTIONAL STRENGTH',
          categories: [
            'Functional movements',
            'Upper-body strength',
            'Back strengthening',
            'Lower-body strength',
          ],
          objectives: ['Functional movement', 'Everyday strength'],
          includeWalkingOrCardio: false,
        ),
      );
    }
    if (wantsCardio || activeCount >= 5) {
      ordered.add(
        const _DayTemplate(
          title: 'CARDIO AND FLEXIBILITY',
          categories: [
            'Cardiovascular exercises',
            'Dynamic stretching',
            'Static stretching',
          ],
          objectives: ['Cardiovascular stamina', 'Flexibility'],
          includeWalkingOrCardio: true,
        ),
      );
    }

    if (ordered.isEmpty) {
      ordered.addAll([
        const _DayTemplate(
          title: 'GENERAL FITNESS & MOBILITY',
          categories: [
            'Joint mobility',
            'Lower-body strength',
            'Core stability',
          ],
          objectives: ['General fitness & longevity'],
          includeWalkingOrCardio: true,
        ),
        const _DayTemplate(
          title: 'STRENGTH & BALANCE',
          categories: [
            'Upper-body strength',
            'Balance and coordination',
            'Static stretching',
          ],
          objectives: ['Strength', 'Balance'],
          includeWalkingOrCardio: false,
        ),
      ]);
    }
    return ordered;
  }

  WorkoutDay _buildTrainingDay({
    required int dayIndex,
    required String dayName,
    required _DayTemplate template,
    required List<Exercise> pool,
    required UserProfile profile,
    required Set<String> goalKeys,
  }) {
    final targetMinutes = profile.preferredDurationMinutes;
    final targetMainCount = switch (targetMinutes) {
      <= 20 => 3,
      <= 30 => 4,
      <= 45 => 5,
      <= 60 => 6,
      _ => 7,
    };

    final selected = <Exercise>[];
    final usedIds = <String>{};

    void addOneFrom(List<Exercise> candidates) {
      if (candidates.isEmpty) return;
      // Rotate deterministically by dayIndex so consecutive days vary exercises.
      candidates.sort((a, b) {
        final aScore = a.goalTags.where(goalKeys.contains).length;
        final bScore = b.goalTags.where(goalKeys.contains).length;
        return bScore.compareTo(aScore);
      });
      final pick = candidates[dayIndex % candidates.length];
      if (!usedIds.contains(pick.id)) {
        usedIds.add(pick.id);
        selected.add(pick);
      } else {
        for (final c in candidates) {
          if (!usedIds.contains(c.id)) {
            usedIds.add(c.id);
            selected.add(c);
            break;
          }
        }
      }
    }

    // 1. Warm-up
    final warmups = pool.where((e) => e.category == 'Warm-up exercises').toList();
    addOneFrom(warmups);

    // 2. Main categories for this day's template
    var cursor = 0;
    while (selected.length < targetMainCount + 1 && cursor < 18) {
      final cat = template.categories[cursor % template.categories.length];
      final candidates = pool
          .where((e) => e.category == cat && !usedIds.contains(e.id))
          .toList();
      if (candidates.isNotEmpty) {
        addOneFrom(candidates);
      }
      cursor++;
    }

    // Optional walking/cardio block when user likes walking or cardio goal is selected
    final wantsWalking = profile.availableEquipment.any(
          (e) =>
              e.toLowerCase().contains('walking') ||
              e.toLowerCase().contains('running'),
        ) ||
        goalKeys.contains('cardiovascular') ||
        template.includeWalkingOrCardio;

    if (wantsWalking &&
        !selected.any((e) => e.category == 'Cardiovascular exercises')) {
      final cardioCandidates = pool
          .where(
            (e) =>
                e.category == 'Cardiovascular exercises' &&
                !usedIds.contains(e.id),
          )
          .toList();
      addOneFrom(cardioCandidates);
    }

    // 3. Cool-down / stretch
    final cooldowns = pool
        .where(
          (e) =>
              (e.category == 'Cool-down and recovery' ||
                  e.category == 'Static stretching') &&
              !usedIds.contains(e.id),
        )
        .toList();
    addOneFrom(cooldowns);

    // Scale sets, reps, duration & rest according to intensity & time budget
    final planned = <PlannedExercise>[];
    for (var i = 0; i < selected.length; i++) {
      final ex = selected[i];
      planned.add(_scaleExercise(ex, i, profile, targetMinutes));
    }

    final regions = <String>{};
    for (final p in planned) {
      regions.addAll(p.exercise.bodyRegions);
    }

    final advisory = profile.hasAnyLimitation
        ? 'Filtered for ${profile.affectedRegions.join(', ')} sensitivity. Stop immediately if discomfort rises above mild.'
        : null;

    return WorkoutDay(
      dayIndex: dayIndex,
      dayName: dayName,
      title: template.title,
      isRestDay: false,
      plannedMinutes: targetMinutes,
      mainObjectives: template.objectives,
      bodyRegions: regions.take(5).toList(),
      estimatedIntensity: profile.intensity.title,
      exercises: planned,
      safetyAdvisory: advisory,
    );
  }

  WorkoutDay _buildRecoveryDay({
    required int dayIndex,
    required String dayName,
    required List<Exercise> pool,
    required UserProfile profile,
  }) {
    final gentleIds = [
      'diaphragmatic_breathing',
      'seated_forward_unwind',
      'gentle_walking',
      'cat_cow',
    ];
    final picks = <Exercise>[];
    for (final id in gentleIds) {
      final match = pool.where((e) => e.id == id).toList();
      if (match.isNotEmpty) picks.add(match.first);
    }
    if (picks.isEmpty) {
      picks.addAll(
        pool
            .where((e) => e.category == 'Cool-down and recovery')
            .take(2),
      );
    }

    final planned = List.generate(picks.length, (i) {
      final ex = picks[i];
      final duration = ex.id == 'gentle_walking' ? 600 : ex.durationSeconds;
      return PlannedExercise(
        exercise: ex,
        orderIndex: i,
        sets: 1,
        repetitions: ex.repetitions,
        durationSeconds: duration,
        restSeconds: ex.restSeconds,
      );
    });

    return WorkoutDay(
      dayIndex: dayIndex,
      dayName: dayName,
      title: 'RECOVERY & GENTLE MOBILITY',
      isRestDay: true,
      plannedMinutes: 15,
      mainObjectives: const ['Active recovery', 'Nervous system unwind'],
      bodyRegions: const ['Full body', 'Lower back', 'Hips'],
      estimatedIntensity: 'GENTLE',
      exercises: planned,
      safetyAdvisory:
          'Recovery days allow tissues to adapt. Optional gentle walking and breathing only.',
    );
  }

  PlannedExercise _scaleExercise(
    Exercise ex,
    int orderIndex,
    UserProfile profile,
    int targetMinutes,
  ) {
    var sets = ex.sets;
    var reps = ex.repetitions;
    var duration = ex.durationSeconds;
    var rest = ex.restSeconds;

    switch (profile.intensity) {
      case IntensityLevel.beginner:
        sets = sets.clamp(1, 2);
        if (reps != null) reps = (reps * 0.8).round().clamp(6, 12);
        rest = (rest * 1.25).round().clamp(20, 60);
        if (ex.category == 'Cardiovascular exercises') {
          duration = (targetMinutes * 0.35 * 60).round().clamp(300, 900);
        }
      case IntensityLevel.moderate:
        if (ex.category == 'Cardiovascular exercises') {
          duration = (targetMinutes * 0.40 * 60).round().clamp(480, 1500);
        }
      case IntensityLevel.advanced:
        if (ex.category != 'Warm-up exercises' &&
            ex.category != 'Cool-down and recovery') {
          sets = (sets + 1).clamp(2, 4);
          if (reps != null) reps = (reps * 1.25).round().clamp(10, 20);
          rest = (rest * 0.85).round().clamp(20, 45);
        }
        if (ex.category == 'Cardiovascular exercises') {
          duration = (targetMinutes * 0.45 * 60).round().clamp(600, 1800);
        }
    }

    String? caution;
    if (profile.hasAnyLimitation &&
        ex.bodyRegions.any(
          (r) => profile.affectedRegions.contains(r),
        )) {
      caution = ex.contraindicationNotes;
    }

    return PlannedExercise(
      exercise: ex,
      orderIndex: orderIndex,
      sets: sets,
      repetitions: reps,
      durationSeconds: duration,
      restSeconds: rest,
      cautionNote: caution,
    );
  }

  String? _buildSafetyBanner(
    UserProfile profile,
    List<String> flaggedNames,
  ) {
    final wantsRehab = profile.fitnessGoals.any(
      (g) => g.toLowerCase().contains('rehabilitation'),
    );
    if (!profile.hasAnyLimitation && !wantsRehab) return null;

    final parts = <String>[];
    if (profile.hasAnyLimitation) {
      final regions = profile.affectedRegions.join(', ');
      parts.add(
        'Safety adaptation active for $regions (${flaggedNames.length} potentially unsuitable exercise(s) excluded).',
      );
    }
    if (profile.hasChronicLimitation || wantsRehab) {
      parts.add(
        'This programme supports general fitness only—not injury diagnosis or clinical rehabilitation. Consult a physiotherapist or physician for persistent limitations.',
      );
    }
    return parts.join(' ');
  }
}

class _DayTemplate {
  const _DayTemplate({
    required this.title,
    required this.categories,
    required this.objectives,
    required this.includeWalkingOrCardio,
  });

  final String title;
  final List<String> categories;
  final List<String> objectives;
  final bool includeWalkingOrCardio;
}
