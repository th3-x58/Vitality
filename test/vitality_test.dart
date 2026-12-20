import 'dart:convert';
import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:vitality/main.dart';
import 'package:vitality/models/exercise.dart';
import 'package:vitality/models/user_profile.dart';
import 'package:vitality/models/workout_log.dart';
import 'package:vitality/models/workout_plan.dart';
import 'package:vitality/services/exercise_repository.dart';
import 'package:vitality/services/local_database.dart';
import 'package:vitality/services/personalisation_engine.dart';
import 'package:vitality/state/vitality_providers.dart';

class _InMemoryLocalDatabase extends LocalDatabase {
  Map<String, dynamic>? _profileRow;
  Map<String, dynamic>? _planRow;
  final List<Map<String, dynamic>> _sessionRows = [];
  final List<Map<String, dynamic>> _logRows = [];
  final List<Map<String, dynamic>> _weightRows = [];
  final Map<String, String> _settings = {};
  int _autoId = 1;

  @override
  Future<String?> getSetting(String key) async => _settings[key];

  @override
  Future<void> setSetting(String key, String value) async {
    _settings[key] = value;
  }

  @override
  Future<UserProfile?> getProfile() async =>
      _profileRow == null ? null : UserProfile.fromDbMap(_profileRow!);

  @override
  Future<void> saveProfile(UserProfile profile) async {
    _profileRow = profile.toDbMap();
  }

  @override
  Future<WeeklyPlan?> getWeeklyPlan(Map<String, Exercise> byId) async =>
      _planRow == null ? null : WeeklyPlan.fromDbMap(_planRow!, byId);

  @override
  Future<void> saveWeeklyPlan(WeeklyPlan plan) async {
    _planRow = plan.toDbMap();
  }

  @override
  Future<void> saveCompletedWorkout({
    required WorkoutSessionLog session,
    required List<ExerciseLogEntry> entries,
  }) async {
    _sessionRows.removeWhere((r) => r['session_id'] == session.sessionId);
    _sessionRows.add(session.toDbMap());
    for (final e in entries) {
      final map = e.toDbMap();
      map['id'] = _autoId++;
      _logRows.add(map);
    }
  }

  @override
  Future<List<WorkoutSessionLog>> getAllSessions() async =>
      _sessionRows.map(WorkoutSessionLog.fromDbMap).toList();

  @override
  Future<List<ExerciseLogEntry>> getAllExerciseLogs() async =>
      _logRows.map(ExerciseLogEntry.fromDbMap).toList();

  @override
  Future<void> addWeightEntry(WeightLogEntry entry) async {
    final map = entry.toDbMap();
    map['id'] = _autoId++;
    _weightRows.add(map);
  }

  @override
  Future<List<WeightLogEntry>> getWeightHistory() async =>
      _weightRows.map(WeightLogEntry.fromDbMap).toList();

  @override
  Future<void> resetAllTrackingHistory() async {
    _sessionRows.clear();
    _logRows.clear();
  }

  @override
  Future<void> deleteExerciseLog(int id) async {
    _logRows.removeWhere((r) => r['id'] == id);
  }
}

