import 'dart:convert';

import 'package:drift/drift.dart';

import '../../../core/constants/glp_medications.dart';
import '../../../data/database/app_database.dart';

typedef _Row = Map<String, dynamic>;

/// Fully materialize and validate the snapshot before a replacement transaction.
/// A missing section is not an empty table. Never infer a dose or a timestamp.
class GlpBackup {
  final List<GlpInjectionsCompanion> injections;
  final List<SymptomLogsCompanion> symptoms;
  final List<BodyMetricsCompanion> metrics;
  final List<MealsCompanion> meals;
  final List<WaterIntakeCompanion> water;

  GlpBackup._(
    this.injections,
    this.symptoms,
    this.metrics,
    this.meals,
    this.water,
  );

  int get count =>
      injections.length +
      symptoms.length +
      metrics.length +
      meals.length +
      water.length;

  factory GlpBackup.parse(String input) {
    final data = jsonDecode(input);
    if (data is! _Row || data['version'] is! int || data['version'] != 2) {
      throw const FormatException('Unsupported backup');
    }
    data.date('exportedAt');
    List<T> rows<T>(String key, T Function(_Row) parse) {
      final list = data[key];
      if (list is! List) throw FormatException(key);
      return List.unmodifiable(
        list.map((item) {
          if (item is! _Row) throw FormatException(key);
          return parse(item);
        }),
      );
    }

    final backup = GlpBackup._(
      rows('injections', (e) {
        final id = e.text('medicationId');
        final med = GlpMedication.byId(id);
        final site = e.text('site');
        final time = e.date('injectedAt');
        if (med.id != id ||
            !InjectionSite.values.any((s) => s.key == site) ||
            med.isOral != (site == InjectionSite.oral.key) ||
            time.isAfter(DateTime.now().add(const Duration(hours: 24)))) {
          throw const FormatException('Invalid injection');
        }
        return GlpInjectionsCompanion(
          medicationId: Value(id),
          brandLabel: Value(e.text('brandLabel', allowEmpty: true)),
          doseMg: Value(e.number('doseMg', positive: true)),
          site: Value(site),
          injectedAt: Value(time),
          painLevel: Value(
            e.nullField('painLevel') ? null : e.integer('painLevel', max: 3),
          ),
          notes: Value(e.text('notes', allowEmpty: true)),
        );
      }),
      rows(
        'symptoms',
        (s) => SymptomLogsCompanion(
          loggedAt: Value(s.date('loggedAt')),
          nausea: Value(s.integer('nausea', max: 3)),
          fatigue: Value(s.integer('fatigue', max: 3)),
          constipation: Value(s.integer('constipation', max: 3)),
          reflux: Value(s.integer('reflux', max: 3)),
          headache: Value(s.integer('headache', max: 3)),
          foodNoise: Value(s.integer('foodNoise', max: 5)),
          appetite: Value(s.integer('appetite', max: 5)),
          notes: Value(s.text('notes', allowEmpty: true)),
        ),
      ),
      rows('metrics', (m) {
        if (m['weight'] == null && m['height'] == null && m['bmi'] == null) {
          throw const FormatException('Empty metric');
        }
        return BodyMetricsCompanion(
          weight: Value(m.metric('weight')),
          height: Value(m.metric('height')),
          bmi: Value(m.metric('bmi')),
          date: Value(m.date('date')),
        );
      }),
      rows('meals', (m) {
        final type = m.text('mealType');
        if (!const {'breakfast', 'lunch', 'dinner', 'snack'}.contains(type)) {
          throw const FormatException('Invalid meal type');
        }
        return MealsCompanion(
          name: Value(m.text('name')),
          calories: Value(m.integer('calories')),
          protein: Value(m.number('protein')),
          fiber: Value(m.number('fiber')),
          carbs: Value(m.number('carbs')),
          fat: Value(m.number('fat')),
          mealType: Value(type),
          dateTime_: Value(m.date('dateTime')),
        );
      }),
      rows(
        'water',
        (w) => WaterIntakeCompanion(
          amountMl: Value(w.integer('amountMl', min: 1)),
          date: Value(w.date('date')),
        ),
      ),
    );
    if (backup.count == 0) throw const FormatException('Empty backup');
    return backup;
  }
}

extension on _Row {
  bool nullField(String key) {
    if (!containsKey(key)) throw FormatException(key);
    return this[key] == null;
  }

  String text(String key, {bool allowEmpty = false}) {
    final v = this[key];
    if (v is! String || (!allowEmpty && v.trim().isEmpty)) {
      throw FormatException(key);
    }
    return v;
  }

  int integer(String key, {int min = 0, int? max}) {
    final v = this[key];
    if (v is! int || v < min || (max != null && v > max)) {
      throw FormatException(key);
    }
    return v;
  }

  double number(String key, {bool positive = false}) {
    final v = this[key];
    if (v is! num || !v.isFinite || v < 0 || (positive && v == 0)) {
      throw FormatException(key);
    }
    return v.toDouble();
  }

  double? metric(String key) => nullField(key) ? null : number(key);
  DateTime date(String key) {
    final raw = text(key);
    final parsed = DateTime.tryParse(raw);
    // v2 uses toIso8601String. Reject dates normalized by Dart (e.g. Feb 31).
    if (parsed == null || parsed.toIso8601String() != raw) {
      throw FormatException(key);
    }
    return parsed.toLocal();
  }
}
