import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:phosphor_flutter/phosphor_flutter.dart';
import 'package:fasting_app/l10n/generated/app_localizations.dart';

import '../../../core/constants/glp_medications.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/utils/glp_pharmacokinetics.dart';
import '../../../data/database/app_database.dart';
import '../../paywall/providers/subscription_provider.dart';
import '../../profile/providers/settings_provider.dart';
import '../providers/glp_provider.dart';
import '../widgets/log_shot_sheet.dart';
import '../widgets/log_symptom_sheet.dart';
import '../widgets/lumi_art_card.dart';
import '../widgets/lumi_selectors.dart';

class GlpProgressScreen extends ConsumerStatefulWidget {
  const GlpProgressScreen({super.key});

  @override
  ConsumerState<GlpProgressScreen> createState() => _GlpProgressScreenState();
}

class _GlpProgressScreenState extends ConsumerState<GlpProgressScreen> {
  int _days = 7;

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

  Future<void> _logWeightDialog(BuildContext context) async {
    final l10n = AppLocalizations.of(context)!;
    final current = ref.read(settingsProvider).weight;
    final ctrl = TextEditingController(
      text: current != null ? current.toStringAsFixed(1) : '',
    );
    double? saved;
    try {
      saved = await showDialog<double>(
        context: context,
        builder: (ctx) => AlertDialog(
          title: Text(l10n.glp_logWeightTitle),
          content: TextField(
            controller: ctrl,
            autofocus: true,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            decoration: InputDecoration(
              labelText: '${l10n.profile_weight} (kg)',
              suffixText: 'kg',
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: Text(l10n.common_cancel),
            ),
            FilledButton(
              onPressed: () {
                final v = double.tryParse(ctrl.text.replaceAll(',', '.'));
                if (v != null && v > 20 && v < 400) {
                  Navigator.pop(ctx, v);
                }
              },
              child: Text(l10n.common_save),
            ),
          ],
        ),
      );
    } finally {
      ctrl.dispose();
    }
    if (saved != null) {
      await ref.read(glpProvider.notifier).addWeight(saved);
    }
  }

