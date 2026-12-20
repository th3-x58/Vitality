import 'dart:convert';
import 'package:flutter/services.dart';
import '../models/exercise.dart';

class ExerciseRepository {
  ExerciseRepository();

  List<Exercise>? _cached;
  Map<String, Exercise>? _byId;

  Future<List<Exercise>> loadAll() async {
    if (_cached != null) return _cached!;
    final raw = await rootBundle.loadString('assets/data/exercises.json');
    final decoded = jsonDecode(raw) as List<dynamic>;

    Map<String, dynamic> i18nMap = {};
    try {
      final i18nRaw =
          await rootBundle.loadString('assets/data/exercises_i18n.json');
      i18nMap = jsonDecode(i18nRaw) as Map<String, dynamic>;
    } catch (_) {}

    final list = decoded.map((e) {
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

    _cached = list;
    _byId = {for (final ex in list) ex.id: ex};
    return list;
  }

  Future<Map<String, Exercise>> loadMapById() async {
    if (_byId != null) return _byId!;
    await loadAll();
    return _byId!;
  }

  void seedForTests(List<Exercise> exercises) {
    _cached = exercises;
    _byId = {for (final ex in exercises) ex.id: ex};
  }
}
