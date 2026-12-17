import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:phosphor_flutter/phosphor_flutter.dart';
import 'package:fasting_app/l10n/generated/app_localizations.dart';

import '../../../core/constants/glp_medications.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/utils/glp_l10n_helpers.dart';
import '../../../core/utils/glp_pharmacokinetics.dart';
import '../../../services/notification_service.dart';
import '../../profile/providers/settings_provider.dart';
import '../../paywall/providers/subscription_provider.dart';
import '../providers/glp_provider.dart';
import '../widgets/glp_companion_card.dart';
import '../widgets/lumi_art_card.dart';
import '../widgets/lumi_selectors.dart';

class GlpOnboardingScreen extends ConsumerStatefulWidget {
  const GlpOnboardingScreen({super.key});

  static const _levels = ExactAssetImage(
    'assets/lumi_cards/sprite_levels.webp',
  );
  static const _protein = ExactAssetImage(
    'assets/lumi_cards/sprite_protein.webp',
  );
  static const _privacy = ExactAssetImage(
    'assets/lumi_cards/sprite_privacy.webp',
  );

  // Resolve before runApp on cold starts, independently of the first UI frame.
  static Future<void> prepareArtwork() async {
    await Future.wait([
      for (final image in [
        ExactAssetImage(GlpCompanionMood.happy.assetPath),
        _levels,
        _protein,
        _privacy,
      ])
        _warm(image),
    ]);
  }

  static Future<void> _warm(ExactAssetImage image) async {
    final ready = Completer<void>();
    final stream = image.resolve(ImageConfiguration.empty);
    final listener = ImageStreamListener(
      (info, _) {
        info.dispose();
        if (!ready.isCompleted) ready.complete();
      },
      onError: (Object error, StackTrace? stack) {
        if (!ready.isCompleted) ready.completeError(error, stack);
      },
    );
    try {
      stream.addListener(listener);
      await ready.future.timeout(const Duration(seconds: 2));
      assert(() {
        debugPrint('Welcome art ready: ${image.assetName}');
        return true;
      }());
    } catch (error) {
      debugPrint('Welcome art delayed: ${image.assetName} $error');
    } finally {
      stream.removeListener(listener);
    }
  }

  @override
  ConsumerState<GlpOnboardingScreen> createState() =>
      _GlpOnboardingScreenState();
}

class _GlpOnboardingScreenState extends ConsumerState<GlpOnboardingScreen> {
  final _pageController = PageController();
  int _step = 0;
  static const _totalSteps = 5;

  String _medicationId = GlpMedication.semaglutide.id;
  double _doseMg = 0.25;
  int _intervalDays = 7;
  int _shotWeekday = DateTime.monday;
  TimeOfDay _reminderTime = const TimeOfDay(hour: 9, minute: 0);
  int _penDoses = 4;

  final _weightCtrl = TextEditingController();
  final _targetWeightCtrl = TextEditingController();
  final _heightCtrl = TextEditingController();
  int _proteinGoal = 100;
  int _fiberGoal = 28;
  int _waterGoal = 2500;
  bool _disclaimerAccepted = false;
  bool _finishing = false;

  GlpMedication get _med => GlpMedication.byId(_medicationId);