void main() {
  List<Exercise> loadDiskExercises() {
    final file = File('assets/data/exercises.json');
    final decoded = jsonDecode(file.readAsStringSync()) as List<dynamic>;
    final i18nFile = File('assets/data/exercises_i18n.json');
    final i18nMap = i18nFile.existsSync()
        ? jsonDecode(i18nFile.readAsStringSync()) as Map<String, dynamic>
        : <String, dynamic>{};

    return decoded.map((e) {
      final base = Exercise.fromJson(e as Map<String, dynamic>);
      final entryI18n = i18nMap[base.id];
      if (entryI18n is Map<String, dynamic>) {
        final typed = <String, Map<String, dynamic>>{};
        entryI18n.forEach((k, v) {
          if (v is Map<String, dynamic>) typed[k] = v;
        });
        return base.withTranslations(typed);
      }
      return base;
    }).toList();
  }

  test('Bundled exercise database has 60 exercises, 12 categories, pose keys, HI/MR text, and SVGs', () {
    final exercises = loadDiskExercises();
    expect(exercises.length, 60);

    final categories = exercises.map((e) => e.category).toSet();
    expect(categories.length, 12);

    for (final ex in exercises) {
      expect(ex.name.isNotEmpty, true);
      expect(ex.pose.isNotEmpty, true);
      expect(ex.executionInstructions.isNotEmpty, true);
      expect(ex.safetyPrecautions.isNotEmpty, true);
      expect(ex.commonMistakes.isNotEmpty, true);
      for (final code in ['hi', 'mr']) {
        final loc = ex.localized(code);
        expect(loc.name, isNot(ex.name), reason: 'Missing $code name for ${ex.id}');
        expect(loc.startingPosition, isNot(ex.startingPosition));
        expect(loc.executionInstructions.isNotEmpty, true);
        expect(loc.benefits.isNotEmpty, true);
        expect(loc.safetyPrecautions.isNotEmpty, true);
        expect(loc.commonMistakes.isNotEmpty, true);
      }
      expect(File(ex.illustrationAsset).existsSync(), true,
          reason: 'Missing SVG asset: ${ex.illustrationAsset}');
    }
  });

  test('PersonalisationEngine creates varied 6-day moderate plan and filters shoulder injuries', () {
    final exercises = loadDiskExercises();
    const engine = PersonalisationEngine();

    const profile = UserProfile(
      name: 'Rohan',
      age: 55,
      gender: 'Male',
      heightCm: 175,
      weightKg: 76,
      activityLevel: ActivityLevel.moderatelyActive,
      limitations: [
        PhysicalLimitation(
          region: 'Shoulders',
          issueType: 'Joint stiffness',
          duration: '3+ years',
        ),
      ],
      fitnessGoals: [
        'Strength and muscle preservation',
        'Core strength and stability',
        'Joint mobility',
        'Flexibility',
      ],
      intensity: IntensityLevel.moderate,
      daysPerWeek: 6,
      preferredDurationMinutes: 60,
      preferredLocation: 'Home',
      availableEquipment: [
        'Bodyweight only',
        'Walking',
        'Sturdy chair',
        'Exercise mat',
        'Resistance bands',
      ],
      onboardingCompleted: true,
    );

    final plan = engine.generateWeeklyPlan(
      profile: profile,
      allExercises: exercises,
    );

    expect(plan.days.length, 7);
    expect(plan.activeDaysCount, 6);
    expect(plan.safetyBanner, isNotNull);
    expect(plan.flaggedExerciseNames, contains('Controlled Overhead Press'));

    for (final day in plan.days) {
      for (final p in day.exercises) {
        expect(p.exercise.id, isNot('band_overhead_press'));
      }
    }
  });

  test('Profile, plan, workout session, logs, and backup serialization round-trip cleanly', () async {
    final localDb = _InMemoryLocalDatabase();
    final exercises = loadDiskExercises();
    final byId = {for (final e in exercises) e.id: e};

    const profile = UserProfile(
      name: 'zyx',
      age: 42,
      gender: 'Female',
      heightCm: 162,
      weightKg: 60,
      activityLevel: ActivityLevel.lightlyActive,
      limitations: [],
      fitnessGoals: ['Core strength and stability', 'Flexibility'],
      intensity: IntensityLevel.beginner,
      daysPerWeek: 4,
      preferredDurationMinutes: 30,
      preferredLocation: 'Home',
      availableEquipment: ['Bodyweight only', 'Exercise mat', 'Sturdy chair'],
      onboardingCompleted: true,
    );

    await localDb.saveProfile(profile);
    final loadedProfile = await localDb.getProfile();
    expect(loadedProfile?.name, 'zyx');
    expect(loadedProfile?.bmi, closeTo(22.86, 0.1));

    final plan = const PersonalisationEngine().generateWeeklyPlan(
      profile: profile,
      allExercises: exercises,
    );
    await localDb.saveWeeklyPlan(plan);
    final loadedPlan = await localDb.getWeeklyPlan(byId);
    expect(loadedPlan?.days.length, 7);

    final nowMs = DateTime.now().millisecondsSinceEpoch;
    final session = WorkoutSessionLog(
      sessionId: 'test_sess_1',
      dateIso: '2026-12-18',
      dayIndex: 5,
      workoutTitle: 'CORE AND LOWER BODY',
      startedAtEpochMs: nowMs - 900000,
      completedAtEpochMs: nowMs,
      totalActiveSeconds: 600,
      totalRestSeconds: 120,
      plannedExerciseCount: 4,
      completedExerciseCount: 4,
      skippedExerciseCount: 0,
      completionPercentage: 100.0,
      estimatedCalories: 65.0,
    );
    final logEntry = ExerciseLogEntry(
      sessionId: 'test_sess_1',
      dateIso: '2026-12-18',
      startedAtEpochMs: nowMs - 600000,
      exerciseId: 'chair_squats',
      exerciseName: 'Chair Squats',
      category: 'Lower-body strength',
      illustrationAsset: 'assets/illustrations/exercises/chair_squats.svg',
      status: 'completed',
      setsCompleted: 3,
      repsCompleted: 30,
      durationSeconds: 120,
      restSeconds: 90,
      bodyRegions: const ['Hips', 'Knees', 'Ankles'],
      anatomyPrimary: const ['quads', 'glutes'],
      anatomySecondary: const ['core'],
      benefits: const ['Builds foundational lower-body strength'],
      painFeedback: PainFeedbackLevel.none,
      estimatedCalories: 24.0,
    );

    await localDb.saveCompletedWorkout(session: session, entries: [logEntry]);
    expect((await localDb.getAllSessions()).length, 1);
    expect((await localDb.getAllExerciseLogs()).first.exerciseName, 'Chair Squats');
  });

  testWidgets('Gentle Progress 4 tabs, tap-to-enlarge sheet, and Hindi/Marathi language switching', (tester) async {
    final localDb = _InMemoryLocalDatabase();
    final exercises = loadDiskExercises();
    const profile = UserProfile(
      name: 'zyx',
      age: 38,
      gender: 'Male',
      heightCm: 174,
      weightKg: 72,
      activityLevel: ActivityLevel.moderatelyActive,
      limitations: [],
      fitnessGoals: ['Strength and muscle preservation', 'Joint mobility'],
      intensity: IntensityLevel.moderate,
      daysPerWeek: 5,
      preferredDurationMinutes: 45,
      preferredLocation: 'Home',
      availableEquipment: ['Bodyweight only', 'Sturdy chair', 'Exercise mat'],
      onboardingCompleted: true,
    );
    await localDb.saveProfile(profile);
    await localDb.saveWeeklyPlan(
      const PersonalisationEngine().generateWeeklyPlan(
        profile: profile,
        allExercises: exercises,
      ),
    );
    final repo = ExerciseRepository()..seedForTests(exercises);

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          localDatabaseProvider.overrideWithValue(localDb),
          exerciseRepositoryProvider.overrideWithValue(repo),
        ],
        child: const VitalityApp(),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text("TODAY'S WORKOUT"), findsOneWidget);
    expect(find.textContaining('VYAYAM'), findsOneWidget);
    // No cluttered info icon button
    expect(find.byIcon(Icons.info_outline_rounded), findsNothing);

    // Scroll down to Exercise Sequence and tap first exercise row to enlarge pop-up
    await tester.drag(find.byType(ListView).first, const Offset(0, -350));
    await tester.pump();
    final firstTile = find.byType(ListTile).first;
    await tester.ensureVisible(firstTile);
    await tester.tap(firstTile);
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.text('How to Do It'), findsOneWidget);
    await tester.tap(find.byIcon(Icons.close_rounded));
    await tester.pump(const Duration(milliseconds: 300));

    // Switch to Profile and test Hindi + Marathi localization
    await tester.tap(find.text('Profile'));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('हिन्दी (हिं)'));
    await tester.tap(find.text('हिन्दी (हिं)'));
    await tester.pumpAndSettle();
    expect(find.text('प्रोफ़ाइल'), findsWidgets);
    expect(find.text('एक्शन प्लान'), findsOneWidget);

    await tester.ensureVisible(find.text('मराठी (म)'));
    await tester.tap(find.text('मराठी (म)'));
    await tester.pumpAndSettle();
    expect(find.text('अॅक्शन प्लॅन'), findsOneWidget);
    expect(find.text('पोषण'), findsOneWidget);

    // Switch back to Action Plan in Marathi and verify enlarged sheet has Marathi description/benefits/safety
    await tester.tap(find.text('अॅक्शन प्लॅन'));
    await tester.pumpAndSettle();
    final actionPlanListTile = find
        .descendant(
          of: find.byWidgetPredicate((w) => w.runtimeType.toString() == 'ActionPlanTab'),
          matching: find.byType(ListTile),
        )
        .first;
    await tester.ensureVisible(actionPlanListTile);
    await tester.tap(actionPlanListTile);
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.text('व्यायाम कसा करावा'), findsOneWidget);
    final detailScrollable = find.descendant(
      of: find.byKey(const Key('exercise_detail_list')),
      matching: find.byType(Scrollable),
    );
    await tester.scrollUntilVisible(
      find.text('लक्ष्यित स्नायू व फायदे'),
      120,
      scrollable: detailScrollable,
    );
    expect(find.text('लक्ष्यित स्नायू व फायदे'), findsOneWidget);
    await tester.scrollUntilVisible(
      find.text('सुरक्षितता, सामान्य चुका व पर्याय'),
      120,
      scrollable: detailScrollable,
    );
    expect(find.text('सुरक्षितता, सामान्य चुका व पर्याय'), findsOneWidget);
  });

  testWidgets('WorkoutPlayer preserves exercise time across mid-set REST and shows FINISH only on last exercise', (tester) async {
    final localDb = _InMemoryLocalDatabase();
    final exercises = loadDiskExercises();
    final timeEx = exercises.firstWhere((e) => e.isTimeBased);
    final secondEx = exercises.firstWhere((e) => e.id == 'chair_squats');

    final customPlan = WeeklyPlan(
      generatedAtIso: DateTime.now().toIso8601String(),
      safetyBanner: null,
      flaggedExerciseNames: const [],
      days: [
        for (var d = 1; d <= 7; d++)
          WorkoutDay(
            dayIndex: d,
            dayName: ['MONDAY', 'TUESDAY', 'WEDNESDAY', 'THURSDAY', 'FRIDAY', 'SATURDAY', 'SUNDAY'][d - 1],
            title: 'GENTLE FLOW',
            isRestDay: false,
            plannedMinutes: 20,
            mainObjectives: const ['Mobility'],
            bodyRegions: const ['Hips'],
            estimatedIntensity: 'BEGINNER',
            exercises: [
              PlannedExercise(
                exercise: timeEx,
                orderIndex: 0,
                sets: 2,
                repetitions: null,
                durationSeconds: 60,
                restSeconds: 20,
              ),
              PlannedExercise(
                exercise: secondEx,
                orderIndex: 1,
                sets: 2,
                repetitions: 10,
                durationSeconds: 60,
                restSeconds: 20,
              ),
            ],
          ),
      ],
    );

    const profile = UserProfile(
      name: 'zyx',
      age: 34,
      gender: 'Female',
      heightCm: 165,
      weightKg: 62,
      activityLevel: ActivityLevel.moderatelyActive,
      limitations: [],
      fitnessGoals: ['Joint mobility'],
      intensity: IntensityLevel.beginner,
      daysPerWeek: 5,
      preferredDurationMinutes: 20,
      preferredLocation: 'Home',
      availableEquipment: ['Bodyweight only', 'Sturdy chair'],
      onboardingCompleted: true,
    );
    await localDb.saveProfile(profile);
    await localDb.saveWeeklyPlan(customPlan);
    final repo = ExerciseRepository()..seedForTests(exercises);

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          localDatabaseProvider.overrideWithValue(localDb),
          exerciseRepositoryProvider.overrideWithValue(repo),
        ],
        child: const VitalityApp(),
      ),
    );
    await tester.pumpAndSettle();

    await tester.ensureVisible(find.text('Start Workout').first);
    await tester.tap(find.text('Start Workout').first);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));

    // Scroll vertical player ListView so timer card & controls are in the 800x600 viewport
    await tester.scrollUntilVisible(
      find.text('01:00'),
      120,
      scrollable: find.descendant(
        of: find.byKey(const Key('player_list')),
        matching: find.byType(Scrollable),
      ),
    );

    // FINISH WORKOUT must NOT be visible on Exercise 1
    expect(find.text('FINISH WORKOUT'), findsNothing);
    expect(find.text('01:00'), findsOneWidget);

    // Start 60s timer, let 3s elapse (~00:57 left), then press REST (20s)
    await tester.ensureVisible(find.text('START'));
    await tester.tap(find.text('START'));
    await tester.pump(const Duration(seconds: 3));

    await tester.ensureVisible(find.text('REST'));
    await tester.tap(find.text('REST'));
    await tester.pump();

    // During rest, rest shows 00:20 AND preserved exercise pause badge shows ~00:57 (not 00:20!)
    expect(find.text('00:20'), findsOneWidget);
    expect(find.textContaining('Exercise paused at 00:5'), findsOneWidget);

    // Resume from rest -> exercise clock must resume from preserved ~00:57, NOT 00:20 or 01:00
    await tester.ensureVisible(find.text('RESUME SET'));
    await tester.tap(find.text('RESUME SET'));
    await tester.pump();
    expect(find.textContaining('00:5'), findsWidgets);

    // Skip Exercise 1 -> advance to Exercise 2 (last exercise) -> wide FINISH WORKOUT bar appears
    await tester.ensureVisible(find.text('SKIP'));
    await tester.tap(find.text('SKIP'));
    await tester.pump(const Duration(milliseconds: 300));

    expect(find.text('FINISH WORKOUT'), findsOneWidget);
    await tester.tap(find.text('FINISH WORKOUT'));
    await tester.pump(const Duration(milliseconds: 300));

    expect(find.text('SESSION RECORDED'), findsOneWidget);
    expect((await localDb.getAllSessions()).length, 1);
  });
}