  Future<void> _showDoctorReport(BuildContext context) async {
    final l10n = AppLocalizations.of(context)!;
    final text = await ref
        .read(glpProvider.notifier)
        .buildDoctorSummaryText(
          title: l10n.glp_doctorSummaryTitle,
          disclaimer: l10n.glp_shortDisclaimer,
        );
    if (!context.mounted) return;
    await showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(l10n.glp_doctorSummaryTitle),
        content: SizedBox(
          width: double.maxFinite,
          child: SingleChildScrollView(
            child: SelectableText(
              text,
              style: Theme.of(ctx).textTheme.bodySmall?.copyWith(
                fontFamily: 'monospace',
                height: 1.4,
              ),
            ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text(l10n.common_cancel),
          ),
          FilledButton.icon(
            onPressed: () async {
              await Clipboard.setData(ClipboardData(text: text));
              if (!ctx.mounted) return;
              Navigator.pop(ctx);
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text(l10n.glp_copiedToClipboard)),
              );
            },
            icon: const Icon(PhosphorIconsRegular.copy, size: 16),
            label: Text(l10n.glp_copyReportBtn),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final glp = ref.watch(glpProvider);
    final settings = ref.watch(settingsProvider);
    final isPremium = ref.watch(isPremiumProvider);

    final now = DateTime.now();
    final curveStart = now.subtract(Duration(days: _days));
    final curvePoints = GlpPharmacokinetics.generateCurve(
      glp.shotRecords,
      start: curveStart,
      end: now.add(const Duration(days: 2)),
      points: 56,
    );

    final weights = glp.weightHistory;
    final startWeight =
        weights.isNotEmpty ? weights.first.weight : settings.weight;
    final currentWeight =
        weights.isNotEmpty ? weights.last.weight : settings.weight;
    final weightDelta =
        (startWeight != null && currentWeight != null)
            ? currentWeight - startWeight
            : null;
    final correlation = glp.cycleCorrelation(settings.shotIntervalDays);

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.glp_progressTabTitle),
        actions: [
          Padding(
            padding: const EdgeInsetsDirectional.only(end: 14),
            child: FilledButton.tonalIcon(
              onPressed: () => _logWeightDialog(context),
              icon: const Icon(PhosphorIconsRegular.scales, size: 16),
              label: Text(l10n.glp_logWeightBtn),
              style: FilledButton.styleFrom(
                minimumSize: const Size(0, 36),
                padding: const EdgeInsets.symmetric(horizontal: 12),
                backgroundColor: AppColors.primary.withValues(alpha: 0.14),
                foregroundColor: AppColors.primary,
              ),
            ),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
        children: [
          // Inset period switcher (replaces clunky M3 bordered SegmentedButton)
          LumiSegmentedSelector<int>(
            height: 44,
            options: [
              LumiSelectOption<int>(value: 7, label: l10n.glp_range7d),
              LumiSelectOption<int>(
                value: 30,
                label:
                    isPremium ? l10n.glp_range30d : '${l10n.glp_range30d} ★',
              ),
              LumiSelectOption<int>(
                value: 90,
                label:
                    isPremium ? l10n.glp_range90d : '${l10n.glp_range90d} ★',
              ),
            ],
            selected: _days,
            onSelected: (next) {
              if (next > 7 && !isPremium) {
                context.push('/paywall');
                return;
              }
              setState(() => _days = next);
            },
          ),
          const SizedBox(height: 16),

          // 1. ESTIMATED ACTIVE MEDICATION LEVEL CURVE (GHOST PREVIEW WHEN EMPTY)
          if (glp.shotRecords.isEmpty)
            LumiSectionCard(
              accentColor: AppColors.levelViolet,
              onTap: () => _openLogShot(context),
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
                      Text(
                        '-- mg',
                        style: theme.textTheme.labelMedium?.copyWith(
                          color: cs.onSurface.withValues(alpha: 0.45),
                          fontWeight: FontWeight.w700,
                          fontFeatures: const [FontFeature.tabularFigures()],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  SizedBox(
                    height: 132,
                    width: double.infinity,
                    child: Stack(
                      alignment: Alignment.center,
                      children: [
                        Positioned.fill(
                          child: CustomPaint(
                            painter: _GhostLevelCurvePainter(
                              color: AppColors.levelViolet,
                              accent: AppColors.primary,
                            ),
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 14,
                            vertical: 10,
                          ),
                          decoration: BoxDecoration(
                            color: cs.surface.withValues(alpha: 0.88),
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(color: lumiCardBorder(context)),
                          ),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(
                                l10n.glp_noShotsYet,
                                textAlign: TextAlign.center,
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                                style: theme.textTheme.bodySmall?.copyWith(
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              const SizedBox(height: 6),
                              _EmptyActionChip(
                                label: l10n.glp_logShotBtn,
                                color: AppColors.levelViolet,
                              ),
                            ],
                          ),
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
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),
                      Text(
                        '${glp.estimatedLevelNow(now).toStringAsFixed(2)} mg',
                        style: theme.textTheme.titleSmall?.copyWith(
                          color: AppColors.levelViolet,
                          fontWeight: FontWeight.w800,
                          fontFeatures: const [FontFeature.tabularFigures()],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  SizedBox(
                    height: 175,
                    child: _LevelAreaChart(
                      points: curvePoints,
                      now: now,
                      localeTag: Localizations.localeOf(
                        context,
                      ).toLanguageTag(),
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    '${l10n.glp_estLevelFootnote} (${settings.medication.sourceReference})',
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: cs.onSurface.withValues(alpha: 0.55),
                      fontSize: 11,
                    ),
                  ),
                ],
              ),
            ),
          const SizedBox(height: 14),

          // 2. DOSE-COLOR-CODED WEIGHT CHART (COMPACT METRIC + GHOST TRENDLINE WHEN <2)
          if (weights.length < 2)
            LumiSectionCard(
              accentColor: AppColors.primary,
              onTap: () => _logWeightDialog(context),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const Icon(
                        PhosphorIconsDuotone.scales,
                        color: AppColors.primary,
                        size: 20,
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          l10n.stats_weightChange,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: theme.textTheme.titleSmall?.copyWith(
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),
                      if (currentWeight != null)
                        Text(
                          '${currentWeight.toStringAsFixed(1)} kg',
                          style: theme.textTheme.titleMedium?.copyWith(
                            color: AppColors.primary,
                            fontWeight: FontWeight.w800,
                            fontFeatures: const [FontFeature.tabularFigures()],
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  SizedBox(
                    height: 64,
                    width: double.infinity,
                    child: CustomPaint(
                      painter: _GhostWeightTrendPainter(
                        color: AppColors.primary,
                      ),
                    ),
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          l10n.glp_weightChartEmpty,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: cs.onSurface.withValues(alpha: 0.65),
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),
                      _EmptyActionChip(
                        label: l10n.glp_logWeightBtn,
                        color: AppColors.primary,
                      ),
                    ],
                  ),
                ],
              ),
            )
          else
            LumiSectionCard(
              accentColor: AppColors.primary,
              cornerSpritePath: 'assets/lumi_cards/sprite_weight.webp',
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const Icon(
                        PhosphorIconsDuotone.scales,
                        color: AppColors.primary,
                        size: 20,
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          l10n.stats_weightChange,
                          style: theme.textTheme.titleSmall?.copyWith(
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),
                      IconButton(
                        visualDensity: VisualDensity.compact,
                        onPressed: () => _logWeightDialog(context),
                        icon: const Icon(PhosphorIconsBold.plusCircle),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      Expanded(
                        child: _StatPill(
                          label: l10n.glp_weightStart,
                          value: startWeight != null
                              ? '${startWeight.toStringAsFixed(1)} kg'
                              : '--',
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: _StatPill(
                          label: l10n.glp_weightCurrent,
                          value: currentWeight != null
                              ? '${currentWeight.toStringAsFixed(1)} kg'
                              : '--',
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: _StatPill(
                          label: l10n.glp_weightChangeLabel,
                          value: weightDelta != null
                              ? '${weightDelta >= 0 ? '+' : ''}${weightDelta.toStringAsFixed(1)} kg'
                              : '--',
                          accent: weightDelta != null && weightDelta <= 0
                              ? AppColors.fiberGreen
                              : AppColors.secondary,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  SizedBox(
                    height: 170,
                    child: _DoseColoredWeightChart(
                      weights: weights,
                      injections: glp.injections,
                      localeTag: Localizations.localeOf(
                        context,
                      ).toLanguageTag(),
                    ),
                  ),
                ],
              ),
            ),
          const SizedBox(height: 14),

          // 3. SHOT-CYCLE CORRELATION (SIDE EFFECTS & FOOD NOISE)
          if (glp.symptoms.isEmpty)
            LumiArtCard(
              assetPath: 'assets/lumi_cards/card_lumi_resting.webp',
              accentColor: AppColors.secondary,
              minHeight: 136,
              artReserveWidth: 112,
              onTap: () => _openCheckIn(context),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Row(
                    children: [
                      const Icon(
                        PhosphorIconsDuotone.sparkle,
                        color: AppColors.secondary,
                        size: 18,
                      ),
                      const SizedBox(width: 6),
                      Expanded(
                        child: Text(
                          l10n.glp_cycleInsightsTitle,
                          maxLines: 2,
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
                    l10n.glp_cycleInsightsSubtitle,
                    maxLines: 3,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: cs.onSurface.withValues(alpha: 0.72),
                    ),
                  ),
                  const SizedBox(height: 10),
                  _EmptyActionChip(
                    label: l10n.glp_checkInBtn,
                    color: AppColors.secondary,
                  ),
                ],
              ),
            )
          else
            LumiSectionCard(
              accentColor: AppColors.secondary,
              cornerSpritePath: 'assets/mascot/companion_resting.webp',
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const Icon(
                        PhosphorIconsDuotone.sparkle,
                        color: AppColors.secondary,
                        size: 20,
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          l10n.glp_cycleInsightsTitle,
                          style: theme.textTheme.titleSmall?.copyWith(
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Text(
                    l10n.glp_cycleInsightsSubtitle,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: cs.onSurface.withValues(alpha: 0.65),
                    ),
                  ),
                  const SizedBox(height: 14),
                  for (final day in correlation)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 8),
                      child: Row(
                        children: [
                          SizedBox(
                            width: 60,
                            child: Text(
                              l10n.glp_cycleDayN(day.cycleDay),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: theme.textTheme.labelMedium?.copyWith(
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                          Expanded(
                            child: Column(
                              children: [
                                _MiniBar(
                                  value: (day.avgFoodNoise / 5.0).clamp(
                                    0.0,
                                    1.0,
                                  ),
                                  color: AppColors.levelViolet,
                                ),
                                const SizedBox(height: 4),
                                _MiniBar(
                                  value: (day.avgSideEffectScore / 3.0).clamp(
                                    0.0,
                                    1.0,
                                  ),
                                  color: AppColors.secondary,
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(width: 10),
                          SizedBox(
                            width: 56,
                            child: Text(
                              day.sampleCount > 0
                                  ? '${day.avgFoodNoise.toStringAsFixed(1)} / 5'
                                  : '--',
                              textAlign: TextAlign.end,
                              style: theme.textTheme.labelSmall?.copyWith(
                                color: cs.onSurface.withValues(alpha: 0.65),
                                fontFeatures: const [
                                  FontFeature.tabularFigures(),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  const SizedBox(height: 4),
                  Wrap(
                    spacing: 14,
                    runSpacing: 6,
                    children: [
                      _LegendDot(
                        color: AppColors.levelViolet,
                        label: l10n.glp_foodNoiseLabel,
                      ),
                      _LegendDot(
                        color: AppColors.secondary,
                        label: l10n.glp_sideEffectsTitle,
                      ),
                    ],
                  ),
                ],
              ),
            ),
          const SizedBox(height: 14),

          // 4. 1-PAGE DOCTOR VISIT SUMMARY EXPORT (FULL-BLEED DOCTOR LUMI CARD)
          LumiArtCard(
            assetPath: 'assets/lumi_cards/card_doctor.webp',
            accentColor: AppColors.primary,
            minHeight: 118,
            artReserveWidth: 112,
            onTap: () {
              if (!isPremium) {
                context.push('/paywall');
                return;
              }
              _showDoctorReport(context);
            },
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Row(
                  children: [
                    Icon(
                      isPremium
                          ? PhosphorIconsDuotone.fileText
                          : PhosphorIconsFill.crownSimple,
                      size: 18,
                      color: AppColors.primary,
                    ),
                    const SizedBox(width: 6),
                    Expanded(
                      child: Text(
                        l10n.glp_doctorSummaryTitle,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.titleSmall?.copyWith(
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 5),
                Text(
                  l10n.glp_doctorSummarySubtitle,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: cs.onSurface.withValues(alpha: 0.72),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _StatPill extends StatelessWidget {
  final String label;
  final String value;
  final Color? accent;

  const _StatPill({required this.label, required this.value, this.accent});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
      decoration: BoxDecoration(
        color: cs.surfaceContainerHigh,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: theme.textTheme.labelSmall?.copyWith(
              color: cs.onSurface.withValues(alpha: 0.6),
            ),
          ),
          const SizedBox(height: 2),
          Text(
            value,
            style: theme.textTheme.titleSmall?.copyWith(
              fontWeight: FontWeight.w800,
              color: accent,
              fontFeatures: const [FontFeature.tabularFigures()],
            ),
          ),
        ],
      ),
    );
  }
}

class _MiniBar extends StatelessWidget {
  final double value;
  final Color color;

  const _MiniBar({required this.value, required this.color});

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(4),
      child: LinearProgressIndicator(
        value: value,
        minHeight: 5,
        backgroundColor: Theme.of(context).colorScheme.surfaceContainerHigh,
        valueColor: AlwaysStoppedAnimation(color),
      ),
    );
  }
}

class _LegendDot extends StatelessWidget {
  final Color color;
  final String label;

  const _LegendDot({required this.color, required this.label});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 8,
          height: 8,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
        const SizedBox(width: 6),
        Text(label, style: Theme.of(context).textTheme.labelSmall),
      ],
    );
  }
}

class _LevelAreaChart extends StatelessWidget {
  final List<LevelPoint> points;
  final DateTime now;
  final String localeTag;

  const _LevelAreaChart({
    required this.points,
    required this.now,
    required this.localeTag,
  });

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    if (points.isEmpty) return const SizedBox.shrink();

    final startMs = points.first.time.millisecondsSinceEpoch.toDouble();
    final spanMs = (points.last.time.millisecondsSinceEpoch - startMs)
        .clamp(1.0, double.infinity);

    var maxY = 0.5;
    final spots = <FlSpot>[];
    for (final p in points) {
      final x = (p.time.millisecondsSinceEpoch - startMs) / spanMs * 100.0;
      if (p.levelMg > maxY) maxY = p.levelMg;
      spots.add(FlSpot(x, p.levelMg));
    }
    final nowX =
        ((now.millisecondsSinceEpoch - startMs) / spanMs * 100.0).clamp(
          0.0,
          100.0,
        );

    return LineChart(
      LineChartData(
        minX: 0,
        maxX: 100,
        minY: 0,
        maxY: maxY * 1.2,
        gridData: FlGridData(
          show: true,
          drawVerticalLine: false,
          horizontalInterval: (maxY / 3).clamp(0.25, 10),
          getDrawingHorizontalLine: (_) => FlLine(
            color: cs.outlineVariant.withValues(alpha: 0.4),
            strokeWidth: 1,
          ),
        ),
        titlesData: FlTitlesData(
          topTitles: const AxisTitles(
            sideTitles: SideTitles(showTitles: false),
          ),
          rightTitles: const AxisTitles(
            sideTitles: SideTitles(showTitles: false),
          ),
          bottomTitles: const AxisTitles(
            sideTitles: SideTitles(showTitles: false),
          ),
          leftTitles: AxisTitles(
            sideTitles: SideTitles(
              showTitles: true,
              reservedSize: 40,
              getTitlesWidget: (v, _) => Text(
                v.toStringAsFixed(1),
                style: TextStyle(
                  fontSize: 10,
                  color: cs.onSurface.withValues(alpha: 0.55),
                ),
              ),
            ),
          ),
        ),
        borderData: FlBorderData(show: false),
        extraLinesData: ExtraLinesData(
          verticalLines: [
            VerticalLine(
              x: nowX,
              color: AppColors.primary,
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
                  AppColors.levelViolet.withValues(alpha: 0.30),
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
            getTooltipItems: (items) => items.map((spot) {
              final ms = startMs + (spot.x / 100.0) * spanMs;
              final dt = DateTime.fromMillisecondsSinceEpoch(ms.round());
              return LineTooltipItem(
                '${DateFormat.MMMd(localeTag).format(dt)}\n${spot.y.toStringAsFixed(2)} mg',
                TextStyle(
                  color: cs.onSurface,
                  fontWeight: FontWeight.w700,
                  fontSize: 11,
                ),
              );
            }).toList(),
          ),
        ),
      ),
    );
  }
}

class _DoseColoredWeightChart extends StatelessWidget {
  final List<BodyMetric> weights;
  final List<GlpInjection> injections;
  final String localeTag;

  const _DoseColoredWeightChart({
    required this.weights,
    required this.injections,
    required this.localeTag,
  });

  Color _dotColorForDate(DateTime date) {
    GlpInjection? active;
    for (final inj in injections) {
      if (!inj.injectedAt.isAfter(date)) {
        if (active == null || inj.injectedAt.isAfter(active.injectedAt)) {
          active = inj;
        }
      }
    }
    if (active == null) return AppColors.primary;
    return GlpMedication.colorForDose(active.medicationId, active.doseMg);
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final spots = <FlSpot>[];
    final dotColors = <Color>[];
    var minY = double.infinity;
    var maxY = 0.0;

    for (var i = 0; i < weights.length; i++) {
      final w = weights[i].weight!;
      if (w < minY) minY = w;
      if (w > maxY) maxY = w;
      spots.add(FlSpot(i.toDouble(), w));
      dotColors.add(_dotColorForDate(weights[i].date));
    }
    final pad = ((maxY - minY) * 0.2).clamp(1.0, 5.0);

    return LineChart(
      LineChartData(
        minY: (minY - pad).clamp(0, double.infinity),
        maxY: maxY + pad,
        gridData: FlGridData(
          show: true,
          drawVerticalLine: false,
          getDrawingHorizontalLine: (_) => FlLine(
            color: cs.outlineVariant.withValues(alpha: 0.4),
            strokeWidth: 1,
          ),
        ),
        titlesData: FlTitlesData(
          topTitles: const AxisTitles(
            sideTitles: SideTitles(showTitles: false),
          ),
          rightTitles: const AxisTitles(
            sideTitles: SideTitles(showTitles: false),
          ),
          bottomTitles: const AxisTitles(
            sideTitles: SideTitles(showTitles: false),
          ),
          leftTitles: AxisTitles(
            sideTitles: SideTitles(
              showTitles: true,
              reservedSize: 42,
              getTitlesWidget: (v, _) => Text(
                v.toStringAsFixed(0),
                style: TextStyle(
                  fontSize: 10,
                  color: cs.onSurface.withValues(alpha: 0.55),
                ),
              ),
            ),
          ),
        ),
        borderData: FlBorderData(show: false),
        lineBarsData: [
          LineChartBarData(
            spots: spots,
            isCurved: true,
            color: AppColors.primary,
            barWidth: 3,
            dotData: FlDotData(
              show: true,
              getDotPainter: (spot, _, __, index) => FlDotCirclePainter(
                radius: 4.5,
                color: dotColors[index],
                strokeWidth: 1.5,
                strokeColor: cs.surface,
              ),
            ),
            belowBarData: BarAreaData(
              show: true,
              color: AppColors.primary.withValues(alpha: 0.08),
            ),
          ),
        ],
        lineTouchData: LineTouchData(
          touchTooltipData: LineTouchTooltipData(
            getTooltipColor: (_) => cs.surfaceContainerHigh,
            getTooltipItems: (items) => items.map((spot) {
              final m = weights[spot.spotIndex];
              return LineTooltipItem(
                '${DateFormat.MMMd(localeTag).format(m.date)}\n${m.weight!.toStringAsFixed(1)} kg',
                TextStyle(
                  color: cs.onSurface,
                  fontWeight: FontWeight.w700,
                  fontSize: 11,
                ),
              );
            }).toList(),
          ),
        ),
      ),
    );
  }
}

class _EmptyActionChip extends StatelessWidget {
  final String label;
  final Color color;

  const _EmptyActionChip({required this.label, required this.color});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.16),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Flexible(
            child: Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: theme.textTheme.labelSmall?.copyWith(
                color: color,
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
          const SizedBox(width: 4),
          Icon(PhosphorIconsBold.arrowRight, size: 12, color: color),
        ],
      ),
    );
  }
}

/// Faint Glapp/Shotsy-style pharmacokinetic ghost preview wave for empty state.
class _GhostLevelCurvePainter extends CustomPainter {
  final Color color;
  final Color accent;

  const _GhostLevelCurvePainter({required this.color, required this.accent});

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    final path =
        Path()
          ..moveTo(0, h * 0.78)
          ..cubicTo(w * 0.14, h * 0.74, w * 0.22, h * 0.20, w * 0.36, h * 0.22)
          ..cubicTo(w * 0.52, h * 0.25, w * 0.62, h * 0.64, w * 0.78, h * 0.68)
          ..cubicTo(w * 0.88, h * 0.70, w * 0.94, h * 0.42, w, h * 0.38);

    final area =
        Path.from(path)
          ..lineTo(w, h)
          ..lineTo(0, h)
          ..close();

    canvas.drawPath(
      area,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            color.withValues(alpha: 0.20),
            accent.withValues(alpha: 0.04),
            Colors.transparent,
          ],
        ).createShader(Rect.fromLTWH(0, 0, w, h)),
    );

    canvas.drawPath(
      path,
      Paint()
        ..shader = LinearGradient(
          colors: [
            accent.withValues(alpha: 0.50),
            color.withValues(alpha: 0.55),
          ],
        ).createShader(Rect.fromLTWH(0, 0, w, h))
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.4
        ..strokeCap = StrokeCap.round,
    );

    // Subtle peak node glow
    final peak = Offset(w * 0.36, h * 0.22);
    canvas.drawCircle(peak, 8, Paint()..color = color.withValues(alpha: 0.18));
    canvas.drawCircle(peak, 3.5, Paint()..color = color.withValues(alpha: 0.65));
  }

  @override
  bool shouldRepaint(covariant _GhostLevelCurvePainter oldDelegate) =>
      oldDelegate.color != color || oldDelegate.accent != accent;
}

/// Subtle ghost downward weight trendline with 3 soft dose-colored nodes.
class _GhostWeightTrendPainter extends CustomPainter {
  final Color color;

  const _GhostWeightTrendPainter({required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    final path =
        Path()
          ..moveTo(0, h * 0.24)
          ..cubicTo(w * 0.28, h * 0.26, w * 0.36, h * 0.48, w * 0.56, h * 0.52)
          ..cubicTo(w * 0.74, h * 0.56, w * 0.84, h * 0.72, w, h * 0.78);

    final area =
        Path.from(path)
          ..lineTo(w, h)
          ..lineTo(0, h)
          ..close();

    canvas.drawPath(
      area,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [color.withValues(alpha: 0.16), Colors.transparent],
        ).createShader(Rect.fromLTWH(0, 0, w, h)),
    );

    canvas.drawPath(
      path,
      Paint()
        ..color = color.withValues(alpha: 0.45)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.2
        ..strokeCap = StrokeCap.round,
    );

    for (final pt in [
      Offset(w * 0.18, h * 0.28),
      Offset(w * 0.56, h * 0.52),
      Offset(w * 0.88, h * 0.73),
    ]) {
      canvas.drawCircle(pt, 4, Paint()..color = color.withValues(alpha: 0.55));
    }
  }

  @override
  bool shouldRepaint(covariant _GhostWeightTrendPainter oldDelegate) =>
      oldDelegate.color != color;
}