  @override
  void initState() {
    super.initState();
    // Warm entitlement & offerings in the background during onboarding so the
    // post-onboarding paywall decision has verified store state ready.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) ref.read(subscriptionProvider);
    });
  }

  @override
  void dispose() {
    _pageController.dispose();
    _weightCtrl.dispose();
    _targetWeightCtrl.dispose();
    _heightCtrl.dispose();
    super.dispose();
  }

  void _recalculateTargets() {
    final w = double.tryParse(_weightCtrl.text.replaceAll(',', '.'));
    setState(() {
      _proteinGoal = GlpPharmacokinetics.recommendedDailyProteinGrams(w);
      _waterGoal = GlpPharmacokinetics.recommendedDailyWaterMl(w);
    });
  }

  void _next() {
    HapticFeedback.selectionClick();
    if (_step < _totalSteps - 1) {
      _pageController.nextPage(
        duration: const Duration(milliseconds: 280),
        curve: Curves.easeOutCubic,
      );
    } else {
      _finish();
    }
  }

  void _back() {
    if (_step > 0) {
      _pageController.previousPage(
        duration: const Duration(milliseconds: 240),
        curve: Curves.easeOutCubic,
      );
    }
  }

  Future<void> _finish() async {
    if (!_disclaimerAccepted || _finishing) return;
    setState(() => _finishing = true);
    try {
      // Empty or out-of-range input is skipped instead of saved as body data.
      double? parse(TextEditingController c, double min, double max) {
        final v = double.tryParse(c.text.replaceAll(',', '.'));
        return v != null && v >= min && v <= max ? v : null;
      }

      final weight = parse(_weightCtrl, 30, 350);
      final targetWeight = parse(_targetWeightCtrl, 30, 350);
      final height = parse(_heightCtrl, 100, 250);

      final settingsNotifier = ref.read(settingsProvider.notifier);

      if (weight != null && weight > 0) {
        await ref.read(glpProvider.notifier).addWeight(weight);
      }
      var notificationsGranted = false;
      try {
        notificationsGranted = await NotificationService().requestPermission();
      } catch (_) {
        // Permission prompt failure must never block onboarding completion.
      }
      await settingsNotifier.completeGlpOnboarding(
        medicationId: _medicationId,
        medicationLabel: _med.genericName,
        currentDoseMg: _doseMg,
        shotIntervalDays: _intervalDays,
        preferredShotWeekday: _shotWeekday,
        shotReminderHour: _reminderTime.hour,
        shotReminderMinute: _reminderTime.minute,
        penDosesPerPen: _penDoses,
        proteinGoalGrams: _proteinGoal,
        fiberGoalGrams: _fiberGoal,
        waterGoalMl: _waterGoal,
        notificationsEnabled: notificationsGranted,
        weight: weight,
        targetWeight: targetWeight,
        height: height,
      );

      if (!mounted) return;
      if (!ref.read(subscriptionProvider).entitlementVerified) {
        try {
          await ref
              .read(subscriptionProvider.notifier)
              .loadProducts()
              .timeout(const Duration(seconds: 3));
        } catch (_) {
          // Never stall onboarding completion on slow store lookups.
        }
      }
      if (!mounted) return;
      final subscription = ref.read(subscriptionProvider);
      final router = GoRouter.of(context);
      router.go('/today');
      if (subscription.entitlementVerified &&
          !subscription.isPremium &&
          !subscription.paymentPending) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (router.state.uri.path == '/today') router.push('/paywall');
        });
      }
    } finally {
      if (mounted) setState(() => _finishing = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final cs = theme.colorScheme;

    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 14, 20, 8),
              child: Row(
                children: [
                  if (_step > 0)
                    IconButton(
                      onPressed: _back,
                      icon: const Icon(PhosphorIconsRegular.arrowLeft),
                    )
                  else
                    const SizedBox(width: 48),
                  Expanded(
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(8),
                      child: LinearProgressIndicator(
                        value: (_step + 1) / _totalSteps,
                        minHeight: 6,
                        backgroundColor: cs.surfaceContainerHigh,
                        valueColor: const AlwaysStoppedAnimation(
                          AppColors.primary,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Text(
                    '${_step + 1}/$_totalSteps',
                    style: theme.textTheme.labelMedium?.copyWith(
                      color: cs.onSurface.withValues(alpha: 0.6),
                      fontFeatures: const [FontFeature.tabularFigures()],
                    ),
                  ),
                ],
              ),
            ),
            Expanded(
              child: PageView(
                controller: _pageController,
                physics: const NeverScrollableScrollPhysics(),
                onPageChanged: (index) => setState(() => _step = index),
                children: [
                  _buildWelcomeStep(l10n, theme),
                  _buildMedicationStep(l10n, theme),
                  _buildScheduleStep(l10n, theme),
                  _buildTargetsStep(l10n, theme),
                  _buildSummaryDisclaimerStep(l10n, theme),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 10, 20, 20),
              child: SizedBox(
                width: double.infinity,
                child: FilledButton(
                  onPressed:
                      (_finishing ||
                          (_step == _totalSteps - 1 && !_disclaimerAccepted))
                      ? null
                      : _next,
                  style: FilledButton.styleFrom(
                    backgroundColor: AppColors.primary,
                    foregroundColor: Colors.white,
                    minimumSize: const Size.fromHeight(56),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(18),
                    ),
                  ),
                  child: Text(
                    _step == _totalSteps - 1
                        ? l10n.glp_onboardingStart
                        : l10n.glp_continue,
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildWelcomeStep(AppLocalizations l10n, ThemeData theme) {
    final cs = theme.colorScheme;
    return ListView(
      padding: const EdgeInsets.fromLTRB(24, 16, 24, 24),
      children: [
        Center(
          child: Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: RadialGradient(
                colors: [
                  AppColors.primary.withValues(alpha: 0.22),
                  AppColors.levelViolet.withValues(alpha: 0.08),
                  Colors.transparent,
                ],
              ),
            ),
            child: const GlpCompanionAvatar(
              mood: GlpCompanionMood.happy,
              size: 126,
            ),
          ),
        ),
        const SizedBox(height: 18),
        Text(
          l10n.glp_onboardingWelcomeTitle,
          textAlign: TextAlign.center,
          style: theme.textTheme.headlineMedium?.copyWith(
            fontWeight: FontWeight.w800,
            height: 1.15,
          ),
        ),
        const SizedBox(height: 10),
        Text(
          l10n.glp_onboardingWelcomeSubtitle,
          textAlign: TextAlign.center,
          style: theme.textTheme.bodyMedium?.copyWith(
            color: cs.onSurface.withValues(alpha: 0.72),
            height: 1.48,
          ),
        ),
        const SizedBox(height: 28),
        // Calm, breathing 3-row editorial list (replaces repetitive 3-card AI stack)
        LumiSectionCard(
          accentColor: AppColors.primary,
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
          child: Column(
            children: [
              _WelcomeFeatureRow(
                sprite: GlpOnboardingScreen._levels,
                fallback: Icons.show_chart_rounded,
                color: AppColors.levelViolet,
                title: l10n.glp_onboardingFeatLevelsTitle,
                subtitle: l10n.glp_onboardingFeatLevelsDesc,
              ),
              Divider(height: 1, indent: 64, color: lumiCardBorder(context)),
              _WelcomeFeatureRow(
                sprite: GlpOnboardingScreen._protein,
                fallback: Icons.restaurant_rounded,
                color: AppColors.secondary,
                title: l10n.glp_onboardingFeatProteinTitle,
                subtitle: l10n.glp_onboardingFeatProteinDesc,
              ),
              Divider(height: 1, indent: 64, color: lumiCardBorder(context)),
              _WelcomeFeatureRow(
                sprite: GlpOnboardingScreen._privacy,
                fallback: Icons.shield_outlined,
                color: AppColors.primary,
                title: l10n.glp_onboardingFeatPrivacyTitle,
                subtitle: l10n.glp_onboardingFeatPrivacyDesc,
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildMedicationStep(AppLocalizations l10n, ThemeData theme) {
    final cs = theme.colorScheme;
    final langCode = Localizations.localeOf(context).languageCode;
    return ListView(
      padding: const EdgeInsets.fromLTRB(22, 24, 22, 28),
      children: [
        Text(
          l10n.glp_onboardingMedTitle,
          style: theme.textTheme.headlineSmall?.copyWith(
            fontWeight: FontWeight.w800,
          ),
        ),
        const SizedBox(height: 10),
        Text(
          l10n.glp_onboardingMedSubtitle,
          style: theme.textTheme.bodyMedium?.copyWith(
            color: cs.onSurface.withValues(alpha: 0.7),
            height: 1.45,
          ),
        ),
        const SizedBox(height: 28),
        LumiOptionGrid<String>(
          columns: 2,
          itemHeight: 72,
          spacing: 14,
          options: [
            for (final med in GlpMedication.all)
              LumiSelectOption<String>(
                value: med.id,
                label: localizedMedicationName(med, langCode),
                subtitle: localizedMedicationBrands(med, langCode),
                dotColor: med.accentColor,
              ),
          ],
          isSelected: (id) => id == _medicationId,
          onSelected: (id) {
            final med = GlpMedication.byId(id);
            setState(() {
              _medicationId = med.id;
              _doseMg = med.presetDosesMg.first;
              _intervalDays = med.defaultIntervalDays;
            });
          },
        ),
        const SizedBox(height: 32),
        Text(
          l10n.glp_currentDoseLabel,
          style: theme.textTheme.titleSmall?.copyWith(
            fontWeight: FontWeight.w800,
          ),
        ),
        const SizedBox(height: 14),
        LumiOptionGrid<double>(
          columns: 3,
          itemHeight: 52,
          spacing: 12,
          options: [
            for (final dose in _med.presetDosesMg)
              LumiSelectOption<double>(
                value: dose,
                label: '${_formatDose(dose)} mg',
              ),
          ],
          isSelected: (dose) => (_doseMg - dose).abs() < 0.001,
          onSelected: (dose) => setState(() => _doseMg = dose),
        ),
      ],
    );
  }

  Widget _buildScheduleStep(AppLocalizations l10n, ThemeData theme) {
    final cs = theme.colorScheme;
    final weekdays = [
      (DateTime.monday, l10n.glp_weekdayMon),
      (DateTime.tuesday, l10n.glp_weekdayTue),
      (DateTime.wednesday, l10n.glp_weekdayWed),
      (DateTime.thursday, l10n.glp_weekdayThu),
      (DateTime.friday, l10n.glp_weekdayFri),
      (DateTime.saturday, l10n.glp_weekdaySat),
      (DateTime.sunday, l10n.glp_weekdaySun),
    ];

    return LayoutBuilder(
      builder: (context, constraints) => SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(22, 24, 22, 20),
        child: ConstrainedBox(
          constraints: BoxConstraints(
            minHeight: (constraints.maxHeight - 44).clamp(0.0, double.infinity),
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    l10n.glp_onboardingScheduleTitle,
                    style: theme.textTheme.headlineSmall?.copyWith(
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 10),
                  Text(
                    l10n.glp_onboardingScheduleSubtitle,
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: cs.onSurface.withValues(alpha: 0.7),
                      height: 1.45,
                    ),
                  ),
                  const SizedBox(height: 28),
                  if (_intervalDays > 1) ...[
                    Text(
                      l10n.glp_shotDayLabel,
                      style: theme.textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 12),
                    LumiSegmentedSelector<int>(
                      height: 50,
                      options: [
                        for (final day in weekdays)
                          LumiSelectOption<int>(value: day.$1, label: day.$2),
                      ],
                      selected: _shotWeekday,
                      onSelected: (day) => setState(() => _shotWeekday = day),
                    ),
                    const SizedBox(height: 24),
                  ],
                  LumiSectionCard(
                    accentColor: AppColors.primary,
                    padding: const EdgeInsets.symmetric(vertical: 4),
                    child: ListTile(
                      leading: const Icon(
                        PhosphorIconsDuotone.bellRinging,
                        color: AppColors.primary,
                      ),
                      title: Text(l10n.glp_reminderTimeLabel),
                      trailing: Text(
                        _reminderTime.format(context),
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w700,
                          color: AppColors.primary,
                          fontFeatures: const [FontFeature.tabularFigures()],
                        ),
                      ),
                      onTap: () async {
                        final picked = await showTimePicker(
                          context: context,
                          initialTime: _reminderTime,
                        );
                        if (picked != null) {
                          setState(() => _reminderTime = picked);
                        }
                      },
                    ),
                  ),
                  const SizedBox(height: 20),
                  LumiSectionCard(
                    accentColor: AppColors.levelViolet,
                    padding: const EdgeInsets.all(18),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          l10n.glp_penDosesPerPenLabel,
                          style: theme.textTheme.titleSmall?.copyWith(
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        const SizedBox(height: 14),
                        LumiSegmentedSelector<int>(
                          height: 48,
                          accentColor: AppColors.levelViolet,
                          options: const [
                            LumiSelectOption<int>(value: 4, label: '4'),
                            LumiSelectOption<int>(value: 5, label: '5'),
                            LumiSelectOption<int>(value: 6, label: '6'),
                            LumiSelectOption<int>(value: 8, label: '8'),
                            LumiSelectOption<int>(value: 10, label: '10'),
                          ],
                          selected: _penDoses,
                          onSelected: (count) =>
                              setState(() => _penDoses = count),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              Padding(
                padding: const EdgeInsets.only(top: 24),
                child: LumiArtCard(
                  assetPath: 'assets/lumi_cards/card_lumi_shot_day.webp',
                  accentColor: AppColors.primary,
                  minHeight: 120,
                  artReserveWidth: 132,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        l10n.glp_reminderTimeLabel,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.labelSmall?.copyWith(
                          color: AppColors.primary,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        _intervalDays > 1
                            ? '${weekdays.firstWhere((d) => d.$1 == _shotWeekday).$2} · ${_reminderTime.format(context)}'
                            : _reminderTime.format(context),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w800,
                          fontFeatures: const [FontFeature.tabularFigures()],
                        ),
                      ),
                      const SizedBox(height: 3),
                      Text(
                        '${localizedMedicationName(_med, Localizations.localeOf(context).languageCode)} · ${_formatDose(_doseMg)} mg · ${l10n.glp_penDosesLeft(_penDoses)}',
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: cs.onSurface.withValues(alpha: 0.68),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTargetsStep(AppLocalizations l10n, ThemeData theme) {
    final cs = theme.colorScheme;
    return LayoutBuilder(
      builder: (context, constraints) => SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(22, 24, 22, 20),
        child: ConstrainedBox(
          constraints: BoxConstraints(
            minHeight: (constraints.maxHeight - 44).clamp(0.0, double.infinity),
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    l10n.glp_onboardingTargetsTitle,
                    style: theme.textTheme.headlineSmall?.copyWith(
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 10),
                  Text(
                    l10n.glp_onboardingTargetsSubtitle,
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: cs.onSurface.withValues(alpha: 0.7),
                      height: 1.45,
                    ),
                  ),
                  const SizedBox(height: 26),
                  Row(
                    children: [
                      Expanded(
                        child: TextField(
                          controller: _weightCtrl,
                          keyboardType: const TextInputType.numberWithOptions(
                            decimal: true,
                          ),
                          decoration: InputDecoration(
                            labelText: '${l10n.profile_weight} (kg)',
                            hintText: '85',
                          ),
                          onChanged: (_) => _recalculateTargets(),
                        ),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: TextField(
                          controller: _targetWeightCtrl,
                          keyboardType: const TextInputType.numberWithOptions(
                            decimal: true,
                          ),
                          decoration: InputDecoration(
                            labelText: '${l10n.profile_targetWeight} (kg)',
                            hintText: '72',
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  TextField(
                    controller: _heightCtrl,
                    keyboardType: const TextInputType.numberWithOptions(
                      decimal: true,
                    ),
                    decoration: InputDecoration(
                      labelText: '${l10n.profile_height} (cm)',
                      hintText: '170',
                    ),
                  ),
                ],
              ),
              Padding(
                padding: const EdgeInsets.only(top: 24),
                child: LumiSectionCard(
                  accentColor: AppColors.secondary,
                  padding: const EdgeInsets.all(18),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        l10n.glp_dailyTargetsTitle,
                        style: theme.textTheme.titleSmall?.copyWith(
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const SizedBox(height: 16),
                      _TargetSliderRow(
                        label: l10n.meals_protein,
                        valueLabel: '$_proteinGoal g',
                        color: AppColors.secondary,
                        value: _proteinGoal.toDouble(),
                        min: 50,
                        max: 180,
                        divisions: 26,
                        onChanged: (v) =>
                            setState(() => _proteinGoal = v.round()),
                      ),
                      const SizedBox(height: 6),
                      _TargetSliderRow(
                        label: l10n.glp_fiberLabel,
                        valueLabel: '$_fiberGoal g',
                        color: AppColors.fiberGreen,
                        value: _fiberGoal.toDouble(),
                        min: 15,
                        max: 50,
                        divisions: 35,
                        onChanged: (v) =>
                            setState(() => _fiberGoal = v.round()),
                      ),
                      const SizedBox(height: 6),
                      _TargetSliderRow(
                        label: l10n.water_title,
                        valueLabel: '$_waterGoal ml',
                        color: AppColors.tertiary,
                        value: _waterGoal.toDouble(),
                        min: 1500,
                        max: 4000,
                        divisions: 25,
                        onChanged: (v) => setState(
                          () => _waterGoal = ((v / 100).round() * 100),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSummaryDisclaimerStep(AppLocalizations l10n, ThemeData theme) {
    final cs = theme.colorScheme;
    final langCode = Localizations.localeOf(context).languageCode;
    return LayoutBuilder(
      builder: (context, constraints) => SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(22, 20, 22, 20),
        child: ConstrainedBox(
          constraints: BoxConstraints(
            minHeight: (constraints.maxHeight - 40).clamp(0.0, double.infinity),
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const Center(
                    child: GlpCompanionAvatar(
                      mood: GlpCompanionMood.celebrate,
                      size: 96,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    l10n.glp_onboardingReadyTitle,
                    textAlign: TextAlign.center,
                    style: theme.textTheme.headlineSmall?.copyWith(
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 22),
                  LumiSectionCard(
                    accentColor: AppColors.primary,
                    padding: const EdgeInsets.all(18),
                    child: Column(
                      children: [
                        _SummaryRow(
                          label: l10n.glp_medicationLabel,
                          value:
                              '${localizedMedicationName(_med, langCode)} · ${_formatDose(_doseMg)} mg',
                        ),
                        const Divider(height: 22),
                        _SummaryRow(
                          label: l10n.meals_protein,
                          value: '$_proteinGoal g / ${l10n.glp_perDay}',
                        ),
                        const Divider(height: 22),
                        _SummaryRow(
                          label: l10n.glp_fiberLabel,
                          value: '$_fiberGoal g / ${l10n.glp_perDay}',
                        ),
                        const Divider(height: 22),
                        _SummaryRow(
                          label: l10n.water_title,
                          value: '$_waterGoal ml / ${l10n.glp_perDay}',
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              Padding(
                padding: const EdgeInsets.only(top: 20),
                child: Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: AppColors.warning.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(18),
                    border: Border.all(
                      color: AppColors.warning.withValues(alpha: 0.35),
                    ),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          const Icon(
                            PhosphorIconsFill.info,
                            color: AppColors.warning,
                            size: 20,
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              l10n.glp_medicalDisclaimerTitle,
                              style: theme.textTheme.titleSmall?.copyWith(
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Text(
                        l10n.glp_medicalDisclaimerBody,
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: cs.onSurface.withValues(alpha: 0.8),
                          height: 1.45,
                        ),
                      ),
                      const SizedBox(height: 10),
                      CheckboxListTile(
                        value: _disclaimerAccepted,
                        onChanged: (v) =>
                            setState(() => _disclaimerAccepted = v ?? false),
                        controlAffinity: ListTileControlAffinity.leading,
                        contentPadding: EdgeInsets.zero,
                        title: Text(
                          l10n.glp_medicalDisclaimerAccept,
                          style: theme.textTheme.bodyMedium?.copyWith(
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  String _formatDose(double dose) =>
      dose == dose.roundToDouble() ? dose.toStringAsFixed(0) : dose.toString();
}

class _WelcomeFeatureRow extends StatelessWidget {
  final ExactAssetImage sprite;
  final IconData fallback;
  final Color color;
  final String title;
  final String subtitle;

  const _WelcomeFeatureRow({
    required this.sprite,
    required this.fallback,
    required this.color,
    required this.title,
    required this.subtitle,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Container(
            width: 50,
            height: 50,
            padding: const EdgeInsets.all(4),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(15),
              gradient: RadialGradient(
                colors: [
                  color.withValues(alpha: isDark ? 0.24 : 0.16),
                  color.withValues(alpha: isDark ? 0.06 : 0.04),
                ],
              ),
              border: Border.all(
                color: color.withValues(alpha: isDark ? 0.24 : 0.16),
              ),
            ),
            child: Image(
              image: sprite,
              fit: BoxFit.contain,
              filterQuality: FilterQuality.high,
              excludeFromSemantics: true,
              frameBuilder: (_, child, frame, _) =>
                  frame == null ? Icon(fallback, color: color) : child,
              errorBuilder: (_, __, ___) => Icon(fallback, color: color),
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: theme.textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  subtitle,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: theme.colorScheme.onSurface.withValues(alpha: 0.68),
                    height: 1.4,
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

class _TargetSliderRow extends StatelessWidget {
  final String label;
  final String valueLabel;
  final Color color;
  final double value;
  final double min;
  final double max;
  final int divisions;
  final ValueChanged<double> onChanged;

  const _TargetSliderRow({
    required this.label,
    required this.valueLabel,
    required this.color,
    required this.value,
    required this.min,
    required this.max,
    required this.divisions,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(label, style: theme.textTheme.bodyMedium),
            Text(
              valueLabel,
              style: theme.textTheme.titleSmall?.copyWith(
                fontWeight: FontWeight.w800,
                color: color,
                fontFeatures: const [FontFeature.tabularFigures()],
              ),
            ),
          ],
        ),
        Slider(
          value: value.clamp(min, max),
          min: min,
          max: max,
          divisions: divisions,
          activeColor: color,
          onChanged: onChanged,
        ),
      ],
    );
  }
}

class _SummaryRow extends StatelessWidget {
  final String label;
  final String value;

  const _SummaryRow({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: theme.textTheme.bodyMedium?.copyWith(
            color: theme.colorScheme.onSurface.withValues(alpha: 0.7),
          ),
        ),
        const SizedBox(width: 12),
        Flexible(
          child: Text(
            value,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            textAlign: TextAlign.end,
            style: theme.textTheme.titleSmall?.copyWith(
              fontWeight: FontWeight.w700,
              fontFeatures: const [FontFeature.tabularFigures()],
            ),
          ),
        ),
      ],
    );
  }
}
