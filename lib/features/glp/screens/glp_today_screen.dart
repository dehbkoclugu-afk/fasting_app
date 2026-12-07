import 'dart:math' as math;

import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:phosphor_flutter/phosphor_flutter.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:fasting_app/l10n/generated/app_localizations.dart';

import '../../../core/config/build_config.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/utils/glp_l10n_helpers.dart';
import '../../../core/utils/glp_pharmacokinetics.dart';
import '../../../data/database/app_database.dart';
import '../../meals/providers/meal_provider.dart';
import '../../paywall/providers/subscription_provider.dart';
import '../../profile/providers/settings_provider.dart';
import '../../timer/providers/water_provider.dart';
import '../providers/glp_provider.dart';
import '../widgets/glp_companion_card.dart';
import '../widgets/log_shot_sheet.dart';
import '../widgets/log_symptom_sheet.dart';
import '../widgets/lumi_art_card.dart';

class GlpTodayScreen extends ConsumerStatefulWidget {
  const GlpTodayScreen({super.key});

  @override
  ConsumerState<GlpTodayScreen> createState() => _GlpTodayScreenState();
}

class _GlpTodayScreenState extends ConsumerState<GlpTodayScreen> {
  final Set<int> _checkedTasks = <int>{};
  String _checklistDateKey = '';

  @override
  void initState() {
    super.initState();
    _loadDailyChecklist();
  }

  String _todayKey() {
    final n = DateTime.now();
    return 'glp_checklist_${n.year}_${n.month}_${n.day}';
  }

  Future<void> _loadDailyChecklist() async {
    final key = _todayKey();
    final prefs = await SharedPreferences.getInstance();
    final stored = prefs.getStringList(key) ?? const <String>[];
    if (!mounted) return;
    setState(() {
      _checklistDateKey = key;
      _checkedTasks
        ..clear()
        ..addAll(stored.map(int.tryParse).whereType<int>());
    });
  }

  Future<void> _toggleChecklistTask(int index) async {
    HapticFeedback.selectionClick();
    final key = _todayKey();
    if (_checklistDateKey != key) {
      _checkedTasks.clear();
      _checklistDateKey = key;
    }
    setState(() {
      if (_checkedTasks.contains(index)) {
        _checkedTasks.remove(index);
      } else {
        _checkedTasks.add(index);
      }
    });
    final prefs = await SharedPreferences.getInstance();
    await prefs.setStringList(
      key,
      _checkedTasks.map((e) => e.toString()).toList(),
    );
  }

  String _greeting(AppLocalizations l10n) {
    final h = DateTime.now().hour;
    if (h < 12) return l10n.greeting_morning;
    if (h < 18) return l10n.greeting_afternoon;
    return l10n.greeting_evening;
  }

