import 'dart:convert';

enum ActivityLevel {
  sedentary('Sedentary', 'Mostly seated daily routine'),
  lightlyActive('Lightly active', 'Light walking or chores 1–3 days/wk'),
  moderatelyActive('Moderately active', 'Regular movement 3–5 days/wk'),
  veryActive('Very active', 'Consistent daily training or active job');

  const ActivityLevel(this.label, this.description);
  final String label;
  final String description;
}

enum IntensityLevel {
  beginner(
    'BEGINNER',
    'Gentle exercises, lower repetitions, longer recovery, focus on correct movement.',
  ),
  moderate(
    'MODERATE',
    'Balanced strength & cardio, progressive repetitions, moderate duration.',
  ),
  advanced(
    'ADVANCED',
    'Higher training demands, progressive resistance, and challenging variations.',
  );

  const IntensityLevel(this.title, this.description);
  final String title;
  final String description;
}

class PhysicalLimitation {
  const PhysicalLimitation({
    required this.region,
    required this.issueType,
    required this.duration,
    this.notes = '',
  });

  final String region;
  final String issueType; // Injury | Joint stiffness | Discomfort | Mobility restriction
  final String duration; // < 1 month | 1–6 months | 6–12 months | 1–3 years | 3+ years
  final String notes;

  Map<String, dynamic> toJson() => {
        'region': region,
        'issueType': issueType,
        'duration': duration,
        'notes': notes,
      };

  factory PhysicalLimitation.fromJson(Map<String, dynamic> json) =>
      PhysicalLimitation(
        region: json['region'] as String,
        issueType: json['issueType'] as String? ?? 'Discomfort',
        duration: json['duration'] as String? ?? '1–6 months',
        notes: json['notes'] as String? ?? '',
      );
}

class UserProfile {
  const UserProfile({
    this.name = '',
    required this.age,
    required this.gender,
    required this.heightCm,
    required this.weightKg,
    required this.activityLevel,
    required this.limitations,
    this.previousExperience = 'Some experience',
    this.avoidExercisesText = '',
    this.professionalClearanceNotes = '',
    required this.fitnessGoals,
    required this.intensity,
    required this.daysPerWeek,
    required this.preferredDurationMinutes,
    required this.preferredLocation,
    required this.availableEquipment,
    required this.onboardingCompleted,
  });

  final String name;
  final int age;
  final String gender;
  final double heightCm;
  final double weightKg;
  final ActivityLevel activityLevel;
  final List<PhysicalLimitation> limitations;
  final String previousExperience;
  final String avoidExercisesText;
  final String professionalClearanceNotes;
  final List<String> fitnessGoals;
  final IntensityLevel intensity;
  final int daysPerWeek;
  final int preferredDurationMinutes;
  final String preferredLocation; // Home | Gym | Outdoors
  final List<String> availableEquipment;
  final bool onboardingCompleted;

  double? get bmi {
    if (heightCm <= 0 || weightKg <= 0) return null;
    final hMeters = heightCm / 100.0;
    return weightKg / (hMeters * hMeters);
  }

  String get bmiReferenceLabel {
    final v = bmi;
    if (v == null) return 'Not available';
    if (v < 18.5) return 'Below 18.5 (reference range)';
    if (v < 25.0) return '18.5–24.9 (reference range)';
    if (v < 30.0) return '25.0–29.9 (reference range)';
    return '30.0+ (reference range)';
  }

  bool get hasAnyLimitation => limitations.isNotEmpty;

  bool get hasChronicLimitation => limitations.any(
        (l) =>
            l.duration.contains('year') ||
            l.duration.contains('6–12') ||
            l.issueType == 'Injury',
      );

  Set<String> get affectedRegions =>
      limitations.map((e) => e.region).toSet();

  UserProfile copyWith({
    String? name,
    int? age,
    String? gender,
    double? heightCm,
    double? weightKg,
    ActivityLevel? activityLevel,
    List<PhysicalLimitation>? limitations,
    String? previousExperience,
    String? avoidExercisesText,
    String? professionalClearanceNotes,
    List<String>? fitnessGoals,
    IntensityLevel? intensity,
    int? daysPerWeek,
    int? preferredDurationMinutes,
    String? preferredLocation,
    List<String>? availableEquipment,
    bool? onboardingCompleted,
  }) {
    return UserProfile(
      name: name ?? this.name,
      age: age ?? this.age,
      gender: gender ?? this.gender,
      heightCm: heightCm ?? this.heightCm,
      weightKg: weightKg ?? this.weightKg,
      activityLevel: activityLevel ?? this.activityLevel,
      limitations: limitations ?? this.limitations,
      previousExperience: previousExperience ?? this.previousExperience,
      avoidExercisesText: avoidExercisesText ?? this.avoidExercisesText,
      professionalClearanceNotes:
          professionalClearanceNotes ?? this.professionalClearanceNotes,
      fitnessGoals: fitnessGoals ?? this.fitnessGoals,
      intensity: intensity ?? this.intensity,
      daysPerWeek: daysPerWeek ?? this.daysPerWeek,
      preferredDurationMinutes:
          preferredDurationMinutes ?? this.preferredDurationMinutes,
      preferredLocation: preferredLocation ?? this.preferredLocation,
      availableEquipment: availableEquipment ?? this.availableEquipment,
      onboardingCompleted: onboardingCompleted ?? this.onboardingCompleted,
    );
  }

