import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:phosphor_flutter/phosphor_flutter.dart';
import 'package:fasting_app/l10n/generated/app_localizations.dart';

import '../../../core/config/build_config.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/utils/glp_l10n_helpers.dart';
import '../../../core/utils/glp_pharmacokinetics.dart';
import '../../meals/providers/meal_provider.dart';
import '../../paywall/providers/subscription_provider.dart';
import '../../profile/providers/settings_provider.dart';
import '../../timer/providers/water_provider.dart';
import '../providers/glp_provider.dart';
import '../widgets/glp_companion_card.dart';
import '../widgets/log_shot_sheet.dart';
import '../widgets/log_symptom_sheet.dart';

class GlpTodayScreen extends ConsumerWidget {
  const GlpTodayScreen({super.key});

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

  Future<void> _openCheckIn(BuildContext context, WidgetRef ref) async {
    final existing = ref.read(glpProvider).todaySymptom;
    await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (_) => LogSymptomSheet(existing: existing),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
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

    final curveStart = now.subtract(const Duration(days: 3));
    final curveEnd = now.add(const Duration(days: 4));
    final curvePoints = GlpPharmacokinetics.generateCurve(
      glp.shotRecords,
      start: curveStart,
      end: curveEnd,
      points: 36,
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
            () => _openCheckIn(context, ref),
          ),
          GlpCompanionMood.happy || GlpCompanionMood.celebrate => (null, null),
        };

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
              // Top header
              Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          _greeting(l10n),
                          style: theme.textTheme.bodyMedium?.copyWith(
                            color: cs.onSurface.withValues(alpha: 0.65),
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          l10n.appTitle,
                          style: theme.textTheme.headlineSmall?.copyWith(
                            fontWeight: FontWeight.w800,
                            letterSpacing: -0.5,
                          ),
                        ),
                      ],
                    ),
                  ),
                  if (!isPremium) ...[
                    const SizedBox(width: 8),
                    FilledButton.tonalIcon(
                      onPressed: () => context.push('/paywall'),
                      icon: const Icon(PhosphorIconsFill.crownSimple, size: 16),
                      label: Text(l10n.glp_proBadge),
                      style: FilledButton.styleFrom(
                        backgroundColor: AppColors.primary.withValues(
                          alpha: 0.14,
                        ),
                        foregroundColor: AppColors.primary,
                        minimumSize: const Size(0, 38),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 8,
                        ),
                      ),
                    ),
                  ],
                ],
              ),
              const SizedBox(height: 14),

              // Active plan + pen supply pill row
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
              const SizedBox(height: 16),

              // LIVE GLP-1 WELLNESS COMPANION CARD (optional in Profile settings)
              if (settings.showCompanion) ...[
                GlpCompanionCard(
                  mood: companionMood,
                  actionLabel: companionActionLabel,
                  onAction: companionAction,
                ),
                const SizedBox(height: 14),
              ],

              // HERO CARD: Next Shot & Estimated Active Level
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [
                      AppColors.primary,
                      AppColors.primaryDark.withValues(alpha: 0.96),
                    ],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.circular(24),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                l10n.glp_nextShotLabel,
                                style: theme.textTheme.labelMedium?.copyWith(
                                  color: Colors.white.withValues(alpha: 0.8),
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                countdownText,
                                style: theme.textTheme.headlineMedium?.copyWith(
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
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 8,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.white.withValues(alpha: 0.16),
                            borderRadius: BorderRadius.circular(14),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.end,
                            children: [
                              Text(
                                l10n.glp_estLevelShort,
                                style: theme.textTheme.labelSmall?.copyWith(
                                  color: Colors.white.withValues(alpha: 0.82),
                                ),
                              ),
                              Text(
                                '${levelMg.toStringAsFixed(2)} mg',
                                style: theme.textTheme.titleMedium?.copyWith(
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
                      ],
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Flexible(
                          flex: 0,
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 4,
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
                        ),
                        if (!med.isOral) ...[
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              '${l10n.glp_nextSiteShort}: ${localizedSiteName(l10n, nextSite)}',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: theme.textTheme.labelSmall?.copyWith(
                                color: Colors.white.withValues(alpha: 0.9),
                              ),
                            ),
                          ),
                        ],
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
                              minimumSize: const Size(0, 48),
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
                            onPressed: () => _openCheckIn(context, ref),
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
                              minimumSize: const Size(0, 48),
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
              const SizedBox(height: 16),

              // 7-DAY ACTIVE LEVEL SPARKLINE CARD
              Card(
                child: InkWell(
                  onTap: () => context.go('/progress'),
                  borderRadius: BorderRadius.circular(22),
                  child: Padding(
                    padding: const EdgeInsets.all(16),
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
                                style: theme.textTheme.titleSmall?.copyWith(
                                  fontWeight: FontWeight.w700,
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
                        if (glp.shotRecords.isEmpty)
                          Container(
                            height: 86,
                            alignment: Alignment.center,
                            decoration: BoxDecoration(
                              color: cs.surfaceContainerHigh.withValues(
                                alpha: 0.55,
                              ),
                              borderRadius: BorderRadius.circular(14),
                            ),
                            padding: const EdgeInsets.symmetric(horizontal: 16),
                            child: Text(
                              l10n.glp_noShotsYet,
                              textAlign: TextAlign.center,
                              style: theme.textTheme.bodySmall?.copyWith(
                                color: cs.onSurface.withValues(alpha: 0.65),
                              ),
                            ),
                          )
                        else
                          SizedBox(
                            height: 112,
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
                ),
              ),
              const SizedBox(height: 14),

              // DAILY ESSENTIALS: PROTEIN, FIBER, WATER
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              l10n.glp_dailyEssentialsTitle,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: theme.textTheme.titleSmall?.copyWith(
                                fontWeight: FontWeight.w700,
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
                      const SizedBox(height: 8),
                      Row(
                        children: [
                          Expanded(
                            child: _EssentialRing(
                              label: l10n.meals_protein,
                              current: '${meals.totalProtein.round()}g',
                              goal: '/ ${meals.proteinGoal}g',
                              progress: meals.proteinProgress,
                              color: AppColors.secondary,
                            ),
                          ),
                          Expanded(
                            child: _EssentialRing(
                              label: l10n.glp_fiberLabel,
                              current: '${meals.totalFiber.round()}g',
                              goal: '/ ${meals.fiberGoal}g',
                              progress: meals.fiberProgress,
                              color: AppColors.fiberGreen,
                            ),
                          ),
                          Expanded(
                            child: _EssentialRing(
                              label: l10n.water_title,
                              current: '${(water.totalMl / 1000).toStringAsFixed(1)}L',
                              goal: '/ ${(waterGoal / 1000).toStringAsFixed(1)}L',
                              progress: waterProgress,
                              color: AppColors.tertiary,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),
                      Row(
                        children: [
                          Expanded(
                            flex: 2,
                            child: OutlinedButton.icon(
                              onPressed: () {
                                HapticFeedback.lightImpact();
                                ref.read(waterProvider.notifier).addWater(250);
                              },
                              icon: const Icon(
                                PhosphorIconsFill.drop,
                                size: 16,
                                color: AppColors.tertiary,
                              ),
                              label: const Text(
                                '+250 ml',
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                              style: OutlinedButton.styleFrom(
                                foregroundColor: AppColors.tertiary,
                                side: BorderSide(
                                  color: AppColors.tertiary.withValues(
                                    alpha: 0.4,
                                  ),
                                ),
                                minimumSize: const Size(0, 44),
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 8,
                                ),
                              ),
                            ),
                          ),
                          if (BuildConfig.isFoodScanEnabled) ...[
                            const SizedBox(width: 10),
                            Expanded(
                              flex: 3,
                              child: FilledButton.icon(
                                onPressed: () => context.push('/food-scan'),
                                icon: const Icon(
                                  PhosphorIconsFill.camera,
                                  size: 18,
                                ),
                                label: Text(
                                  l10n.glp_scanProteinBtn,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                                style: FilledButton.styleFrom(
                                  backgroundColor: AppColors.secondary,
                                  foregroundColor: Colors.white,
                                  minimumSize: const Size(0, 44),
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
                        ],
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 14),

              // TODAY'S SYMPTOMS & FOOD NOISE CHECK-IN
              Card(
                child: ListTile(
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 8,
                  ),
                  leading: Container(
                    width: 44,
                    height: 44,
                    decoration: BoxDecoration(
                      color: AppColors.levelViolet.withValues(alpha: 0.14),
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: const Icon(
                      PhosphorIconsDuotone.sparkle,
                      color: AppColors.levelViolet,
                    ),
                  ),
                  title: Text(
                    l10n.glp_todayFeelTitle,
                    style: theme.textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  subtitle: Text(
                    glp.todaySymptom == null
                        ? l10n.glp_todayFeelEmpty
                        : l10n.glp_todayFeelSummary(
                          glp.todaySymptom!.foodNoise,
                          glp.todaySymptom!.appetite,
                        ),
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: cs.onSurface.withValues(alpha: 0.68),
                    ),
                  ),
                  trailing: const Icon(PhosphorIconsRegular.caretRight),
                  onTap: () => _openCheckIn(context, ref),
                ),
              ),
              const SizedBox(height: 16),

              // Calm medical wellness disclaimer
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

class _EssentialRing extends StatelessWidget {
  final String label;
  final String current;
  final String goal;
  final double progress;
  final Color color;

  const _EssentialRing({
    required this.label,
    required this.current,
    required this.goal,
    required this.progress,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    return Column(
      children: [
        SizedBox(
          width: 72,
          height: 72,
          child: Stack(
            alignment: Alignment.center,
            children: [
              CircularProgressIndicator(
                value: progress,
                strokeWidth: 7,
                backgroundColor: color.withValues(alpha: 0.14),
                valueColor: AlwaysStoppedAnimation(color),
                strokeCap: StrokeCap.round,
              ),
              Text(
                current,
                style: theme.textTheme.labelLarge?.copyWith(
                  fontWeight: FontWeight.w800,
                  fontFeatures: const [FontFeature.tabularFigures()],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 8),
        Text(
          label,
          style: theme.textTheme.labelMedium?.copyWith(
            fontWeight: FontWeight.w700,
          ),
        ),
        Text(
          goal,
          style: theme.textTheme.labelSmall?.copyWith(
            color: cs.onSurface.withValues(alpha: 0.55),
            fontFeatures: const [FontFeature.tabularFigures()],
          ),
        ),
      ],
    );
  }
}

class _MiniLevelChart extends StatelessWidget {
  final List<LevelPoint> points;
  final DateTime now;

  const _MiniLevelChart({required this.points, required this.now});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    if (points.isEmpty) return const SizedBox.shrink();
    final spots = <FlSpot>[];
    var maxY = 0.5;
    final startMs = points.first.time.millisecondsSinceEpoch.toDouble();
    final spanMs = (points.last.time.millisecondsSinceEpoch - startMs)
        .clamp(1.0, double.infinity);

    for (final p in points) {
      final x = (p.time.millisecondsSinceEpoch - startMs) / spanMs * 7.0;
      if (p.levelMg > maxY) maxY = p.levelMg;
      spots.add(FlSpot(x, p.levelMg));
    }
    final nowX =
        ((now.millisecondsSinceEpoch - startMs) / spanMs * 7.0).clamp(0.0, 7.0);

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
              color: AppColors.primary.withValues(alpha: 0.55),
              strokeWidth: 1.5,
              dashArray: [4, 4],
            ),
          ],
        ),
        lineBarsData: [
          LineChartBarData(
            spots: spots,
            isCurved: true,
            color: AppColors.levelViolet,
            barWidth: 3,
            dotData: const FlDotData(show: false),
            belowBarData: BarAreaData(
              show: true,
              gradient: LinearGradient(
                colors: [
                  AppColors.levelViolet.withValues(alpha: 0.28),
                  AppColors.levelViolet.withValues(alpha: 0.02),
                ],
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
              ),
            ),
          ),
        ],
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