  Future<void> _openLogShot(BuildContext context) async {
    await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (_) => const LogShotSheet(),
    );
  }

  Future<void> _openCheckIn(BuildContext context) async {
    final existing = ref.read(glpProvider).todaySymptom;
    await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (_) => LogSymptomSheet(existing: existing),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final settings = ref.watch(settingsProvider);
    final glp = ref.watch(glpProvider);
    final meals = ref.watch(mealProvider);
    final water = ref.watch(waterProvider);
    final isPremium = ref.watch(isPremiumProvider);

    final now = DateTime.now();
    final med = settings.medication;
    final lastShot = glp.latestShotRecord;
    final nextShot = GlpPharmacokinetics.nextShotTime(
      lastShot: lastShot,
      intervalDays: settings.shotIntervalDays,
      preferredWeekday: settings.preferredShotWeekday,
      reminderHour: settings.shotReminderHour,
      reminderMinute: settings.shotReminderMinute,
      now: now,
    );
    final phase = GlpPharmacokinetics.cyclePhase(
      lastShot: lastShot,
      intervalDays: settings.shotIntervalDays,
      now: now,
    );
    final levelMg = glp.estimatedLevelNow(now);
    final nextSite = GlpPharmacokinetics.recommendNextSite(
      glp.shotRecords,
      isOral: med.isOral,
    );

    final diff = nextShot.difference(now);
    final isDue = diff.isNegative || diff.inMinutes <= 0;
    final countdownText = lastShot == null
        ? l10n.glp_logFirstShot
        : isDue
        ? l10n.glp_shotDueNow
        : diff.inDays >= 1
        ? l10n.glp_daysHoursShort(diff.inDays, diff.inHours % 24)
        : l10n.glp_hoursShort((diff.inMinutes / 60).ceil().clamp(1, 24));

    final totalCycleHours = settings.shotIntervalDays.clamp(1, 30) * 24.0;
    final elapsedCycleHours = lastShot == null
        ? 0.0
        : now.difference(lastShot.injectedAt).inMinutes / 60.0;
    final cycleProgress = lastShot == null
        ? 0.0
        : (elapsedCycleHours / totalCycleHours).clamp(0.0, 1.0);

    final curveStart = now.subtract(const Duration(days: 3));
    final curveEnd = now.add(const Duration(days: 4));
    final curvePoints = GlpPharmacokinetics.generateCurve(
      glp.shotRecords,
      start: curveStart,
      end: curveEnd,
      points: 42,
    );

    final waterGoal = settings.waterGoalMl > 0 ? settings.waterGoalMl : 2500;
    final waterProgress = (water.totalMl / waterGoal).clamp(0.0, 1.0);

    final companionMood = GlpCompanionMood.resolve(
      hasLoggedShot: lastShot != null,
      isShotDue: isDue,
      waterProgress: waterProgress,
      proteinProgress: meals.proteinProgress,
      todaySymptom: glp.todaySymptom,
    );
    final (String? companionActionLabel, VoidCallback? companionAction) =
        switch (companionMood) {
          GlpCompanionMood.shotDay => (
            l10n.glp_logShotBtn,
            () => _openLogShot(context),
          ),
          GlpCompanionMood.thirsty => (
            '+250 ml',
            () {
              HapticFeedback.lightImpact();
              ref.read(waterProvider.notifier).addWater(250);
            },
          ),
          GlpCompanionMood.hungry => (
            l10n.meals_addMeal,
            () => context.go('/meals'),
          ),
          GlpCompanionMood.resting => (
            l10n.glp_checkInBtn,
            () => _openCheckIn(context),
          ),
          GlpCompanionMood.happy || GlpCompanionMood.celebrate => (null, null),
        };

    final weights = glp.weightHistory;
    final startWeight =
        weights.isNotEmpty ? weights.first.weight : settings.weight;
    final currentWeight =
        weights.isNotEmpty ? weights.last.weight : settings.weight;
    final weightDelta =
        (startWeight != null && currentWeight != null && weights.length >= 2)
            ? currentWeight - startWeight
            : null;

    return Scaffold(
      body: SafeArea(
        child: RefreshIndicator(
          onRefresh: () async {
            await ref.read(glpProvider.notifier).loadAll();
            await ref.read(mealProvider.notifier).loadToday();
            await ref.read(waterProvider.notifier).loadToday();
          },
          child: ListView(
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 28),
            children: [
              // TOP EDITORIAL LUMI IDENTITY HEADER
              Row(
                children: [
                  Container(
                    width: 42,
                    height: 42,
                    padding: const EdgeInsets.all(3),
                    decoration: BoxDecoration(
                      color: lumiCardSurface(context),
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(
                        color: lumiCardBorder(context, AppColors.primary),
                      ),
                      boxShadow: lumiCardShadow(context, AppColors.primary),
                    ),
                    child: Image.asset(
                      companionMood.assetPath,
                      fit: BoxFit.contain,
                      excludeFromSemantics: true,
                      errorBuilder: (_, __, ___) => const Icon(
                        PhosphorIconsFill.pawPrint,
                        color: AppColors.primary,
                        size: 20,
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          '${_greeting(l10n)} · ${DateFormat.MMMEd(Localizations.localeOf(context).toLanguageTag()).format(now)}',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: theme.textTheme.labelMedium?.copyWith(
                            color: cs.onSurface.withValues(alpha: 0.62),
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const SizedBox(height: 1),
                        Text(
                          l10n.appTitle,
                          style: theme.textTheme.headlineSmall?.copyWith(
                            fontWeight: FontWeight.w800,
                            letterSpacing: -0.6,
                          ),
                        ),
                      ],
                    ),
                  ),
                  if (!isPremium) ...[
                    const SizedBox(width: 8),
                    LumiPressable(
                      onTap: () => context.push('/paywall'),
                      borderRadius: BorderRadius.circular(999),
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 8,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.primary.withValues(alpha: 0.12),
                          borderRadius: BorderRadius.circular(999),
                          border: Border.all(
                            color: AppColors.primary.withValues(alpha: 0.28),
                          ),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(
                              PhosphorIconsFill.crownSimple,
                              size: 15,
                              color: AppColors.primary,
                            ),
                            const SizedBox(width: 5),
                            Text(
                              l10n.glp_proBadge,
                              style: theme.textTheme.labelMedium?.copyWith(
                                color: AppColors.primary,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ],
              ),
              const SizedBox(height: 12),

              // ACTIVE PLAN & PEN SUPPLY PILLS
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  _InfoPill(
                    icon: PhosphorIconsFill.syringe,
                    color: med.accentColor,
                    text:
                        '${settings.medicationLabel} · ${formatDoseMg(settings.currentDoseMg)} mg',
                  ),
                  _InfoPill(
                    icon: PhosphorIconsFill.dropHalfBottom,
                    color: settings.penDosesRemaining <= 1
                        ? AppColors.warning
                        : AppColors.primary,
                    text: l10n.glp_penDosesLeft(settings.penDosesRemaining),
                  ),
                ],
              ),
              const SizedBox(height: 14),

              // 1. EXPANDED LUMI COMPANION STAGE + LIVE RPG STAT BARS
              if (settings.showCompanion) ...[
                GlpCompanionCard(
                  mood: companionMood,
                  proteinProgress: meals.proteinProgress,
                  fiberProgress: meals.fiberProgress,
                  waterProgress: waterProgress,
                  actionLabel: companionActionLabel,
                  onAction: companionAction,
                ),
                const SizedBox(height: 14),
              ],

              // 2. SHOT DAY CHECKLIST (AUTO-APPEARS ON DOSE DAY / FIRST DOSE)
              if (lastShot == null || isDue) ...[
                _ShotDayChecklistCard(
                  l10n: l10n,
                  siteLabel: med.isOral
                      ? null
                      : localizedSiteName(l10n, nextSite),
                  checkedTasks: _checkedTasks,
                  onToggle: _toggleChecklistTask,
                  onLogShot: () => _openLogShot(context),
                ),
                const SizedBox(height: 14),
              ],

              // 3. SHOTSY × GLAPP CYCLE ARC GAUGE HERO CARD (LAYERED RADIAL MESH)
              Container(
                clipBehavior: Clip.antiAlias,
                decoration: BoxDecoration(
                  color: const Color(0xFF094740),
                  borderRadius: BorderRadius.circular(26),
                  border: Border.all(
                    color: Colors.white.withValues(alpha: 0.14),
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: AppColors.primaryDark.withValues(alpha: 0.30),
                      blurRadius: 22,
                      offset: const Offset(0, 10),
                    ),
                  ],
                ),
                child: Stack(
                  children: [
                    Positioned.fill(
                      child: DecoratedBox(
                        decoration: BoxDecoration(
                          gradient: RadialGradient(
                            center: const Alignment(-0.85, -0.9),
                            radius: 1.35,
                            colors: [
                              AppColors.primaryLight.withValues(alpha: 0.45),
                              AppColors.primary.withValues(alpha: 0.18),
                              Colors.transparent,
                            ],
                          ),
                        ),
                      ),
                    ),
                    Positioned.fill(
                      child: DecoratedBox(
                        decoration: BoxDecoration(
                          gradient: RadialGradient(
                            center: const Alignment(0.95, 0.95),
                            radius: 1.15,
                            colors: [
                              AppColors.levelViolet.withValues(alpha: 0.32),
                              Colors.transparent,
                            ],
                          ),
                        ),
                      ),
                    ),
                    PositionedDirectional(
                      top: -12,
                      end: -14,
                      child: IgnorePointer(
                        child: Opacity(
                          opacity: 0.16,
                          child: Image.asset(
                            'assets/lumi_cards/sprite_dose.webp',
                            width: 132,
                            height: 132,
                            fit: BoxFit.contain,
                            excludeFromSemantics: true,
                            errorBuilder: (_, __, ___) =>
                                const SizedBox.shrink(),
                          ),
                        ),
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.all(18),
                      child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        // Semi-circular cycle arc gauge
                        Expanded(
                          flex: 6,
                          child: Column(
                            children: [
                              SizedBox(
                                height: 92,
                                width: double.infinity,
                                child: CustomPaint(
                                  painter: _CycleArcGaugePainter(
                                    progress: isDue ? 1.0 : cycleProgress,
                                  ),
                                  child: Align(
                                    alignment: const Alignment(0, 0.55),
                                    child: Padding(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 12,
                                      ),
                                      child: Column(
                                        mainAxisSize: MainAxisSize.min,
                                        children: [
                                          Text(
                                            l10n.glp_nextShotLabel,
                                            maxLines: 1,
                                            overflow: TextOverflow.ellipsis,
                                            style: theme.textTheme.labelSmall
                                                ?.copyWith(
                                                  color: Colors.white
                                                      .withValues(alpha: 0.8),
                                                  fontSize: 10,
                                                ),
                                          ),
                                          const SizedBox(height: 1),
                                          FittedBox(
                                            fit: BoxFit.scaleDown,
                                            child: Text(
                                              countdownText,
                                              style: theme
                                                  .textTheme
                                                  .titleLarge
                                                  ?.copyWith(
                                                    color: Colors.white,
                                                    fontWeight: FontWeight.w800,
                                                    fontFeatures: const [
                                                      FontFeature.tabularFigures(),
                                                    ],
                                                  ),
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                              const SizedBox(height: 4),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 10,
                                  vertical: 3,
                                ),
                                decoration: BoxDecoration(
                                  color: Colors.white.withValues(alpha: 0.18),
                                  borderRadius: BorderRadius.circular(20),
                                ),
                                child: Text(
                                  localizedCyclePhase(l10n, phase),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: theme.textTheme.labelSmall?.copyWith(
                                    color: Colors.white,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 12),
                        // Right stacked glass stat chips
                        Expanded(
                          flex: 5,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 12,
                                  vertical: 9,
                                ),
                                decoration: BoxDecoration(
                                  color: Colors.white.withValues(alpha: 0.15),
                                  borderRadius: BorderRadius.circular(14),
                                ),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      l10n.glp_estLevelShort,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: theme.textTheme.labelSmall
                                          ?.copyWith(
                                            color: Colors.white.withValues(
                                              alpha: 0.82,
                                            ),
                                            fontSize: 10,
                                          ),
                                    ),
                                    const SizedBox(height: 2),
                                    Text(
                                      '${levelMg.toStringAsFixed(2)} mg',
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: theme.textTheme.titleMedium
                                          ?.copyWith(
                                            color: Colors.white,
                                            fontWeight: FontWeight.w800,
                                            fontFeatures: const [
                                              FontFeature.tabularFigures(),
                                            ],
                                          ),
                                    ),
                                  ],
                                ),
                              ),
                              if (!med.isOral) ...[
                                const SizedBox(height: 8),
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 12,
                                    vertical: 8,
                                  ),
                                  decoration: BoxDecoration(
                                    color: Colors.white.withValues(alpha: 0.12),
                                    borderRadius: BorderRadius.circular(14),
                                  ),
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        l10n.glp_nextSiteShort,
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: theme.textTheme.labelSmall
                                            ?.copyWith(
                                              color: Colors.white.withValues(
                                                alpha: 0.78,
                                              ),
                                              fontSize: 10,
                                            ),
                                      ),
                                      const SizedBox(height: 1),
                                      Text(
                                        localizedSiteName(l10n, nextSite),
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: theme.textTheme.labelMedium
                                            ?.copyWith(
                                              color: Colors.white,
                                              fontWeight: FontWeight.w700,
                                            ),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    Row(
                      children: [
                        Expanded(
                          flex: 5,
                          child: FilledButton.icon(
                            onPressed: () => _openLogShot(context),
                            icon: const Icon(
                              PhosphorIconsBold.plusCircle,
                              size: 18,
                            ),
                            label: Text(
                              l10n.glp_logShotBtn,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                            style: FilledButton.styleFrom(
                              backgroundColor: Colors.white,
                              foregroundColor: AppColors.primaryDark,
                              minimumSize: const Size(0, 46),
                              padding: const EdgeInsets.symmetric(
                                horizontal: 10,
                              ),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(14),
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          flex: 4,
                          child: OutlinedButton.icon(
                            onPressed: () => _openCheckIn(context),
                            icon: const Icon(
                              PhosphorIconsRegular.heartbeat,
                              size: 18,
                            ),
                            label: Text(
                              l10n.glp_checkInBtn,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                            style: OutlinedButton.styleFrom(
                              foregroundColor: Colors.white,
                              side: BorderSide(
                                color: Colors.white.withValues(alpha: 0.5),
                              ),
                              minimumSize: const Size(0, 46),
                              padding: const EdgeInsets.symmetric(
                                horizontal: 10,
                              ),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(14),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),

              // 4. 2×2 BENTO DAILY ESSENTIALS GRID (4 DISTINCT VISUAL METAPHORS)
              Row(
                children: [
                  Expanded(
                    child: Text(
                      l10n.glp_dailyEssentialsTitle,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  TextButton(
                    onPressed: () => context.go('/meals'),
                    child: Text(l10n.meals_addMeal),
                  ),
                ],
              ),
              const SizedBox(height: 6),
              Row(
                children: [
                  Expanded(
                    child: _ProteinBentoCard(
                      label: l10n.meals_protein,
                      current: meals.totalProtein.round(),
                      goal: meals.proteinGoal,
                      progress: meals.proteinProgress,
                      onTap: () => context.go('/meals'),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: _WaterBentoCard(
                      label: l10n.water_title,
                      totalMl: water.totalMl,
                      goalMl: waterGoal,
                      progress: waterProgress,
                      onQuickAdd: () {
                        HapticFeedback.lightImpact();
                        ref.read(waterProvider.notifier).addWater(250);
                      },
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              Row(
                children: [
                  Expanded(
                    child: _FiberBentoCard(
                      label: l10n.glp_fiberLabel,
                      current: meals.totalFiber.round(),
                      goal: meals.fiberGoal,
                      progress: meals.fiberProgress,
                      onTap: () => context.go('/meals'),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: _WeightBentoCard(
                      label: l10n.stats_weightChange,
                      currentWeight: currentWeight,
                      deltaWeight: weightDelta,
                      weights: weights,
                      emptyHint: l10n.glp_logWeightBtn,
                      onTap: () => context.go('/progress'),
                    ),
                  ),
                ],
              ),
              if (BuildConfig.isFoodScanEnabled) ...[
                const SizedBox(height: 12),
                LumiArtCard(
                  assetPath: 'assets/lumi_cards/card_protein.webp',
                  accentColor: AppColors.secondary,
                  minHeight: 96,
                  artReserveWidth: 112,
                  onTap: () => context.push('/food-scan'),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        l10n.glp_scanProteinBtn,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.titleSmall?.copyWith(
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 5,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.secondary,
                          borderRadius: BorderRadius.circular(999),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(
                              PhosphorIconsFill.camera,
                              size: 14,
                              color: Colors.white,
                            ),
                            const SizedBox(width: 5),
                            Flexible(
                              child: Text(
                                l10n.foodScan_scanCta,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: theme.textTheme.labelSmall?.copyWith(
                                  color: Colors.white,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ],
              const SizedBox(height: 14),

              // 5. 7-DAY ACTIVE LEVEL CURVE (SOLID HISTORY + DASHED FORECAST)
              if (glp.shotRecords.isEmpty)
                LumiArtCard(
                  assetPath: 'assets/lumi_cards/card_levels.webp',
                  accentColor: AppColors.levelViolet,
                  minHeight: 132,
                  artReserveWidth: 112,
                  onTap: () => _openLogShot(context),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Row(
                        children: [
                          const Icon(
                            PhosphorIconsDuotone.chartLineUp,
                            color: AppColors.levelViolet,
                            size: 18,
                          ),
                          const SizedBox(width: 6),
                          Expanded(
                            child: Text(
                              l10n.glp_estLevelCurveTitle,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: theme.textTheme.titleSmall?.copyWith(
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 6),
                      Text(
                        l10n.glp_noShotsYet,
                        maxLines: 3,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: cs.onSurface.withValues(alpha: 0.72),
                        ),
                      ),
                      const SizedBox(height: 10),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 5,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.levelViolet.withValues(alpha: 0.16),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Flexible(
                              child: Text(
                                l10n.glp_logShotBtn,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: theme.textTheme.labelSmall?.copyWith(
                                  color: AppColors.levelViolet,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                            ),
                            const SizedBox(width: 4),
                            const Icon(
                              PhosphorIconsBold.arrowRight,
                              size: 12,
                              color: AppColors.levelViolet,
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                )
              else
                LumiSectionCard(
                  accentColor: AppColors.levelViolet,
                  cornerSpritePath: 'assets/lumi_cards/sprite_levels.webp',
                  onTap: () => context.go('/progress'),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          const Icon(
                            PhosphorIconsDuotone.chartLineUp,
                            color: AppColors.levelViolet,
                            size: 20,
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              l10n.glp_estLevelCurveTitle,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: theme.textTheme.titleSmall?.copyWith(
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          ),
                          Icon(
                            PhosphorIconsRegular.caretRight,
                            size: 16,
                            color: cs.onSurface.withValues(alpha: 0.5),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      SizedBox(
                        height: 118,
                        child: _MiniLevelChart(
                          points: curvePoints,
                          now: now,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        l10n.glp_estLevelFootnote,
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: cs.onSurface.withValues(alpha: 0.55),
                          fontSize: 11,
                        ),
                      ),
                    ],
                  ),
                ),
              const SizedBox(height: 14),

              // 6. TODAY'S SYMPTOMS & FOOD NOISE CHECK-IN (FULL-BLEED LUMI ART CARD)
              LumiArtCard(
                assetPath: 'assets/lumi_cards/card_lumi_resting.webp',
                accentColor: AppColors.levelViolet,
                minHeight: 108,
                artReserveWidth: 112,
                onTap: () => _openCheckIn(context),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      l10n.glp_todayFeelTitle,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      glp.todaySymptom == null
                          ? l10n.glp_todayFeelEmpty
                          : l10n.glp_todayFeelSummary(
                            glp.todaySymptom!.foodNoise,
                            glp.todaySymptom!.appetite,
                          ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: cs.onSurface.withValues(alpha: 0.72),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),

              // CALM MEDICAL WELLNESS DISCLAIMER
              Text(
                l10n.glp_shortDisclaimer,
                textAlign: TextAlign.center,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: cs.onSurface.withValues(alpha: 0.48),
                  fontSize: 11,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// MeAgain-inspired Dose Day Checklist shown when a shot is due.
class _ShotDayChecklistCard extends StatelessWidget {
  final AppLocalizations l10n;
  final String? siteLabel;
  final Set<int> checkedTasks;
  final ValueChanged<int> onToggle;
  final VoidCallback onLogShot;

  const _ShotDayChecklistCard({
    required this.l10n,
    required this.siteLabel,
    required this.checkedTasks,
    required this.onToggle,
    required this.onLogShot,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final items = <(int, IconData, Color, String)>[
      (0, PhosphorIconsFill.drop, AppColors.tertiary, l10n.glp_checklistHydrate),
      (
        1,
        PhosphorIconsFill.barbell,
        AppColors.secondary,
        l10n.glp_checklistProtein,
      ),
      (
        2,
        PhosphorIconsFill.syringe,
        AppColors.levelViolet,
        siteLabel != null
            ? '${l10n.glp_checklistSite} ($siteLabel)'
            : l10n.glp_checklistSite,
      ),
    ];

    return LumiSectionCard(
      accentColor: AppColors.levelViolet,
      cornerSpritePath: 'assets/mascot/companion_shot_day.webp',
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 12),
      child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Icon(
                  PhosphorIconsFill.checks,
                  size: 18,
                  color: AppColors.levelViolet,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    l10n.glp_shotDayChecklistTitle,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
                Text(
                  '${checkedTasks.length}/3',
                  style: theme.textTheme.labelMedium?.copyWith(
                    color: AppColors.levelViolet,
                    fontWeight: FontWeight.w800,
                    fontFeatures: const [FontFeature.tabularFigures()],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            for (final item in items) ...[
              InkWell(
                onTap: () => onToggle(item.$1),
                borderRadius: BorderRadius.circular(12),
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 6),
                  child: Row(
                    children: [
                      Icon(
                        checkedTasks.contains(item.$1)
                            ? PhosphorIconsFill.checkCircle
                            : PhosphorIconsRegular.circle,
                        size: 20,
                        color: checkedTasks.contains(item.$1)
                            ? AppColors.fiberGreen
                            : cs.onSurface.withValues(alpha: 0.35),
                      ),
                      const SizedBox(width: 10),
                      Icon(item.$2, size: 15, color: item.$3),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          item.$4,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: theme.textTheme.bodySmall?.copyWith(
                            fontWeight: FontWeight.w600,
                            decoration: checkedTasks.contains(item.$1)
                                ? TextDecoration.lineThrough
                                : null,
                            color: checkedTasks.contains(item.$1)
                                ? cs.onSurface.withValues(alpha: 0.45)
                                : cs.onSurface,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
            const SizedBox(height: 6),
            InkWell(
              onTap: onLogShot,
              borderRadius: BorderRadius.circular(14),
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 10,
                ),
                decoration: BoxDecoration(
                  color: AppColors.levelViolet.withValues(alpha: 0.13),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Row(
                  children: [
                    const Icon(
                      PhosphorIconsFill.sparkle,
                      size: 16,
                      color: AppColors.levelViolet,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        l10n.glp_logShotBtn,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.labelLarge?.copyWith(
                          color: AppColors.levelViolet,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                    const Icon(
                      PhosphorIconsBold.arrowRight,
                      size: 15,
                      color: AppColors.levelViolet,
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
    );
  }
}

/// Shotsy × Glapp luminous semi-circular cycle progress arc painter.
class _CycleArcGaugePainter extends CustomPainter {
  final double progress;

  const _CycleArcGaugePainter({required this.progress});

  @override
  void paint(Canvas canvas, Size size) {
    final stroke = 9.0;
    final radius = math.min(size.width / 2 - stroke, size.height - stroke);
    if (radius <= 0) return;
    final center = Offset(size.width / 2, size.height - 6);
    final rect = Rect.fromCircle(center: center, radius: radius);

    final trackPaint = Paint()
      ..color = Colors.white.withValues(alpha: 0.22)
      ..style = PaintingStyle.stroke
      ..strokeWidth = stroke
      ..strokeCap = StrokeCap.round;

    canvas.drawArc(rect, math.pi, math.pi, false, trackPaint);

    final clamped = progress.clamp(0.0, 1.0);
    if (clamped > 0.01) {
      final sweep = math.pi * clamped;
      final gradientPaint = Paint()
        ..shader = const SweepGradient(
          startAngle: math.pi,
          endAngle: math.pi * 2,
          colors: [
            Color(0xFFA7F3D0),
            Color(0xFFFFFFFF),
            Color(0xFFC4B5FD),
          ],
        ).createShader(rect)
        ..style = PaintingStyle.stroke
        ..strokeWidth = stroke
        ..strokeCap = StrokeCap.round;

      canvas.drawArc(rect, math.pi, sweep, false, gradientPaint);

      // Glowing end thumb dot
      final angle = math.pi + sweep;
      final dotCenter = Offset(
        center.dx + radius * math.cos(angle),
        center.dy + radius * math.sin(angle),
      );
      canvas.drawCircle(
        dotCenter,
        6.5,
        Paint()..color = Colors.white.withValues(alpha: 0.35),
      );
      canvas.drawCircle(dotCenter, 4.2, Paint()..color = Colors.white);
    }
  }

  @override
  bool shouldRepaint(covariant _CycleArcGaugePainter oldDelegate) =>
      (oldDelegate.progress - progress).abs() > 0.005;
}

/// Bento Card 1: Protein (Lumi illustrated salmon/egg bowl + coral progress).
class _ProteinBentoCard extends StatelessWidget {
  final String label;
  final int current;
  final int goal;
  final double progress;
  final VoidCallback onTap;

  const _ProteinBentoCard({
    required this.label,
    required this.current,
    required this.goal,
    required this.progress,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    return LumiBentoArtCard(
      spritePath: 'assets/lumi_cards/sprite_protein.webp',
      accentColor: AppColors.secondary,
      height: 152,
      spriteSize: 76,
      onTap: onTap,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: theme.textTheme.labelMedium?.copyWith(
              fontWeight: FontWeight.w800,
              color: AppColors.secondary,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            '${current}g',
            style: theme.textTheme.headlineSmall?.copyWith(
              fontWeight: FontWeight.w800,
              fontFeatures: const [FontFeature.tabularFigures()],
            ),
          ),
          Text(
            '/ ${goal}g',
            style: theme.textTheme.labelSmall?.copyWith(
              color: cs.onSurface.withValues(alpha: 0.58),
              fontFeatures: const [FontFeature.tabularFigures()],
            ),
          ),
          const Spacer(),
          Padding(
            padding: const EdgeInsetsDirectional.only(end: 64),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: LinearProgressIndicator(
                value: progress.clamp(0.0, 1.0),
                minHeight: 8,
                backgroundColor: AppColors.secondary.withValues(alpha: 0.16),
                valueColor: const AlwaysStoppedAnimation(AppColors.secondary),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Bento Card 2: Water (Lumi illustrated teal straw tumbler + inline +250 ml).
class _WaterBentoCard extends StatelessWidget {
  final String label;
  final int totalMl;
  final int goalMl;
  final double progress;
  final VoidCallback onQuickAdd;

  const _WaterBentoCard({
    required this.label,
    required this.totalMl,
    required this.goalMl,
    required this.progress,
    required this.onQuickAdd,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    return LumiBentoArtCard(
      spritePath: 'assets/lumi_cards/sprite_water.webp',
      accentColor: AppColors.tertiary,
      height: 152,
      spriteSize: 78,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: theme.textTheme.labelMedium?.copyWith(
              fontWeight: FontWeight.w800,
              color: AppColors.tertiary,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            '${(totalMl / 1000).toStringAsFixed(1)}L',
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: theme.textTheme.headlineSmall?.copyWith(
              fontWeight: FontWeight.w800,
              fontFeatures: const [FontFeature.tabularFigures()],
            ),
          ),
          Text(
            '/ ${(goalMl / 1000).toStringAsFixed(1)}L',
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: theme.textTheme.labelSmall?.copyWith(
              color: cs.onSurface.withValues(alpha: 0.58),
              fontFeatures: const [FontFeature.tabularFigures()],
            ),
          ),
          const Spacer(),
          Padding(
            padding: const EdgeInsetsDirectional.only(end: 58),
            child: OutlinedButton(
              onPressed: onQuickAdd,
              style: OutlinedButton.styleFrom(
                foregroundColor: AppColors.tertiary,
                backgroundColor: AppColors.tertiary.withValues(alpha: 0.08),
                side: BorderSide(
                  color: AppColors.tertiary.withValues(alpha: 0.45),
                ),
                minimumSize: const Size(0, 30),
                padding: const EdgeInsets.symmetric(horizontal: 10),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
              child: const Text(
                '+250 ml',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(fontSize: 11, fontWeight: FontWeight.w800),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Bento Card 3: Fiber (Lumi illustrated greens/berries bowl + emerald bar).
class _FiberBentoCard extends StatelessWidget {
  final String label;
  final int current;
  final int goal;
  final double progress;
  final VoidCallback onTap;

  const _FiberBentoCard({
    required this.label,
    required this.current,
    required this.goal,
    required this.progress,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final clamped = progress.clamp(0.0, 1.0);
    return LumiBentoArtCard(
      spritePath: 'assets/lumi_cards/sprite_fiber.webp',
      accentColor: AppColors.fiberGreen,
      height: 140,
      spriteSize: 74,
      onTap: onTap,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: theme.textTheme.labelMedium?.copyWith(
              fontWeight: FontWeight.w800,
              color: AppColors.fiberGreen,
            ),
          ),
          const SizedBox(height: 6),
          Row(
            crossAxisAlignment: CrossAxisAlignment.baseline,
            textBaseline: TextBaseline.alphabetic,
            children: [
              Text(
                '${current}g',
                style: theme.textTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.w800,
                  fontFeatures: const [FontFeature.tabularFigures()],
                ),
              ),
              const SizedBox(width: 4),
              Expanded(
                child: Text(
                  '/ ${goal}g',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.labelSmall?.copyWith(
                    color: cs.onSurface.withValues(alpha: 0.58),
                    fontFeatures: const [FontFeature.tabularFigures()],
                  ),
                ),
              ),
            ],
          ),
          const Spacer(),
          Padding(
            padding: const EdgeInsetsDirectional.only(end: 64),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: LinearProgressIndicator(
                value: clamped,
                minHeight: 8,
                backgroundColor: AppColors.fiberGreen.withValues(alpha: 0.16),
                valueColor: const AlwaysStoppedAnimation(AppColors.fiberGreen),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Bento Card 4: Weight & Goal (celebrating Lumi sprite + delta + sparkline).
class _WeightBentoCard extends StatelessWidget {
  final String label;
  final double? currentWeight;
  final double? deltaWeight;
  final List<BodyMetric> weights;
  final String emptyHint;
  final VoidCallback onTap;

  const _WeightBentoCard({
    required this.label,
    required this.currentWeight,
    required this.deltaWeight,
    required this.weights,
    required this.emptyHint,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final values = weights
        .map((e) => e.weight)
        .whereType<double>()
        .toList();
    final isLoss = deltaWeight != null && deltaWeight! <= 0;
    final deltaColor = isLoss ? AppColors.fiberGreen : AppColors.secondary;

    return LumiBentoArtCard(
      spritePath: 'assets/lumi_cards/sprite_weight.webp',
      accentColor: AppColors.levelViolet,
      height: 140,
      spriteSize: 72,
      onTap: onTap,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: theme.textTheme.labelMedium?.copyWith(
              fontWeight: FontWeight.w800,
              color: AppColors.levelViolet,
            ),
          ),
          const SizedBox(height: 6),
          Row(
            crossAxisAlignment: CrossAxisAlignment.baseline,
            textBaseline: TextBaseline.alphabetic,
            children: [
              Flexible(
                child: Text(
                  currentWeight != null
                      ? '${currentWeight!.toStringAsFixed(1)} kg'
                      : '--',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w800,
                    fontFeatures: const [FontFeature.tabularFigures()],
                  ),
                ),
              ),
              if (deltaWeight != null) ...[
                const SizedBox(width: 4),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 5,
                    vertical: 2,
                  ),
                  decoration: BoxDecoration(
                    color: deltaColor.withValues(alpha: 0.16),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    '${deltaWeight! >= 0 ? '+' : ''}${deltaWeight!.toStringAsFixed(1)}',
                    style: theme.textTheme.labelSmall?.copyWith(
                      fontSize: 10,
                      color: deltaColor,
                      fontWeight: FontWeight.w800,
                      fontFeatures: const [FontFeature.tabularFigures()],
                    ),
                  ),
                ),
              ],
            ],
          ),
          const Spacer(),
          Padding(
            padding: const EdgeInsetsDirectional.only(end: 58),
            child: values.length >= 2
                ? SizedBox(
                  height: 30,
                  width: double.infinity,
                  child: CustomPaint(
                    painter: _WeightSparklinePainter(
                      values: values.length > 10
                          ? values.sublist(values.length - 10)
                          : values,
                      color: AppColors.levelViolet,
                    ),
                  ),
                )
                : Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 5,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.levelViolet.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(
                      color: AppColors.levelViolet.withValues(alpha: 0.35),
                    ),
                  ),
                  child: Text(
                    '+ $emptyHint',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.labelSmall?.copyWith(
                      fontSize: 11,
                      color: AppColors.levelViolet,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
          ),
        ],
      ),
    );
  }
}

class _WeightSparklinePainter extends CustomPainter {
  final List<double> values;
  final Color color;

  const _WeightSparklinePainter({required this.values, required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    if (values.length < 2) return;
    final minV = values.reduce(math.min);
    final maxV = values.reduce(math.max);
    final span = (maxV - minV).abs() < 0.01 ? 1.0 : (maxV - minV);

    final pts = <Offset>[];
    for (var i = 0; i < values.length; i++) {
      final x = (i / (values.length - 1)) * size.width;
      final norm = (values[i] - minV) / span;
      final y = size.height - 4 - norm * (size.height - 8);
      pts.add(Offset(x, y));
    }

    final line = Path()..moveTo(pts.first.dx, pts.first.dy);
    for (var i = 1; i < pts.length; i++) {
      line.lineTo(pts[i].dx, pts[i].dy);
    }

    final area = Path.from(line)
      ..lineTo(pts.last.dx, size.height)
      ..lineTo(pts.first.dx, size.height)
      ..close();

    canvas.drawPath(
      area,
      Paint()
        ..shader = LinearGradient(
          colors: [color.withValues(alpha: 0.24), color.withValues(alpha: 0.0)],
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
        ).createShader(Offset.zero & size),
    );

    canvas.drawPath(
      line,
      Paint()
        ..color = color
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.4
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round,
    );

    canvas.drawCircle(pts.last, 3.2, Paint()..color = color);
  }

  @override
  bool shouldRepaint(covariant _WeightSparklinePainter oldDelegate) =>
      oldDelegate.values != values || oldDelegate.color != color;
}

class _InfoPill extends StatelessWidget {
  final IconData icon;
  final Color color;
  final String text;

  const _InfoPill({
    required this.icon,
    required this.color,
    required this.text,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 15, color: color),
          const SizedBox(width: 6),
          Flexible(
            child: Text(
              text,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: theme.textTheme.labelMedium?.copyWith(
                color: color,
                fontWeight: FontWeight.w700,
                fontFeatures: const [FontFeature.tabularFigures()],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Shotsy-inspired active level chart: solid history curve up to Now,
/// seamless dashed forecast curve after Now, with glowing current-level dot.
class _MiniLevelChart extends StatelessWidget {
  final List<LevelPoint> points;
  final DateTime now;

  const _MiniLevelChart({required this.points, required this.now});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    if (points.isEmpty) return const SizedBox.shrink();
    var maxY = 0.5;
    final startMs = points.first.time.millisecondsSinceEpoch.toDouble();
    final spanMs = (points.last.time.millisecondsSinceEpoch - startMs)
        .clamp(1.0, double.infinity);

    final nowX =
        ((now.millisecondsSinceEpoch - startMs) / spanMs * 7.0).clamp(0.0, 7.0);

    final pastSpots = <FlSpot>[];
    final futureSpots = <FlSpot>[];
    FlSpot? bridgeSpot;

    for (final p in points) {
      final x = (p.time.millisecondsSinceEpoch - startMs) / spanMs * 7.0;
      if (p.levelMg > maxY) maxY = p.levelMg;
      final spot = FlSpot(x, p.levelMg);
      if (x <= nowX) {
        pastSpots.add(spot);
        bridgeSpot = spot;
      } else {
        if (futureSpots.isEmpty && bridgeSpot != null) {
          futureSpots.add(bridgeSpot);
        }
        futureSpots.add(spot);
      }
    }

    final bars = <LineChartBarData>[
      if (pastSpots.isNotEmpty)
        LineChartBarData(
          spots: pastSpots,
          isCurved: true,
          color: AppColors.levelViolet,
          barWidth: 3,
          dotData: FlDotData(
            show: true,
            checkToShowDot: (spot, barData) =>
                spot == barData.spots.last,
            getDotPainter: (_, __, ___, ____) => FlDotCirclePainter(
              radius: 4.5,
              color: AppColors.primary,
              strokeWidth: 2,
              strokeColor: cs.surface,
            ),
          ),
          belowBarData: BarAreaData(
            show: true,
            gradient: LinearGradient(
              colors: [
                AppColors.levelViolet.withValues(alpha: 0.30),
                AppColors.levelViolet.withValues(alpha: 0.02),
              ],
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
            ),
          ),
        ),
      if (futureSpots.length >= 2)
        LineChartBarData(
          spots: futureSpots,
          isCurved: true,
          color: AppColors.levelViolet.withValues(alpha: 0.65),
          barWidth: 2.5,
          dashArray: [6, 4],
          dotData: const FlDotData(show: false),
          belowBarData: BarAreaData(
            show: true,
            gradient: LinearGradient(
              colors: [
                AppColors.levelViolet.withValues(alpha: 0.12),
                AppColors.levelViolet.withValues(alpha: 0.01),
              ],
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
            ),
          ),
        ),
    ];

    return LineChart(
      LineChartData(
        minX: 0,
        maxX: 7,
        minY: 0,
        maxY: maxY * 1.2,
        gridData: const FlGridData(show: false),
        titlesData: const FlTitlesData(show: false),
        borderData: FlBorderData(show: false),
        extraLinesData: ExtraLinesData(
          verticalLines: [
            VerticalLine(
              x: nowX,
              color: AppColors.primary.withValues(alpha: 0.5),
              strokeWidth: 1.5,
              dashArray: [4, 4],
            ),
          ],
        ),
        lineBarsData: bars,
        lineTouchData: LineTouchData(
          touchTooltipData: LineTouchTooltipData(
            getTooltipColor: (_) => cs.surfaceContainerHigh,
            getTooltipItems: (items) => items
                .map(
                  (spot) => LineTooltipItem(
                    '${spot.y.toStringAsFixed(2)} mg',
                    TextStyle(
                      color: cs.onSurface,
                      fontWeight: FontWeight.w700,
                      fontSize: 12,
                    ),
                  ),
                )
                .toList(),
          ),
        ),
      ),
    );
  }
}