  Map<String, dynamic> toDbMap() => {
        'id': 1,
        'name': name,
        'age': age,
        'gender': gender,
        'height_cm': heightCm,
        'weight_kg': weightKg,
        'activity_level': activityLevel.name,
        'limitations_json':
            jsonEncode(limitations.map((e) => e.toJson()).toList()),
        'previous_experience': previousExperience,
        'avoid_exercises_text': avoidExercisesText,
        'professional_clearance_notes': professionalClearanceNotes,
        'fitness_goals_json': jsonEncode(fitnessGoals),
        'intensity': intensity.name,
        'days_per_week': daysPerWeek,
        'preferred_duration_minutes': preferredDurationMinutes,
        'preferred_location': preferredLocation,
        'available_equipment_json': jsonEncode(availableEquipment),
        'onboarding_completed': onboardingCompleted ? 1 : 0,
      };

  factory UserProfile.fromDbMap(Map<String, dynamic> map) {
    final limList = (jsonDecode(map['limitations_json'] as String? ?? '[]')
            as List)
        .map((e) => PhysicalLimitation.fromJson(e as Map<String, dynamic>))
        .toList();
    return UserProfile(
      name: map['name'] as String? ?? '',
      age: (map['age'] as num).toInt(),
      gender: map['gender'] as String? ?? 'Prefer not to say',
      heightCm: (map['height_cm'] as num).toDouble(),
      weightKg: (map['weight_kg'] as num).toDouble(),
      activityLevel: ActivityLevel.values.firstWhere(
        (e) => e.name == map['activity_level'],
        orElse: () => ActivityLevel.lightlyActive,
      ),
      limitations: limList,
      previousExperience:
          map['previous_experience'] as String? ?? 'Some experience',
      avoidExercisesText: map['avoid_exercises_text'] as String? ?? '',
      professionalClearanceNotes:
          map['professional_clearance_notes'] as String? ?? '',
      fitnessGoals: List<String>.from(
        jsonDecode(map['fitness_goals_json'] as String? ?? '[]') as List,
      ),
      intensity: IntensityLevel.values.firstWhere(
        (e) => e.name == map['intensity'],
        orElse: () => IntensityLevel.moderate,
      ),
      daysPerWeek: (map['days_per_week'] as num).toInt(),
      preferredDurationMinutes:
          (map['preferred_duration_minutes'] as num).toInt(),
      preferredLocation: map['preferred_location'] as String? ?? 'Home',
      availableEquipment: List<String>.from(
        jsonDecode(map['available_equipment_json'] as String? ?? '[]') as List,
      ),
      onboardingCompleted: (map['onboarding_completed'] as num) == 1,
    );
  }

  static const List<String> allBodyRegions = [
    'Neck',
    'Shoulders',
    'Arms',
    'Elbows',
    'Wrists',
    'Upper back',
    'Lower back',
    'Hips',
    'Knees',
    'Ankles',
    'Other',
  ];

  static const List<String> allFitnessGoals = [
    'Strength and muscle preservation',
    'Core strength and stability',
    'Cardiovascular fitness and stamina',
    'Flexibility',
    'Joint mobility',
    'Balance and coordination',
    'General fitness and longevity',
    'Weight management',
    'Athletic performance',
    'Rehabilitation-oriented movement (only under appropriate professional guidance)',
  ];

  static const List<String> allEquipmentOptions = [
    'Bodyweight only',
    'Walking',
    'Running',
    'Sturdy chair',
    'Exercise mat',
    'Resistance bands',
    'Light dumbbells',
    'Stationary bike',
  ];
}

class WeightLogEntry {
  const WeightLogEntry({
    this.id,
    required this.dateIso,
    required this.weightKg,
  });

  final int? id;
  final String dateIso; // yyyy-MM-dd
  final double weightKg;

  Map<String, dynamic> toDbMap() => {
        if (id != null) 'id': id,
        'date_iso': dateIso,
        'weight_kg': weightKg,
      };

  factory WeightLogEntry.fromDbMap(Map<String, dynamic> map) => WeightLogEntry(
        id: (map['id'] as num?)?.toInt(),
        dateIso: map['date_iso'] as String,
        weightKg: (map['weight_kg'] as num).toDouble(),
      );
}
