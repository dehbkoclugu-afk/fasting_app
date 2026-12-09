import 'package:flutter/material.dart';

/// Supported GLP-1 medication profiles with published pharmacokinetic
/// parameters for educational active-level estimation.
///
/// Half-life and Tmax values are derived from published FDA prescribing
/// information and peer-reviewed clinical literature. Estimations are for
/// personal tracking only and are not medical measurements.
class GlpMedication {
  final String id;
  final String genericName;
  final String commonBrands;
  final double halfLifeHours;
  final double tMaxHours;
  final double absorptionRatePerHour;
  final int defaultIntervalDays;
  final List<double> presetDosesMg;
  final bool isOral;
  final String sourceReference;
  final Color accentColor;

  const GlpMedication({
    required this.id,
    required this.genericName,
    required this.commonBrands,
    required this.halfLifeHours,
    required this.tMaxHours,
    required this.absorptionRatePerHour,
    required this.defaultIntervalDays,
    required this.presetDosesMg,
    this.isOral = false,
    required this.sourceReference,
    required this.accentColor,
  });

  static const semaglutide = GlpMedication(
    id: 'semaglutide',
    genericName: 'Semaglutide',
    commonBrands: 'Ozempic / Wegovy',
    halfLifeHours: 168.0, // ~7 days (FDA label)
    tMaxHours: 48.0, // 1-3 days
    absorptionRatePerHour: 0.056,
    defaultIntervalDays: 7,
    presetDosesMg: [0.25, 0.5, 1.0, 1.7, 2.0, 2.4],
    sourceReference: 'FDA Semaglutide Prescribing Information (t1/2 ~7 days)',
    accentColor: Color(0xFF0E9484),
  );

  static const tirzepatide = GlpMedication(
    id: 'tirzepatide',
    genericName: 'Tirzepatide',
    commonBrands: 'Mounjaro / Zepbound',
    halfLifeHours: 120.0, // ~5 days (FDA label)
    tMaxHours: 36.0, // 8-72 hours
    absorptionRatePerHour: 0.074,
    defaultIntervalDays: 7,
    presetDosesMg: [2.5, 5.0, 7.5, 10.0, 12.5, 15.0],
    sourceReference: 'FDA Tirzepatide Prescribing Information (t1/2 ~5 days)',
    accentColor: Color(0xFF6E5CE6),
  );

  static const liraglutide = GlpMedication(
    id: 'liraglutide',
    genericName: 'Liraglutide',
    commonBrands: 'Saxenda / Victoza',
    halfLifeHours: 13.0, // ~13 hours (FDA label)
    tMaxHours: 10.0, // 8-12 hours
    absorptionRatePerHour: 0.165,
    defaultIntervalDays: 1,
    presetDosesMg: [0.6, 1.2, 1.8, 2.4, 3.0],
    sourceReference: 'FDA Liraglutide Prescribing Information (t1/2 ~13 hours)',
    accentColor: Color(0xFF2E86DE),
  );

  static const oralSemaglutide = GlpMedication(
    id: 'oral_semaglutide',
    genericName: 'Oral Semaglutide',
    commonBrands: 'Rybelsus',
    halfLifeHours: 168.0, // ~7 days (FDA label)
    tMaxHours: 1.0, // ~1 hour
    absorptionRatePerHour: 3.0,
    defaultIntervalDays: 1,
    presetDosesMg: [3.0, 7.0, 14.0],
    isOral: true,
    sourceReference:
        'FDA Oral Semaglutide Prescribing Information (t1/2 ~7 days)',
    accentColor: Color(0xFF10AC84),
  );

  static const retatrutide = GlpMedication(
    id: 'retatrutide',
    genericName: 'Retatrutide',
    commonBrands: 'Triple Agonist',
    halfLifeHours: 144.0, // ~6 days (NEJM Phase 2)
    tMaxHours: 36.0,
    absorptionRatePerHour: 0.078,
    defaultIntervalDays: 7,
    presetDosesMg: [1.0, 2.0, 4.0, 8.0, 12.0],
    sourceReference: 'NEJM 2023 Phase 2 Pharmacokinetics (t1/2 ~6 days)',
    accentColor: Color(0xFFE57A57),
  );

  static const custom = GlpMedication(
    id: 'custom',
    genericName: 'Custom GLP-1',
    commonBrands: 'Other / Custom',
    halfLifeHours: 144.0,
    tMaxHours: 36.0,
    absorptionRatePerHour: 0.078,
    defaultIntervalDays: 7,
    presetDosesMg: [0.25, 0.5, 1.0, 2.5, 5.0, 7.5],
    sourceReference: 'General weekly GLP-1 estimate (t1/2 ~6 days)',
    accentColor: Color(0xFF5F6C7B),
  );

  static const List<GlpMedication> all = [
    semaglutide,
    tirzepatide,
    liraglutide,
    oralSemaglutide,
    custom,
  ];

  /// No longer selectable (unapproved drug, store policy risk) but still
  /// resolvable so existing logs keep their pharmacokinetic profile.
  static const List<GlpMedication> _legacy = [retatrutide];

  static GlpMedication byId(String id) {
    for (final med in [...all, ..._legacy]) {
      if (med.id == id) return med;
    }
    return semaglutide;
  }

  /// Distinct color per dose tier for Shotsy-style weight & shot charts.
  static Color colorForDose(String medicationId, double doseMg) {
    final med = byId(medicationId);
    final tiers = med.presetDosesMg;
    const palette = <Color>[
      Color(0xFF2BB5A4), // Starter dose (teal)
      Color(0xFF3B82F6), // Step 2 (sky)
      Color(0xFF6E5CE6), // Step 3 (iris)
      Color(0xFFA855F7), // Step 4 (violet)
      Color(0xFFE57A57), // Step 5 (coral)
      Color(0xFFD97706), // Step 6 (amber)
    ];

    if (tiers.isEmpty) return palette.first;
    var bestIdx = 0;
    var bestDiff = (doseMg - tiers.first).abs();
    for (var i = 1; i < tiers.length; i++) {
      final diff = (doseMg - tiers[i]).abs();
      if (diff < bestDiff) {
        bestDiff = diff;
        bestIdx = i;
      }
    }
    return palette[bestIdx % palette.length];
  }
}

/// Six standard subcutaneous rotation sites plus oral for tablet users.
enum InjectionSite {
  abdomenLeft('abdomen_left'),
  abdomenRight('abdomen_right'),
  thighLeft('thigh_left'),
  thighRight('thigh_right'),
  armLeft('arm_left'),
  armRight('arm_right'),
  oral('oral');

  const InjectionSite(this.key);
  final String key;

  static const List<InjectionSite> subcutaneousSites = [
    abdomenLeft,
    abdomenRight,
    thighLeft,
    thighRight,
    armLeft,
    armRight,
  ];

  static InjectionSite fromKey(String key) {
    for (final site in values) {
      if (site.key == key) return site;
    }
    return abdomenLeft;
  }
}
