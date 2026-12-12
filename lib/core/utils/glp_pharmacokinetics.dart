import 'dart:math' as math;

import '../constants/glp_medications.dart';

/// Immutable projection of an injection log used by the pharmacokinetic engine.
class ShotRecord {
  final int id;
  final String medicationId;
  final double doseMg;
  final InjectionSite site;
  final DateTime injectedAt;
  final String notes;

  const ShotRecord({
    required this.id,
    required this.medicationId,
    required this.doseMg,
    required this.site,
    required this.injectedAt,
    this.notes = '',
  });
}

class LevelPoint {
  final DateTime time;

  /// Level as % of the latest dose cycle's peak (see [GlpPharmacokinetics.levelPercentAt]).
  final double percent;

  const LevelPoint({required this.time, required this.percent});
}

enum GlpCyclePhase {
  noShots,
  absorption,
  peakWindow,
  steadyRelease,
  trough,
  shotDue,
}

/// Pure, deterministic pharmacokinetic estimator for GLP-1 medications.
///
/// Uses a one-compartment first-order absorption/elimination model (Bateman
/// function) normalized so that a single dose peaks at `doseMg`. Multiple
/// doses superpose linearly to illustrate week-over-week accumulation.
///
/// Educational wellness estimate only — not a clinical blood concentration test.
class GlpPharmacokinetics {
  GlpPharmacokinetics._();

  /// Single-dose contribution in mg-equivalent at [elapsedHours] post-dose.
  static double singleDoseContribution({
    required double doseMg,
    required String medicationId,
    required double elapsedHours,
  }) {
    if (doseMg <= 0 || elapsedHours < 0) return 0.0;
    final med = GlpMedication.byId(medicationId);
    final ke = math.ln2 / med.halfLifeHours;
    final ka = med.absorptionRatePerHour;

    // Ignore negligible tail beyond 10 half-lives to keep loops fast.
    if (elapsedHours > med.halfLifeHours * 10) return 0.0;

    if ((ka - ke).abs() < 1e-6) {
      final tMax = 1.0 / ke;
      final peak = tMax * math.exp(-1.0);
      final raw = elapsedHours * math.exp(-ke * elapsedHours);
      return peak > 0 ? doseMg * (raw / peak) : 0.0;
    }

    final tMax = math.log(ka / ke) / (ka - ke);
    final peakFactor = math.exp(-ke * tMax) - math.exp(-ka * tMax);
    if (peakFactor <= 0) return 0.0;

    final raw = math.exp(-ke * elapsedHours) - math.exp(-ka * elapsedHours);
    if (raw <= 0) return 0.0;
    return doseMg * (raw / peakFactor);
  }

  /// Total estimated active medication level (mg-equivalent) at [at] from all
  /// recorded [shots].
  static double estimateLevelAt(List<ShotRecord> shots, DateTime at) {
    var total = 0.0;
    for (final shot in shots) {
      if (shot.injectedAt.isAfter(at)) continue;
      final elapsedHours = at.difference(shot.injectedAt).inMinutes / 60.0;
      total += singleDoseContribution(
        doseMg: shot.doseMg,
        medicationId: shot.medicationId,
        elapsedHours: elapsedHours,
      );
    }
    return total;
  }

  /// Maximum of the combined curve after the last entry, at the same
  /// minute resolution as estimateLevelAt. Earlier entries can move the peak.
  static double latestCyclePeak(List<ShotRecord> shots) {
    if (shots.isEmpty) return 0;
    final start = shots
        .map((s) => s.injectedAt)
        .reduce((a, b) => a.isAfter(b) ? a : b);
    final active = <ShotRecord>[];
    final cuts = <int>{};
    var end = 0;
    for (final shot in shots) {
      final age = start.difference(shot.injectedAt).inMinutes;
      final med = GlpMedication.byId(shot.medicationId);
      final cutoff = (med.halfLifeHours * 600).floor() - age;
      if (cutoff < 0) continue;
      active.add(shot);
      cuts.add(cutoff);
      final ke = math.ln2 / med.halfLifeHours;
      final ka = med.absorptionRatePerHour;
      final hours = (ka - ke).abs() < 1e-6
          ? 1 / ke
          : math.log(ka / ke) / (ka - ke);
      end = math.max(end, (hours * 60).ceil() - age);
    }
    // Beyond the last individual maximum every component is falling.
    // All supported absorption rates exceed all elimination rates. Between
    // tail cutoffs the sum therefore changes from rising to falling at most once.
    double level(int minute) =>
        estimateLevelAt(active, start.add(Duration(minutes: minute)));
    final bounds = cuts.where((m) => m < end).toList()
      ..add(end)
      ..sort();
    var best = 0.0;
    var low = 0;
    for (final bound in bounds) {
      var high = bound;
      while (low < high) {
        final mid = (low + high) ~/ 2;
        if (level(mid) < level(mid + 1)) {
          low = mid + 1;
        } else {
          high = mid;
        }
      }
      best = math.max(best, level(low));
      low = bound + 1;
    }
    return best;
  }

  /// Level at [at] as % of [latestCyclePeak]. Earlier cycles at a higher
  /// dose can read above 100.
  static double levelPercentAt(List<ShotRecord> shots, DateTime at) =>
      _toPercent(estimateLevelAt(shots, at), latestCyclePeak(shots));

  static double _toPercent(double level, double peak) =>
      peak > 0 ? level / peak * 100.0 : 0.0;

