class Exercise {
  const Exercise({
    required this.id,
    required this.name,
    required this.category,
    required this.difficulty,
    required this.requiredEquipment,
    required this.primaryMuscles,
    required this.secondaryMuscles,
    required this.bodyRegions,
    required this.anatomyPrimary,
    required this.anatomySecondary,
    this.pose = 'marching',
    this.translations = const {},
    required this.benefits,
    required this.startingPosition,
    required this.executionInstructions,
    required this.breathingInstructions,
    required this.sets,
    required this.repetitions,
    required this.durationSeconds,
    required this.isTimeBased,
    required this.restSeconds,
    required this.commonMistakes,
    required this.safetyPrecautions,
    required this.easierVariation,
    required this.harderVariation,
    required this.illustrationAsset,
    required this.contraindications,
    required this.contraindicationNotes,
    required this.goalTags,
    required this.locations,
    required this.metValue,
  });

  final String id;
  final String name;
  final String category;
  final String difficulty; // beginner | moderate | advanced
  final List<String> requiredEquipment;
  final List<String> primaryMuscles;
  final List<String> secondaryMuscles;
  final List<String> bodyRegions;
  final List<String> anatomyPrimary;
  final List<String> anatomySecondary;
  final String pose;
  final Map<String, Map<String, dynamic>> translations;
  final List<String> benefits;

  Exercise localized(String langCode) {
    if (langCode == 'en') return this;
    final t = translations[langCode];
    if (t == null) return this;
    return Exercise(
      id: id,
      name: (t['name'] as String?) ?? name,
      category: category,
      difficulty: difficulty,
      requiredEquipment: requiredEquipment,
      primaryMuscles: t['primaryMuscles'] != null
          ? List<String>.from(t['primaryMuscles'] as List)
          : primaryMuscles,
      secondaryMuscles: secondaryMuscles,
      bodyRegions: t['bodyRegions'] != null
          ? List<String>.from(t['bodyRegions'] as List)
          : bodyRegions,
      anatomyPrimary: anatomyPrimary,
      anatomySecondary: anatomySecondary,
      pose: pose,
      translations: translations,
      benefits: t['benefits'] != null
          ? List<String>.from(t['benefits'] as List)
          : benefits,
      startingPosition:
          (t['startingPosition'] as String?) ?? startingPosition,
      executionInstructions: t['executionInstructions'] != null
          ? List<String>.from(t['executionInstructions'] as List)
          : executionInstructions,
      breathingInstructions:
          (t['breathingInstructions'] as String?) ?? breathingInstructions,
      sets: sets,
      repetitions: repetitions,
      durationSeconds: durationSeconds,
      isTimeBased: isTimeBased,
      restSeconds: restSeconds,
      commonMistakes: t['commonMistakes'] != null
          ? List<String>.from(t['commonMistakes'] as List)
          : commonMistakes,
      safetyPrecautions: t['safetyPrecautions'] != null
          ? List<String>.from(t['safetyPrecautions'] as List)
          : safetyPrecautions,
      easierVariation: (t['easierVariation'] as String?) ?? easierVariation,
      harderVariation: (t['harderVariation'] as String?) ?? harderVariation,
      illustrationAsset: illustrationAsset,
      contraindications: contraindications,
      contraindicationNotes: contraindicationNotes,
      goalTags: goalTags,
      locations: locations,
      metValue: metValue,
    );
  }

