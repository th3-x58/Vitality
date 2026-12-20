import 'dart:convert';

enum PainFeedbackLevel {
  none('No discomfort'),
  mild('Mild discomfort'),
  moderate('Moderate discomfort'),
  severe('Severe discomfort');

  const PainFeedbackLevel(this.label);
  final String label;
}

class ExerciseLogEntry {
  const ExerciseLogEntry({
    this.id,
    required this.sessionId,
    required this.dateIso,
    required this.startedAtEpochMs,
    required this.exerciseId,
    required this.exerciseName,
    required this.category,
    required this.illustrationAsset,
    required this.status, // completed | skipped
    required this.setsCompleted,
    required this.repsCompleted,
    required this.durationSeconds,
    required this.restSeconds,
    required this.bodyRegions,
    required this.anatomyPrimary,
    required this.anatomySecondary,
    required this.benefits,
    required this.painFeedback,
    required this.estimatedCalories,
  });

  final int? id;
  final String sessionId;
  final String dateIso; // yyyy-MM-dd
  final int startedAtEpochMs;
  final String exerciseId;
  final String exerciseName;
  final String category;
  final String illustrationAsset;
  final String status; // 'completed' | 'skipped'
  final int setsCompleted;
  final int repsCompleted;
  final int durationSeconds;
  final int restSeconds;
  final List<String> bodyRegions;
  final List<String> anatomyPrimary;
  final List<String> anatomySecondary;
  final List<String> benefits;
  final PainFeedbackLevel painFeedback;
  final double estimatedCalories;

  bool get isCompleted => status == 'completed';

  Map<String, dynamic> toDbMap() => {
        if (id != null) 'id': id,
        'session_id': sessionId,
        'date_iso': dateIso,
        'started_at_ms': startedAtEpochMs,
        'exercise_id': exerciseId,
        'exercise_name': exerciseName,
        'category': category,
        'illustration_asset': illustrationAsset,
        'status': status,
        'sets_completed': setsCompleted,
        'reps_completed': repsCompleted,
        'duration_seconds': durationSeconds,
        'rest_seconds': restSeconds,
        'body_regions_json': jsonEncode(bodyRegions),
        'anatomy_primary_json': jsonEncode(anatomyPrimary),
        'anatomy_secondary_json': jsonEncode(anatomySecondary),
        'benefits_json': jsonEncode(benefits),
        'pain_feedback': painFeedback.name,
        'estimated_calories': estimatedCalories,
      };

  factory ExerciseLogEntry.fromDbMap(Map<String, dynamic> map) {
    return ExerciseLogEntry(
      id: (map['id'] as num?)?.toInt(),
      sessionId: map['session_id'] as String,
      dateIso: map['date_iso'] as String,
      startedAtEpochMs: (map['started_at_ms'] as num).toInt(),
      exerciseId: map['exercise_id'] as String,
      exerciseName: map['exercise_name'] as String,
      category: map['category'] as String,
      illustrationAsset: map['illustration_asset'] as String,
      status: map['status'] as String,
      setsCompleted: (map['sets_completed'] as num).toInt(),
      repsCompleted: (map['reps_completed'] as num).toInt(),
      durationSeconds: (map['duration_seconds'] as num).toInt(),
      restSeconds: (map['rest_seconds'] as num).toInt(),
      bodyRegions: List<String>.from(
        jsonDecode(map['body_regions_json'] as String) as List,
      ),
      anatomyPrimary: List<String>.from(
        jsonDecode(map['anatomy_primary_json'] as String) as List,
      ),
      anatomySecondary: List<String>.from(
        jsonDecode(map['anatomy_secondary_json'] as String) as List,
      ),
      benefits: List<String>.from(
        jsonDecode(map['benefits_json'] as String) as List,
      ),
      painFeedback: PainFeedbackLevel.values.firstWhere(
        (e) => e.name == map['pain_feedback'],
        orElse: () => PainFeedbackLevel.none,
      ),
      estimatedCalories: (map['estimated_calories'] as num).toDouble(),
    );
  }
}

class WorkoutSessionLog {
  const WorkoutSessionLog({
    required this.sessionId,
    required this.dateIso,
    required this.dayIndex,
    required this.workoutTitle,
    required this.startedAtEpochMs,
    required this.completedAtEpochMs,
    required this.totalActiveSeconds,
    required this.totalRestSeconds,
    required this.plannedExerciseCount,
    required this.completedExerciseCount,
    required this.skippedExerciseCount,
    required this.completionPercentage,
    required this.estimatedCalories,
  });

  final String sessionId;
  final String dateIso;
  final int dayIndex;
  final String workoutTitle;
  final int startedAtEpochMs;
  final int completedAtEpochMs;
  final int totalActiveSeconds;
  final int totalRestSeconds;
  final int plannedExerciseCount;
  final int completedExerciseCount;
  final int skippedExerciseCount;
  final double completionPercentage;
  final double estimatedCalories;

  Map<String, dynamic> toDbMap() => {
        'session_id': sessionId,
        'date_iso': dateIso,
        'day_index': dayIndex,
        'workout_title': workoutTitle,
        'started_at_ms': startedAtEpochMs,
        'completed_at_ms': completedAtEpochMs,
        'total_active_seconds': totalActiveSeconds,
        'total_rest_seconds': totalRestSeconds,
        'planned_exercise_count': plannedExerciseCount,
        'completed_exercise_count': completedExerciseCount,
        'skipped_exercise_count': skippedExerciseCount,
        'completion_percentage': completionPercentage,
        'estimated_calories': estimatedCalories,
      };

  factory WorkoutSessionLog.fromDbMap(Map<String, dynamic> map) {
    return WorkoutSessionLog(
      sessionId: map['session_id'] as String,
      dateIso: map['date_iso'] as String,
      dayIndex: (map['day_index'] as num).toInt(),
      workoutTitle: map['workout_title'] as String,
      startedAtEpochMs: (map['started_at_ms'] as num).toInt(),
      completedAtEpochMs: (map['completed_at_ms'] as num).toInt(),
      totalActiveSeconds: (map['total_active_seconds'] as num).toInt(),
      totalRestSeconds: (map['total_rest_seconds'] as num).toInt(),
      plannedExerciseCount: (map['planned_exercise_count'] as num).toInt(),
      completedExerciseCount: (map['completed_exercise_count'] as num).toInt(),
      skippedExerciseCount: (map['skipped_exercise_count'] as num).toInt(),
      completionPercentage: (map['completion_percentage'] as num).toDouble(),
      estimatedCalories: (map['estimated_calories'] as num).toDouble(),
    );
  }
}
