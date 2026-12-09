import 'package:fasting_app/core/constants/glp_medications.dart';
import 'package:fasting_app/core/utils/glp_pharmacokinetics.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('GlpPharmacokinetics', () {
    test('single dose starts at 0, peaks near doseMg, and decays over half-life', () {
      final atZero = GlpPharmacokinetics.singleDoseContribution(
        doseMg: 1.0,
        medicationId: GlpMedication.semaglutide.id,
        elapsedHours: 0,
      );
      expect(atZero, closeTo(0.0, 0.001));

      // Peak should reach ~1.0 mg around Tmax (~48h)
      double maxVal = 0;
      for (var h = 1.0; h <= 100.0; h += 1.0) {
        final v = GlpPharmacokinetics.singleDoseContribution(
          doseMg: 1.0,
          medicationId: GlpMedication.semaglutide.id,
          elapsedHours: h,
        );
        if (v > maxVal) maxVal = v;
      }
      expect(maxVal, closeTo(1.0, 0.02));

      // After 7 days (168h) past peak, level should be ~half of peak
      final at7Days = GlpPharmacokinetics.singleDoseContribution(
        doseMg: 1.0,
        medicationId: GlpMedication.semaglutide.id,
        elapsedHours: 48.0 + 168.0,
      );
      expect(at7Days, inInclusiveRange(0.45, 0.60));
    });

    test('weekly stacking accumulates above a single dose peak', () {
      final base = DateTime(2026, 12, 1, 9, 0);
      final shots = [
        for (var week = 0; week < 4; week++)
          ShotRecord(
            id: week + 1,
            medicationId: GlpMedication.tirzepatide.id,
            doseMg: 5.0,
            site: InjectionSite.abdomenLeft,
            injectedAt: base.add(Duration(days: week * 7)),
          ),
      ];

      final afterWeek1Peak = GlpPharmacokinetics.estimateLevelAt(
        [shots.first],
        base.add(const Duration(hours: 36)),
      );
      final afterWeek4Peak = GlpPharmacokinetics.estimateLevelAt(
        shots,
        base.add(const Duration(days: 21, hours: 36)),
      );

      expect(afterWeek4Peak, greaterThan(afterWeek1Peak * 1.3));
    });

    test('level percent is 100 at latest shot peak and 0 with no shots', () {
      final base = DateTime(2026, 12, 1, 9, 0);
      final shots = [
        for (var week = 0; week < 3; week++)
          ShotRecord(
            id: week + 1,
            medicationId: GlpMedication.semaglutide.id,
            doseMg: 1.0,
            site: InjectionSite.abdomenLeft,
            injectedAt: base.add(Duration(days: week * 7)),
          ),
      ];
      final peak = GlpPharmacokinetics.latestCyclePeak(shots);
      var maxPercent = 0.0;
      for (var h = 0; h <= 168; h += 2) {
        final p = GlpPharmacokinetics.levelPercentAt(
          shots,
          base.add(Duration(days: 14, hours: h)),
        );
        if (p > maxPercent) maxPercent = p;
      }
      expect(peak, greaterThan(0));
      expect(maxPercent, closeTo(100, 2));
      expect(GlpPharmacokinetics.levelPercentAt(const [], base), 0);
    });

    test('recommendNextSite rotates across all 6 sites and never repeats last', () {
      final t = DateTime(2026, 12, 1, 9, 0);
      expect(
        GlpPharmacokinetics.recommendNextSite(const [], isOral: false),
        InjectionSite.abdomenLeft,
      );
      expect(
        GlpPharmacokinetics.recommendNextSite(const [], isOral: true),
        InjectionSite.oral,
      );

      final used = <ShotRecord>[];
      final picked = <InjectionSite>[];
      for (var i = 0; i < 6; i++) {
        final next = GlpPharmacokinetics.recommendNextSite(used, isOral: false);
        if (picked.isNotEmpty) {
          expect(next, isNot(picked.last));
        }
        picked.add(next);
        used.add(
          ShotRecord(
            id: i + 1,
            medicationId: GlpMedication.semaglutide.id,
            doseMg: 0.5,
            site: next,
            injectedAt: t.add(Duration(days: i * 7)),
          ),
        );
      }
      expect(picked.toSet().length, 6);

      // 7th shot wraps back to oldest site (abdomenLeft), not armRight
      final seventh = GlpPharmacokinetics.recommendNextSite(used, isOral: false);
      expect(seventh, InjectionSite.abdomenLeft);
    });

    test('cyclePhase progresses cleanly across a 7-day cycle', () {
      final shotTime = DateTime(2026, 12, 1, 9, 0);
      final shot = ShotRecord(
        id: 1,
        medicationId: GlpMedication.semaglutide.id,
        doseMg: 0.5,
        site: InjectionSite.abdomenLeft,
        injectedAt: shotTime,
      );

      expect(
        GlpPharmacokinetics.cyclePhase(
          lastShot: null,
          intervalDays: 7,
          now: shotTime,
        ),
        GlpCyclePhase.noShots,
      );
      expect(
        GlpPharmacokinetics.cyclePhase(
          lastShot: shot,
          intervalDays: 7,
          now: shotTime.add(const Duration(hours: 6)),
        ),
        GlpCyclePhase.absorption,
      );
      expect(
        GlpPharmacokinetics.cyclePhase(
          lastShot: shot,
          intervalDays: 7,
          now: shotTime.add(const Duration(days: 2)),
        ),
        GlpCyclePhase.peakWindow,
      );
      expect(
        GlpPharmacokinetics.cyclePhase(
          lastShot: shot,
          intervalDays: 7,
          now: shotTime.add(const Duration(days: 4)),
        ),
        GlpCyclePhase.steadyRelease,
      );
      expect(
        GlpPharmacokinetics.cyclePhase(
          lastShot: shot,
          intervalDays: 7,
          now: shotTime.add(const Duration(days: 6)),
        ),
        GlpCyclePhase.trough,
      );
      expect(
        GlpPharmacokinetics.cyclePhase(
          lastShot: shot,
          intervalDays: 7,
          now: shotTime.add(const Duration(days: 7, hours: 1)),
        ),
        GlpCyclePhase.shotDue,
      );
    });

    test('protein and water recommendations stay within safe bounds', () {
      expect(GlpPharmacokinetics.recommendedDailyProteinGrams(80), 96);
      expect(GlpPharmacokinetics.recommendedDailyProteinGrams(40), 65);
      expect(GlpPharmacokinetics.recommendedDailyProteinGrams(180), 160);
      expect(GlpPharmacokinetics.recommendedDailyWaterMl(80), 2600);
    });
  });
}