  Exercise withTranslations(Map<String, Map<String, dynamic>> i18n) {
    return Exercise(
      id: id,
      name: name,
      category: category,
      difficulty: difficulty,
      requiredEquipment: requiredEquipment,
      primaryMuscles: primaryMuscles,
      secondaryMuscles: secondaryMuscles,
      bodyRegions: bodyRegions,
      anatomyPrimary: anatomyPrimary,
      anatomySecondary: anatomySecondary,
      pose: pose,
      translations: i18n,
      benefits: benefits,
      startingPosition: startingPosition,
      executionInstructions: executionInstructions,
      breathingInstructions: breathingInstructions,
      sets: sets,
      repetitions: repetitions,
      durationSeconds: durationSeconds,
      isTimeBased: isTimeBased,
      restSeconds: restSeconds,
      commonMistakes: commonMistakes,
      safetyPrecautions: safetyPrecautions,
      easierVariation: easierVariation,
      harderVariation: harderVariation,
      illustrationAsset: illustrationAsset,
      contraindications: contraindications,
      contraindicationNotes: contraindicationNotes,
      goalTags: goalTags,
      locations: locations,
      metValue: metValue,
    );
  }
  final String startingPosition;
  final List<String> executionInstructions;
  final String breathingInstructions;
  final int sets;
  final int? repetitions;
  final int durationSeconds;
  final bool isTimeBased;
  final int restSeconds;
  final List<String> commonMistakes;
  final List<String> safetyPrecautions;
  final String easierVariation;
  final String harderVariation;
  final String illustrationAsset;
  final List<String> contraindications;
  final String contraindicationNotes;
  final List<String> goalTags;
  final List<String> locations;
  final double metValue;

  factory Exercise.fromJson(Map<String, dynamic> json) {
    return Exercise(
      id: json['id'] as String,
      name: json['name'] as String,
      category: json['category'] as String,
      difficulty: json['difficulty'] as String,
      requiredEquipment: List<String>.from(json['requiredEquipment'] as List),
      primaryMuscles: List<String>.from(json['primaryMuscles'] as List),
      secondaryMuscles: List<String>.from(json['secondaryMuscles'] as List),
      bodyRegions: List<String>.from(json['bodyRegions'] as List),
      anatomyPrimary: List<String>.from(json['anatomyPrimary'] as List),
      anatomySecondary: List<String>.from(json['anatomySecondary'] as List),
      pose: json['pose'] as String? ?? 'marching',
      benefits: List<String>.from(json['benefits'] as List),
      startingPosition: json['startingPosition'] as String,
      executionInstructions:
          List<String>.from(json['executionInstructions'] as List),
      breathingInstructions: json['breathingInstructions'] as String,
      sets: (json['sets'] as num).toInt(),
      repetitions: (json['repetitions'] as num?)?.toInt(),
      durationSeconds: (json['durationSeconds'] as num).toInt(),
      isTimeBased: json['isTimeBased'] as bool,
      restSeconds: (json['restSeconds'] as num).toInt(),
      commonMistakes: List<String>.from(json['commonMistakes'] as List),
      safetyPrecautions: List<String>.from(json['safetyPrecautions'] as List),
      easierVariation: json['easierVariation'] as String,
      harderVariation: json['harderVariation'] as String,
      illustrationAsset: json['illustrationAsset'] as String,
      contraindications: List<String>.from(json['contraindications'] as List),
      contraindicationNotes: json['contraindicationNotes'] as String,
      goalTags: List<String>.from(json['goalTags'] as List),
      locations: List<String>.from(json['locations'] as List),
      metValue: (json['metValue'] as num).toDouble(),
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'category': category,
        'difficulty': difficulty,
        'requiredEquipment': requiredEquipment,
        'primaryMuscles': primaryMuscles,
        'secondaryMuscles': secondaryMuscles,
        'bodyRegions': bodyRegions,
        'anatomyPrimary': anatomyPrimary,
        'anatomySecondary': anatomySecondary,
        'pose': pose,
        'benefits': benefits,
        'startingPosition': startingPosition,
        'executionInstructions': executionInstructions,
        'breathingInstructions': breathingInstructions,
        'sets': sets,
        'repetitions': repetitions,
        'durationSeconds': durationSeconds,
        'isTimeBased': isTimeBased,
        'restSeconds': restSeconds,
        'commonMistakes': commonMistakes,
        'safetyPrecautions': safetyPrecautions,
        'easierVariation': easierVariation,
        'harderVariation': harderVariation,
        'illustrationAsset': illustrationAsset,
        'contraindications': contraindications,
        'contraindicationNotes': contraindicationNotes,
        'goalTags': goalTags,
        'locations': locations,
        'metValue': metValue,
      };
}
