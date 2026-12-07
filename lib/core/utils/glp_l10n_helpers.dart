import 'package:fasting_app/l10n/generated/app_localizations.dart';

import '../constants/glp_medications.dart';
import 'glp_pharmacokinetics.dart';

String localizedSiteName(AppLocalizations l10n, InjectionSite site) {
  return switch (site) {
    InjectionSite.abdomenLeft => l10n.glp_siteAbdomenLeft,
    InjectionSite.abdomenRight => l10n.glp_siteAbdomenRight,
    InjectionSite.thighLeft => l10n.glp_siteThighLeft,
    InjectionSite.thighRight => l10n.glp_siteThighRight,
    InjectionSite.armLeft => l10n.glp_siteArmLeft,
    InjectionSite.armRight => l10n.glp_siteArmRight,
    InjectionSite.oral => l10n.glp_siteOral,
  };
}

String localizedCyclePhase(AppLocalizations l10n, GlpCyclePhase phase) {
  return switch (phase) {
    GlpCyclePhase.noShots => l10n.glp_phaseNoShots,
    GlpCyclePhase.absorption => l10n.glp_phaseAbsorption,
    GlpCyclePhase.peakWindow => l10n.glp_phasePeak,
    GlpCyclePhase.steadyRelease => l10n.glp_phaseSteady,
    GlpCyclePhase.trough => l10n.glp_phaseTrough,
    GlpCyclePhase.shotDue => l10n.glp_phaseShotDue,
  };
}

String localizedMedicationName(GlpMedication med, String localeLanguageCode) {
  if (med.id == 'custom' && localeLanguageCode == 'tr') {
    return 'Özel GLP-1';
  }
  return med.genericName;
}

String localizedMedicationBrands(GlpMedication med, String localeLanguageCode) {
  if (localeLanguageCode == 'tr') {
    if (med.id == 'retatrutide') return 'Üçlü Agonist';
    if (med.id == 'custom') return 'Özel / Bileşik';
  }
  return med.commonBrands;
}

String formatDoseMg(double dose) {
  if (dose == dose.roundToDouble()) return dose.toStringAsFixed(0);
  final s = dose.toStringAsFixed(2);
  return s.endsWith('0') ? s.substring(0, s.length - 1) : s;
}