  /// Generates [points] evenly spaced curve samples between [start] and [end].
  static List<LevelPoint> generateCurve(
    List<ShotRecord> shots, {
    required DateTime start,
    required DateTime end,
    int points = 56,
  }) {
    final peak = latestCyclePeak(shots);
    LevelPoint at(DateTime time) => LevelPoint(
      time: time,
      percent: _toPercent(estimateLevelAt(shots, time), peak),
    );
    if (points < 2 || !end.isAfter(start)) return [at(start)];
    final totalMinutes = end.difference(start).inMinutes;
    final stepMinutes = totalMinutes / (points - 1);
    return List<LevelPoint>.generate(
      points,
      (i) => at(start.add(Duration(minutes: (stepMinutes * i).round()))),
    );
  }

  /// Computes the next scheduled shot timestamp.
  static DateTime nextShotTime({
    required ShotRecord? lastShot,
    required int intervalDays,
    required int preferredWeekday,
    required int reminderHour,
    required int reminderMinute,
    required DateTime now,
  }) {
    final safeInterval = intervalDays.clamp(1, 30);
    if (lastShot != null) {
      final base = lastShot.injectedAt;
      return DateTime(
        base.year,
        base.month,
        base.day + safeInterval,
        reminderHour,
        reminderMinute,
      );
    }

    // No shots yet: next occurrence of preferredWeekday at reminder time.
    final todayTarget = DateTime(
      now.year,
      now.month,
      now.day,
      reminderHour,
      reminderMinute,
    );
    if (safeInterval == 1) {
      return todayTarget.isAfter(now)
          ? todayTarget
          : DateTime(
              now.year,
              now.month,
              now.day + 1,
              reminderHour,
              reminderMinute,
            );
    }
    var daysUntil = (preferredWeekday - now.weekday) % 7;
    if (daysUntil == 0 && !todayTarget.isAfter(now)) {
      daysUntil = 7;
    }
    return DateTime(
      now.year,
      now.month,
      now.day + daysUntil,
      reminderHour,
      reminderMinute,
    );
  }

  /// Classifies where the user currently is in their dosing cycle.
  static GlpCyclePhase cyclePhase({
    required ShotRecord? lastShot,
    required int intervalDays,
    required DateTime now,
  }) {
    if (lastShot == null) return GlpCyclePhase.noShots;
    final elapsedHours = now.difference(lastShot.injectedAt).inMinutes / 60.0;
    final totalHours = intervalDays.clamp(1, 30) * 24.0;
    if (elapsedHours < 0) return GlpCyclePhase.absorption;
    if (elapsedHours >= totalHours) return GlpCyclePhase.shotDue;

    final progress = elapsedHours / totalHours;
    if (progress < 0.14) return GlpCyclePhase.absorption;
    if (progress < 0.43) return GlpCyclePhase.peakWindow;
    if (progress < 0.78) return GlpCyclePhase.steadyRelease;
    return GlpCyclePhase.trough;
  }

  /// Picks the next subcutaneous site in rotation, prioritizing least-recently
  /// used sites and never repeating the most recent injection site.
  static InjectionSite recommendNextSite(
    List<ShotRecord> shots, {
    required bool isOral,
  }) {
    if (isOral) return InjectionSite.oral;
    const sites = InjectionSite.subcutaneousSites;
    if (shots.isEmpty) return sites.first;

    final sorted = [...shots]
      ..sort((a, b) => b.injectedAt.compareTo(a.injectedAt));
    final lastSite = sorted.first.site;

    // Record most recent timestamp for each site.
    final lastUsed = <InjectionSite, DateTime>{};
    for (final shot in sorted) {
      if (shot.site == InjectionSite.oral) continue;
      lastUsed.putIfAbsent(shot.site, () => shot.injectedAt);
    }

    // Prefer a site never used yet, starting after lastSite in rotation order.
    final lastIndex = sites.indexOf(lastSite);
    final ordered = <InjectionSite>[
      for (var i = 1; i <= sites.length; i++)
        sites[(lastIndex + i) % sites.length],
    ];

    for (final candidate in ordered) {
      if (!lastUsed.containsKey(candidate)) {
        return candidate;
      }
    }

    // All 6 sites used: pick the oldest-used site that isn't lastSite.
    InjectionSite oldest = ordered.first;
    DateTime oldestTime = lastUsed[oldest]!;
    for (final candidate in ordered) {
      if (candidate == lastSite) continue;
      final t = lastUsed[candidate]!;
      if (t.isBefore(oldestTime)) {
        oldest = candidate;
        oldestTime = t;
      }
    }
    return oldest;
  }

  /// Evidence-based starting daily protein target (g) for lean-mass support
  /// during GLP-1 therapy (~1.2 g per kg of body weight, clamped to 65-160 g).
  static int recommendedDailyProteinGrams(double? weightKg) {
    if (weightKg == null || weightKg <= 0) return 100;
    return (weightKg * 1.2).round().clamp(65, 160);
  }

  /// Suggested daily water goal (ml) based on weight (~33 ml/kg, clamped).
  static int recommendedDailyWaterMl(double? weightKg) {
    if (weightKg == null || weightKg <= 0) return 2500;
    final raw = (weightKg * 33).round();
    final rounded = ((raw + 50) ~/ 100) * 100;
    return rounded.clamp(2000, 3800);
  }
}
