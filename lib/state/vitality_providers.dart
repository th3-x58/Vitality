import 'dart:async';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import '../core/l10n/app_strings.dart';
import '../models/exercise.dart';
import '../models/user_profile.dart';
import '../models/workout_log.dart';
import '../models/workout_plan.dart';
import '../services/exercise_repository.dart';
import '../services/local_database.dart';
import '../services/personalisation_engine.dart';
import '../services/timer_notification_service.dart';

final exerciseRepositoryProvider = Provider<ExerciseRepository>(
  (ref) => ExerciseRepository(),
);

final localDatabaseProvider = Provider<LocalDatabase>(
  (ref) => LocalDatabase(),
);

final personalisationEngineProvider = Provider<PersonalisationEngine>(
  (ref) => const PersonalisationEngine(),
);

final timerNotificationProvider = Provider<TimerNotificationService>(
  (ref) => TimerNotificationService(),
);

/// Current bottom tab index:
/// 0 = Profile, 1 = Action Plan, 2 = Tracker, 3 = Nourish
class TabIndexNotifier extends Notifier<int> {
  @override
  int build() => 1;

  void setTab(int index) => state = index;
}

final tabIndexProvider = NotifierProvider<TabIndexNotifier, int>(
  TabIndexNotifier.new,
);

class LanguageNotifier extends Notifier<AppLanguage> {
  @override
  AppLanguage build() => AppLanguage.en;

  Future<void> setLanguage(AppLanguage lang) async {
    state = lang;
    await ref.read(localDatabaseProvider).setSetting('app_language', lang.code);
  }

  void hydrate(String? code) {
    state = AppLanguage.fromCode(code);
  }
}

final languageProvider = NotifierProvider<LanguageNotifier, AppLanguage>(
  LanguageNotifier.new,
);

final appStringsProvider = Provider<AppStrings>(
  (ref) => AppStrings(ref.watch(languageProvider)),
);

/// Main persistent application state (Profile + Exercise Library + Weekly Plan + Logs).
class VitalityAppState {
  const VitalityAppState({
    required this.isLoading,
    required this.exercises,
    required this.exercisesById,
    required this.profile,
    required this.weeklyPlan,
    required this.sessions,
    required this.exerciseLogs,
    required this.weightHistory,
  });

  final bool isLoading;
  final List<Exercise> exercises;
  final Map<String, Exercise> exercisesById;
  final UserProfile? profile;
  final WeeklyPlan? weeklyPlan;
  final List<WorkoutSessionLog> sessions;
  final List<ExerciseLogEntry> exerciseLogs;
  final List<WeightLogEntry> weightHistory;

  bool get needsOnboarding => profile == null || !profile!.onboardingCompleted;

  VitalityAppState copyWith({
    bool? isLoading,
    List<Exercise>? exercises,
    Map<String, Exercise>? exercisesById,
    UserProfile? profile,
    bool clearProfile = false,
    WeeklyPlan? weeklyPlan,
    bool clearPlan = false,
    List<WorkoutSessionLog>? sessions,
    List<ExerciseLogEntry>? exerciseLogs,
    List<WeightLogEntry>? weightHistory,
  }) {
    return VitalityAppState(
      isLoading: isLoading ?? this.isLoading,
      exercises: exercises ?? this.exercises,
      exercisesById: exercisesById ?? this.exercisesById,
      profile: clearProfile ? null : (profile ?? this.profile),
      weeklyPlan: clearPlan ? null : (weeklyPlan ?? this.weeklyPlan),
      sessions: sessions ?? this.sessions,
      exerciseLogs: exerciseLogs ?? this.exerciseLogs,
      weightHistory: weightHistory ?? this.weightHistory,
    );
  }
}

class VitalityAppNotifier extends Notifier<VitalityAppState> {
  @override
  VitalityAppState build() {
    Future.microtask(_bootstrap);
    return const VitalityAppState(
      isLoading: true,
      exercises: [],
      exercisesById: {},
      profile: null,
      weeklyPlan: null,
      sessions: [],
      exerciseLogs: [],
      weightHistory: [],
    );
  }

