import 'dart:convert';
import 'exercise.dart';

class PlannedExercise {
  const PlannedExercise({
    required this.exercise,
    required this.orderIndex,
    required this.sets,
    required this.repetitions,
    required this.durationSeconds,
    required this.restSeconds,
    this.cautionNote,
  });

  final Exercise exercise;
  final int orderIndex;
  final int sets;
  final int? repetitions;
  final int durationSeconds;
  final int restSeconds;
  final String? cautionNote;

  int get estimatedTotalSeconds {
    if (exercise.isTimeBased) {
      return sets * durationSeconds + (sets - 1).clamp(0, 10) * restSeconds;
    }
    final perSetWork = (repetitions ?? 10) * 4;
    return sets * perSetWork + (sets - 1).clamp(0, 10) * restSeconds;
  }

  Map<String, dynamic> toJson() => {
        'exerciseId': exercise.id,
        'orderIndex': orderIndex,
        'sets': sets,
        'repetitions': repetitions,
        'durationSeconds': durationSeconds,
        'restSeconds': restSeconds,
        'cautionNote': cautionNote,
      };
}

class WorkoutDay {
  const WorkoutDay({
    required this.dayIndex, // 1 = Monday .. 7 = Sunday
    required this.dayName,
    required this.title,
    required this.isRestDay,
    required this.plannedMinutes,
    required this.mainObjectives,
    required this.bodyRegions,
    required this.estimatedIntensity,
    required this.exercises,
    this.safetyAdvisory,
  });

  final int dayIndex;
  final String dayName;
  final String title;
  final bool isRestDay;
  final int plannedMinutes;
  final List<String> mainObjectives;
  final List<String> bodyRegions;
  final String estimatedIntensity;
  final List<PlannedExercise> exercises;
  final String? safetyAdvisory;

  Map<String, dynamic> toJson() => {
        'dayIndex': dayIndex,
        'dayName': dayName,
        'title': title,
        'isRestDay': isRestDay,
        'plannedMinutes': plannedMinutes,
        'mainObjectives': mainObjectives,
        'bodyRegions': bodyRegions,
        'estimatedIntensity': estimatedIntensity,
        'exercises': exercises.map((e) => e.toJson()).toList(),
        'safetyAdvisory': safetyAdvisory,
      };

  static WorkoutDay fromJson(
    Map<String, dynamic> json,
    Map<String, Exercise> byId,
  ) {
    final exList = <PlannedExercise>[];
    for (final raw in (json['exercises'] as List)) {
      final m = raw as Map<String, dynamic>;
      final ex = byId[m['exerciseId'] as String];
      if (ex != null) {
        exList.add(
          PlannedExercise(
            exercise: ex,
            orderIndex: (m['orderIndex'] as num).toInt(),
            sets: (m['sets'] as num).toInt(),
            repetitions: (m['repetitions'] as num?)?.toInt(),
            durationSeconds: (m['durationSeconds'] as num).toInt(),
            restSeconds: (m['restSeconds'] as num).toInt(),
            cautionNote: m['cautionNote'] as String?,
          ),
        );
      }
    }
    return WorkoutDay(
      dayIndex: (json['dayIndex'] as num).toInt(),
      dayName: json['dayName'] as String,
      title: json['title'] as String,
      isRestDay: json['isRestDay'] as bool,
      plannedMinutes: (json['plannedMinutes'] as num).toInt(),
      mainObjectives: List<String>.from(json['mainObjectives'] as List),
      bodyRegions: List<String>.from(json['bodyRegions'] as List),
      estimatedIntensity: json['estimatedIntensity'] as String,
      exercises: exList,
      safetyAdvisory: json['safetyAdvisory'] as String?,
    );
  }
}

class WeeklyPlan {
  const WeeklyPlan({
    required this.generatedAtIso,
    required this.days,
    required this.safetyBanner,
    required this.flaggedExerciseNames,
  });

  final String generatedAtIso;
  final List<WorkoutDay> days;
  final String? safetyBanner;
  final List<String> flaggedExerciseNames;

  int get activeDaysCount => days.where((d) => !d.isRestDay).length;

  WorkoutDay dayForWeekday(int weekday) {
    return days.firstWhere(
      (d) => d.dayIndex == weekday,
      orElse: () => days.first,
    );
  }

  Map<String, dynamic> toDbMap() => {
        'id': 1,
        'generated_at_iso': generatedAtIso,
        'days_json': jsonEncode(days.map((d) => d.toJson()).toList()),
        'safety_banner': safetyBanner,
        'flagged_json': jsonEncode(flaggedExerciseNames),
      };

  factory WeeklyPlan.fromDbMap(
    Map<String, dynamic> map,
    Map<String, Exercise> byId,
  ) {
    final daysList = (jsonDecode(map['days_json'] as String) as List)
        .map((e) => WorkoutDay.fromJson(e as Map<String, dynamic>, byId))
        .toList();
    return WeeklyPlan(
      generatedAtIso: map['generated_at_iso'] as String,
      days: daysList,
      safetyBanner: map['safety_banner'] as String?,
      flaggedExerciseNames: List<String>.from(
        jsonDecode(map['flagged_json'] as String? ?? '[]') as List,
      ),
    );
  }
}