  Future<void> _bootstrap() async {
    final repo = ref.read(exerciseRepositoryProvider);
    final db = ref.read(localDatabaseProvider);
    final exercises = await repo.loadAll();
    final byId = await repo.loadMapById();
    final profile = await db.getProfile();
    final plan = await db.getWeeklyPlan(byId);
    final sessions = await db.getAllSessions();
    final logs = await db.getAllExerciseLogs();
    final weights = await db.getWeightHistory();
    final langCode = await db.getSetting('app_language');
    ref.read(languageProvider.notifier).hydrate(langCode);

    state = VitalityAppState(
      isLoading: false,
      exercises: exercises,
      exercisesById: byId,
      profile: profile,
      weeklyPlan: plan,
      sessions: sessions,
      exerciseLogs: logs,
      weightHistory: weights,
    );

    if (profile == null || !profile.onboardingCompleted) {
      ref.read(tabIndexProvider.notifier).setTab(0);
    } else {
      ref.read(tabIndexProvider.notifier).setTab(1);
    }
  }

  Future<void> saveProfileAndGeneratePlan(
    UserProfile profile, {
    bool navigateToPlan = true,
  }) async {
    final db = ref.read(localDatabaseProvider);
    final engine = ref.read(personalisationEngineProvider);
    final completedProfile = profile.copyWith(onboardingCompleted: true);
    await db.saveProfile(completedProfile);

    // Log weight history entry if changed or first entry
    if (completedProfile.weightKg > 0) {
      final today = DateFormat('yyyy-MM-dd').format(DateTime.now());
      final latest = state.weightHistory.isNotEmpty
          ? state.weightHistory.last
          : null;
      if (latest == null ||
          latest.dateIso != today ||
          (latest.weightKg - completedProfile.weightKg).abs() >= 0.1) {
        await db.addWeightEntry(
          WeightLogEntry(dateIso: today, weightKg: completedProfile.weightKg),
        );
      }
    }

    final plan = engine.generateWeeklyPlan(
      profile: completedProfile,
      allExercises: state.exercises,
    );
    await db.saveWeeklyPlan(plan);

    final weights = await db.getWeightHistory();
    state = state.copyWith(
      profile: completedProfile,
      weeklyPlan: plan,
      weightHistory: weights,
    );

    if (navigateToPlan) {
      ref.read(tabIndexProvider.notifier).setTab(1);
    }
  }

  Future<void> regeneratePlanOnly() async {
    final p = state.profile;
    if (p == null) return;
    final db = ref.read(localDatabaseProvider);
    final engine = ref.read(personalisationEngineProvider);
    final plan = engine.generateWeeklyPlan(
      profile: p,
      allExercises: state.exercises,
    );
    await db.saveWeeklyPlan(plan);
    state = state.copyWith(weeklyPlan: plan);
  }

  Future<void> logWeightEntry(double weightKg) async {
    final db = ref.read(localDatabaseProvider);
    final today = DateFormat('yyyy-MM-dd').format(DateTime.now());
    await db.addWeightEntry(WeightLogEntry(dateIso: today, weightKg: weightKg));
    if (state.profile != null) {
      final updated = state.profile!.copyWith(weightKg: weightKg);
      await db.saveProfile(updated);
      state = state.copyWith(profile: updated);
    }
    final weights = await db.getWeightHistory();
    state = state.copyWith(weightHistory: weights);
  }

  Future<void> recordCompletedSession({
    required WorkoutSessionLog session,
    required List<ExerciseLogEntry> entries,
  }) async {
    final db = ref.read(localDatabaseProvider);
    await db.saveCompletedWorkout(session: session, entries: entries);
    final sessions = await db.getAllSessions();
    final logs = await db.getAllExerciseLogs();
    state = state.copyWith(sessions: sessions, exerciseLogs: logs);
  }

  Future<void> deleteExerciseLog(int id) async {
    final db = ref.read(localDatabaseProvider);
    await db.deleteExerciseLog(id);
    final logs = await db.getAllExerciseLogs();
    state = state.copyWith(exerciseLogs: logs);
  }

  Future<void> deleteSession(String sessionId) async {
    final db = ref.read(localDatabaseProvider);
    await db.deleteSessionAndLogs(sessionId);
    final sessions = await db.getAllSessions();
    final logs = await db.getAllExerciseLogs();
    state = state.copyWith(sessions: sessions, exerciseLogs: logs);
  }

  Future<void> resetAllTrackingHistory() async {
    final db = ref.read(localDatabaseProvider);
    await db.resetAllTrackingHistory();
    state = state.copyWith(sessions: const [], exerciseLogs: const []);
  }

  Future<String> exportBackupJson() =>
      ref.read(localDatabaseProvider).exportBackupJson();

  Future<void> restoreBackupJson(String jsonString) async {
    final db = ref.read(localDatabaseProvider);
    await db.restoreFromBackupJson(jsonString);
    await _bootstrap();
  }
}

final vitalityAppProvider =
    NotifierProvider<VitalityAppNotifier, VitalityAppState>(
  VitalityAppNotifier.new,
);
