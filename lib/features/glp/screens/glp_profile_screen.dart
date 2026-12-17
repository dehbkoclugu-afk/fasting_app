import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:phosphor_flutter/phosphor_flutter.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:fasting_app/l10n/generated/app_localizations.dart';

import '../../../core/config/build_config.dart';
import '../../../core/constants/glp_medications.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/utils/glp_l10n_helpers.dart';
import '../../../services/notification_service.dart';
import '../../../services/revenue_cat_service.dart';
import '../../paywall/providers/subscription_provider.dart';
import '../../profile/providers/delete_user_data.dart';
import '../../profile/providers/settings_provider.dart';
import '../providers/glp_provider.dart';
import '../providers/glp_backup.dart';
import '../widgets/lumi_art_card.dart';
import '../widgets/lumi_selectors.dart';

class GlpProfileScreen extends ConsumerWidget {
  const GlpProfileScreen({super.key});

  static const _languageOptions = <(String?, String)>[
    (null, 'System'),
    ('en', 'English'),
    ('ar', 'العربية'),
    ('tr', 'Türkçe'),
    ('de', 'Deutsch'),
    ('es', 'Español'),
    ('es_ES', 'Español (España)'),
    ('es_419', 'Español (Latinoamérica)'),
    ('fr', 'Français'),
    ('it', 'Italiano'),
    ('pt_BR', 'Português (Brasil)'),
    ('pt', 'Português'),
    ('pl', 'Polski'),
    ('nl', 'Nederlands'),
    ('ru', 'Русский'),
    ('uk', 'Українська'),
    ('ja', '日本語'),
    ('ko', '한국어'),
    ('zh', '中文'),
    ('zh_CN', '简体中文'),
    ('hi', 'हिन्दी'),
    ('id', 'Bahasa Indonesia'),
    ('vi', 'Tiếng Việt'),
    ('th', 'ไทย'),
    ('he', 'עברית'),
    ('sv', 'Svenska'),
    ('no', 'Norsk'),
    ('da', 'Dansk'),
    ('fi', 'Suomi'),
    ('cs', 'Čeština'),
    ('sk', 'Slovenčina'),
    ('hu', 'Magyar'),
    ('ro', 'Română'),
  ];

  String _languageDisplayName(String? code, AppLocalizations l10n) {
    if (code == null) return l10n.language_system;
    for (final item in _languageOptions) {
      if (item.$1 == code) return item.$2;
    }
    return code.toUpperCase();
  }

  Future<void> _openUrl(String url) async {
    final uri = Uri.tryParse(url);
    if (uri != null) {
      try {
        await launchUrl(uri, mode: LaunchMode.externalApplication);
      } catch (_) {
        // Ignore platform launcher errors (e.g. headless environments).
      }
    }
  }

  Future<void> _editPlanDialog(BuildContext context, WidgetRef ref) async {
    final l10n = AppLocalizations.of(context)!;
    final settings = ref.read(settingsProvider);
    var medId = settings.medicationId;
    var dose = settings.currentDoseMg;
    var interval = settings.shotIntervalDays;
    var shotWeekday = settings.preferredShotWeekday;
    var reminderTime = TimeOfDay(
      hour: settings.shotReminderHour,
      minute: settings.shotReminderMinute,
    );
    var penSize = settings.penDosesPerPen;
    final weekdays = [
      (DateTime.monday, l10n.glp_weekdayMon),
      (DateTime.tuesday, l10n.glp_weekdayTue),
      (DateTime.wednesday, l10n.glp_weekdayWed),
      (DateTime.thursday, l10n.glp_weekdayThu),
      (DateTime.friday, l10n.glp_weekdayFri),
      (DateTime.saturday, l10n.glp_weekdaySat),
      (DateTime.sunday, l10n.glp_weekdaySun),
    ];

    await showDialog<void>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setState) {
          final med = GlpMedication.byId(medId);
          final langCode = Localizations.localeOf(ctx).languageCode;
          return AlertDialog(
            title: Text(l10n.glp_planSettingsTitle),
            content: SizedBox(
              width: double.maxFinite,
              child: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      l10n.glp_medicationLabel,
                      style: Theme.of(ctx).textTheme.labelLarge,
                    ),
                    const SizedBox(height: 8),
                    LumiOptionGrid<String>(
                      columns: 2,
                      itemHeight: 44,
                      spacing: 8,
                      options: [
                        for (final m in GlpMedication.all)
                          LumiSelectOption<String>(
                            value: m.id,
                            label: localizedMedicationName(m, langCode),
                            dotColor: m.accentColor,
                          ),
                      ],
                      isSelected: (id) => id == medId,
                      onSelected: (id) {
                        final nextMed = GlpMedication.byId(id);
                        setState(() {
                          medId = nextMed.id;
                          dose = nextMed.presetDosesMg.first;
                          interval = nextMed.defaultIntervalDays;
                        });
                      },
                    ),
                    const SizedBox(height: 14),
                    Text(
                      l10n.glp_currentDoseLabel,
                      style: Theme.of(ctx).textTheme.labelLarge,
                    ),
                    const SizedBox(height: 8),
                    LumiOptionGrid<double>(
                      columns: 3,
                      itemHeight: 42,
                      spacing: 6,
                      options: [
                        for (final d in med.presetDosesMg)
                          LumiSelectOption<double>(
                            value: d,
                            label: '${formatDoseMg(d)} mg',
                          ),
                      ],
                      isSelected: (d) => (dose - d).abs() < 0.001,
                      onSelected: (d) => setState(() => dose = d),
                    ),
                    if (interval > 1) ...[
                      const SizedBox(height: 14),
                      Text(
                        l10n.glp_shotDayLabel,
                        style: Theme.of(ctx).textTheme.labelLarge,
                      ),
                      const SizedBox(height: 8),
                      LumiSegmentedSelector<int>(
                        height: 42,
                        options: [
                          for (final day in weekdays)
                            LumiSelectOption<int>(value: day.$1, label: day.$2),
                        ],
                        selected: shotWeekday,
                        onSelected: (day) => setState(() => shotWeekday = day),
                      ),
                    ],
                    const SizedBox(height: 14),
                    ListTile(
                      contentPadding: EdgeInsets.zero,
                      dense: true,
                      leading: const Icon(
                        PhosphorIconsDuotone.bellRinging,
                        color: AppColors.primary,
                      ),
                      title: Text(l10n.glp_reminderTimeLabel),
                      trailing: Text(
                        reminderTime.format(ctx),
                        style: Theme.of(ctx).textTheme.titleSmall?.copyWith(
                          color: AppColors.primary,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      onTap: () async {
                        final picked = await showTimePicker(
                          context: ctx,
                          initialTime: reminderTime,
                        );
                        if (picked != null && ctx.mounted) {
                          setState(() => reminderTime = picked);
                        }
                      },
                    ),
                    const SizedBox(height: 10),
                    Text(
                      l10n.glp_penDosesPerPenLabel,
                      style: Theme.of(ctx).textTheme.labelLarge,
                    ),
                    const SizedBox(height: 8),
                    LumiSegmentedSelector<int>(
                      height: 42,
                      options: const [
                        LumiSelectOption<int>(value: 4, label: '4'),
                        LumiSelectOption<int>(value: 5, label: '5'),
                        LumiSelectOption<int>(value: 6, label: '6'),
                        LumiSelectOption<int>(value: 8, label: '8'),
                        LumiSelectOption<int>(value: 10, label: '10'),
                      ],
                      selected: penSize,
                      onSelected: (c) => setState(() => penSize = c),
                    ),
                  ],
                ),
              ),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(ctx),
                child: Text(l10n.common_cancel),
              ),
              FilledButton(
                onPressed: () {
                  ref
                      .read(settingsProvider.notifier)
                      .setGlpPlan(
                        medicationId: medId,
                        medicationLabel: med.genericName,
                        currentDoseMg: dose,
                        shotIntervalDays: interval,
                        preferredShotWeekday: shotWeekday,
                        shotReminderHour: reminderTime.hour,
                        shotReminderMinute: reminderTime.minute,
                        penDosesPerPen: penSize,
                      );
                  Navigator.pop(ctx);
                },
                child: Text(l10n.common_save),
              ),
            ],
          );
        },
      ),
    );
  }

  Future<void> _editTargetsDialog(BuildContext context, WidgetRef ref) async {
    final l10n = AppLocalizations.of(context)!;
    final settings = ref.read(settingsProvider);
    var proteinRaw = '${settings.proteinGoalGrams}';
    var fiberRaw = '${settings.fiberGoalGrams}';
    var waterRaw = '${settings.waterGoalMl}';
    var targetWRaw = settings.targetWeight?.toStringAsFixed(1) ?? '';

    await showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(l10n.glp_dailyTargetsTitle),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextFormField(
                initialValue: proteinRaw,
                keyboardType: TextInputType.number,
                onChanged: (v) => proteinRaw = v,
                decoration: InputDecoration(
                  labelText: '${l10n.meals_protein} (g)',
                ),
              ),
              const SizedBox(height: 10),
              TextFormField(
                initialValue: fiberRaw,
                keyboardType: TextInputType.number,
                onChanged: (v) => fiberRaw = v,
                decoration: InputDecoration(
                  labelText: '${l10n.glp_fiberLabel} (g)',
                ),
              ),
              const SizedBox(height: 10),
              TextFormField(
                initialValue: waterRaw,
                keyboardType: TextInputType.number,
                onChanged: (v) => waterRaw = v,
                decoration: InputDecoration(
                  labelText: '${l10n.water_title} (ml)',
                ),
              ),
              const SizedBox(height: 10),
              TextFormField(
                initialValue: targetWRaw,
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
                onChanged: (v) => targetWRaw = v,
                decoration: InputDecoration(
                  labelText: '${l10n.profile_targetWeight} (kg)',
                ),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text(l10n.common_cancel),
          ),
          FilledButton(
            onPressed: () {
              final p = int.tryParse(proteinRaw.trim());
              final f = int.tryParse(fiberRaw.trim());
              final w = int.tryParse(waterRaw.trim());
              final tw = double.tryParse(
                targetWRaw.trim().replaceAll(',', '.'),
              );
              ref
                  .read(settingsProvider.notifier)
                  .setDailyTargets(
                    proteinGoalGrams: p?.clamp(30, 300),
                    fiberGoalGrams: f?.clamp(10, 100),
                    waterGoalMl: w?.clamp(1000, 6000),
                  );
              if (tw != null && tw.isFinite && tw > 25 && tw < 350) {
                ref
                    .read(settingsProvider.notifier)
                    .setBodyInfo(targetWeight: tw);
              }
              Navigator.pop(ctx);
            },
            child: Text(l10n.common_save),
          ),
        ],
      ),
    );
  }

  Future<void> _toggleNotifications(
    BuildContext context,
    WidgetRef ref,
    bool enabled,
  ) async {
    if (!enabled) {
      ref.read(settingsProvider.notifier).setNotifications(false);
      return;
    }
    var granted = false;
    try {
      granted = await NotificationService().requestPermission();
    } catch (_) {
      granted = false;
    }
    ref.read(settingsProvider.notifier).setNotifications(granted);
    if (!granted && context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(AppLocalizations.of(context)!.common_retry)),
      );
    }
  }

  Future<void> _restorePurchases(BuildContext context, WidgetRef ref) async {
    final l10n = AppLocalizations.of(context)!;
    final outcome = await ref.read(subscriptionProvider.notifier).restore();
    if (!context.mounted) return;
    final message = switch (outcome) {
      RestoreOutcome.success => l10n.paywall_restoreSuccess,
      RestoreOutcome.nothingToRestore => l10n.paywall_nothingToRestore,
      RestoreOutcome.notConfigured => l10n.paywall_storeUnavailable,
      RestoreOutcome.failed => l10n.paywall_restoreFailed,
    };
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor:
            outcome == RestoreOutcome.success ? AppColors.success : null,
      ),
    );
  }

  Future<void> _exportBackup(BuildContext context, WidgetRef ref) async {
    final l10n = AppLocalizations.of(context)!;
    final jsonStr = await ref.read(glpProvider.notifier).exportBackupJson();
    await Clipboard.setData(ClipboardData(text: jsonStr));
    if (!context.mounted) return;
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(l10n.glp_backupCopied)));
  }

  Future<void> _confirmDeleteData(BuildContext context, WidgetRef ref) async {
    final l10n = AppLocalizations.of(context)!;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(l10n.profile_deleteData),
        content: Text(l10n.glp_deleteDataConfirm),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: Text(l10n.common_cancel),
          ),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: Theme.of(ctx).colorScheme.error,
              foregroundColor: Theme.of(ctx).colorScheme.onError,
            ),
            onPressed: () => Navigator.pop(ctx, true),
            child: Text(l10n.profile_deleteDataAction),
          ),
        ],
      ),
    );
    if (confirmed != true) return;
    try {
      await deleteAllUserData(ref);
      if (context.mounted) context.go('/onboarding');
    } catch (error) {
      debugPrint('Data erasure failed: $error');
      if (context.mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text(l10n.common_retry)));
      }
    }
  }

  Future<void> _importBackup(BuildContext context, WidgetRef ref) async {
    final l10n = AppLocalizations.of(context)!;
    var input = '';
    final jsonInput = await showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(l10n.glp_restoreBackupTitle),
        content: TextField(
          onChanged: (value) => input = value,
          maxLines: 6,
          decoration: InputDecoration(hintText: l10n.glp_restoreBackupHint),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text(l10n.common_cancel),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, input.trim()),
            child: Text(l10n.glp_restoreBackupBtn),
          ),
        ],
      ),
    );
    if (jsonInput == null || jsonInput.isEmpty || !context.mounted) return;
    try {
      final backup = GlpBackup.parse(jsonInput);
      final plan = ref.read(settingsProvider);
      final latest = backup.injections.isEmpty
          ? null
          : backup.injections.reduce(
              (a, b) => a.injectedAt.value.isBefore(b.injectedAt.value) ? b : a,
            );
      final preview = [
        l10n.glp_confirmRestore,
        '',
        '${l10n.glp_shotsTabLabel} · ${backup.injections.length}',
        if (latest != null)
          '${latest.brandLabel.value.trim().isNotEmpty ? latest.brandLabel.value.trim() : GlpMedication.byId(latest.medicationId.value).genericName} ${formatDoseMg(latest.doseMg.value)} mg',
        '${l10n.glp_symptomCheckInTitle} · ${backup.symptoms.length}',
        '${l10n.profile_weight} · ${backup.metrics.length}',
        '${l10n.meals_title} · ${backup.meals.length}',
        '${l10n.water_title} · ${backup.water.length}',
        '',
        l10n.glp_planSettingsTitle,
        '${plan.medicationLabel} ${formatDoseMg(plan.currentDoseMg)} mg · ${plan.shotIntervalDays} ${plan.shotIntervalDays == 1 ? l10n.glp_perDay : l10n.common_days}',
      ].join('\n');
      final confirmed = await showDialog<bool>(
        context: context,
        builder: (ctx) => AlertDialog(
          title: Text(l10n.glp_restoreBackupTitle),
          scrollable: true,
          content: Text(preview),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: Text(l10n.common_cancel),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(ctx, true),
              child: Text(l10n.glp_restoreBackupBtn),
            ),
          ],
        ),
      );
      if (!context.mounted || confirmed != true) return;
      final count = await ref.read(glpProvider.notifier).restoreBackup(backup);
      if (!context.mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(l10n.glp_restoreSuccess(count))));
    } catch (_) {
      if (!context.mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(l10n.glp_restoreFailed)));
    }
  }

  Future<void> _showLanguageSheet(BuildContext context, WidgetRef ref) async {
    final l10n = AppLocalizations.of(context)!;
    final current = ref.read(settingsProvider).locale;
    await showModalBottomSheet<void>(
      context: context,
      useRootNavigator: true,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (ctx) => DraggableScrollableSheet(
        expand: false,
        initialChildSize: 0.7,
        maxChildSize: 0.9,
        builder: (_, controller) => Column(
          children: [
            Padding(
              padding: const EdgeInsets.all(16),
              child: Text(
                l10n.profile_language,
                style: Theme.of(
                  ctx,
                ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w800),
              ),
            ),
            Expanded(
              child: ListView.builder(
                controller: controller,
                itemCount: _languageOptions.length,
                itemBuilder: (_, i) {
                  final item = _languageOptions[i];
                  final selected = item.$1 == current;
                  return ListTile(
                    title: Text(
                      item.$1 == null ? l10n.language_system : item.$2,
                    ),
                    trailing: selected
                        ? const Icon(
                            PhosphorIconsFill.checkCircle,
                            color: AppColors.primary,
                          )
                        : null,
                    onTap: () {
                      ref.read(settingsProvider.notifier).setLocale(item.$1);
                      Navigator.pop(ctx);
                    },
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _showMedicalSources(BuildContext context) async {
    final l10n = AppLocalizations.of(context)!;
    await showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(l10n.glp_medicalDisclaimerTitle),
        content: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(l10n.glp_medicalDisclaimerBody),
              const SizedBox(height: 12),
              Text(
                l10n.glp_trademarkNotice,
                style: Theme.of(ctx).textTheme.bodySmall,
              ),
              const SizedBox(height: 12),
              for (final med in GlpMedication.all)
                Padding(
                  padding: const EdgeInsets.only(bottom: 4),
                  child: Text(
                    '• ${med.genericName}: ${med.sourceReference}',
                    style: Theme.of(ctx).textTheme.bodySmall,
                  ),
                ),
            ],
          ),
        ),
        actions: [
          FilledButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text(l10n.common_ok),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final settings = ref.watch(settingsProvider);
    final isPremium = ref.watch(isPremiumProvider);

    return Scaffold(
      appBar: AppBar(title: Text(l10n.profile_title)),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
        children: [
          // Premium Banner (Full-Bleed Celebrating Lumi Art Card)
          if (!isPremium) ...[
            LumiArtCard(
              assetPath: 'assets/lumi_cards/card_lumi_celebrate.webp',
              accentColor: AppColors.levelViolet,
              minHeight: 112,
              artReserveWidth: 112,
              onTap: () => context.push('/paywall'),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Row(
                    children: [
                      const Icon(
                        PhosphorIconsFill.crownSimple,
                        color: AppColors.levelViolet,
                        size: 18,
                      ),
                      const SizedBox(width: 6),
                      Expanded(
                        child: Text(
                          l10n.profile_upgradePremium,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: theme.textTheme.titleSmall?.copyWith(
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(
                    l10n.glp_proCardSubtitle,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: cs.onSurface.withValues(alpha: 0.72),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
          ],

          // GLP-1 Plan & Daily Targets (Side-by-Side 2-Col Bento Summary — breaks 3-card stack)
          Row(
            children: [
              Expanded(
                child: LumiBentoArtCard(
                  spritePath: 'assets/lumi_cards/sprite_dose.webp',
                  accentColor: AppColors.primary,
                  height: 118,
                  spriteSize: 58,
                  onTap: () => _editPlanDialog(context, ref),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        l10n.glp_planSettingsTitle,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.labelMedium?.copyWith(
                          color: AppColors.primary,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        '${formatDoseMg(settings.currentDoseMg)} mg',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w800,
                          fontFeatures: const [FontFeature.tabularFigures()],
                        ),
                      ),
                      const SizedBox(height: 2),
                      Padding(
                        padding: const EdgeInsetsDirectional.only(end: 44),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              localizedMedicationName(
                                settings.medication,
                                Localizations.localeOf(context).languageCode,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: theme.textTheme.labelSmall?.copyWith(
                                color: cs.onSurface.withValues(alpha: 0.65),
                              ),
                            ),
                            Text(
                              settings.shotIntervalDays == 1
                                  ? l10n.glp_perDay
                                  : '${settings.shotIntervalDays} ${l10n.common_days}',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: theme.textTheme.labelSmall?.copyWith(
                                color: cs.onSurface.withValues(alpha: 0.55),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: LumiBentoArtCard(
                  spritePath: 'assets/lumi_cards/sprite_protein.webp',
                  accentColor: AppColors.secondary,
                  height: 118,
                  spriteSize: 58,
                  onTap: () => _editTargetsDialog(context, ref),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        l10n.glp_dailyTargetsTitle,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.labelMedium?.copyWith(
                          color: AppColors.secondary,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        '${settings.proteinGoalGrams}g / ${settings.fiberGoalGrams}g',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w800,
                          fontFeatures: const [FontFeature.tabularFigures()],
                        ),
                      ),
                      const SizedBox(height: 2),
                      Padding(
                        padding: const EdgeInsetsDirectional.only(end: 44),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              '${l10n.meals_protein} · ${l10n.glp_fiberLabel}',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: theme.textTheme.labelSmall?.copyWith(
                                color: cs.onSurface.withValues(alpha: 0.65),
                              ),
                            ),
                            Text(
                              '${settings.waterGoalMl} ml',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: theme.textTheme.labelSmall?.copyWith(
                                color: cs.onSurface.withValues(alpha: 0.55),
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
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),

          // Preferences
          LumiSectionCard(
            accentColor: AppColors.primary,
            padding: EdgeInsets.zero,
            child: Column(
              children: [
                SwitchListTile(
                  secondary: const Icon(PhosphorIconsDuotone.bellRinging),
                  title: Text(l10n.profile_notifications),
                  value: settings.notificationsEnabled,
                  onChanged: (enabled) =>
                      _toggleNotifications(context, ref, enabled),
                ),
                const Divider(height: 1, indent: 54),
                ListTile(
                  leading: const Icon(PhosphorIconsDuotone.scales),
                  title: Text(l10n.profile_bodyMetrics),
                  trailing: const Icon(PhosphorIconsRegular.caretRight),
                  onTap: () => context.push('/body-metrics'),
                ),
                const Divider(height: 1, indent: 54),
                SwitchListTile(
                  secondary: const Icon(PhosphorIconsDuotone.drop),
                  title: Text(l10n.profile_waterReminder),
                  value: settings.waterReminders,
                  onChanged: ref
                      .read(settingsProvider.notifier)
                      .setWaterReminders,
                ),
                const Divider(height: 1, indent: 54),
                SwitchListTile(
                  secondary: const Icon(PhosphorIconsDuotone.pawPrint),
                  title: Text(l10n.glp_showCompanionLabel),
                  value: settings.showCompanion,
                  onChanged: ref
                      .read(settingsProvider.notifier)
                      .setShowCompanion,
                ),
                const Divider(height: 1, indent: 54),
                ListTile(
                  leading: const Icon(PhosphorIconsDuotone.globe),
                  title: Text(l10n.profile_language),
                  subtitle: Text(_languageDisplayName(settings.locale, l10n)),
                  trailing: const Icon(PhosphorIconsRegular.caretRight),
                  onTap: () => _showLanguageSheet(context, ref),
                ),
                const Divider(height: 1, indent: 54),
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        l10n.profile_theme,
                        style: theme.textTheme.bodyMedium?.copyWith(
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 10),
                      LumiSegmentedSelector<ThemeMode>(
                        height: 42,
                        options: [
                          LumiSelectOption<ThemeMode>(
                            value: ThemeMode.system,
                            label: l10n.theme_system,
                          ),
                          LumiSelectOption<ThemeMode>(
                            value: ThemeMode.light,
                            label: l10n.theme_light,
                          ),
                          LumiSelectOption<ThemeMode>(
                            value: ThemeMode.dark,
                            label: l10n.theme_dark,
                          ),
                        ],
                        selected: settings.themeMode,
                        onSelected: (v) =>
                            ref.read(settingsProvider.notifier).setThemeMode(v),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),

          // Local Privacy Banner (Full-Bleed Lumi Privacy Shield Card) + Backup Actions
          LumiArtCard(
            assetPath: 'assets/lumi_cards/card_privacy.webp',
            accentColor: AppColors.fiberGreen,
            minHeight: 100,
            artReserveWidth: 108,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Row(
                  children: [
                    const Icon(
                      PhosphorIconsDuotone.lockKey,
                      color: AppColors.fiberGreen,
                      size: 18,
                    ),
                    const SizedBox(width: 6),
                    Expanded(
                      child: Text(
                        l10n.glp_privacyLocalTitle,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.titleSmall?.copyWith(
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                Text(
                  l10n.glp_privacyLocalDesc,
                  maxLines: 3,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: cs.onSurface.withValues(alpha: 0.72),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 10),
          LumiSectionCard(
            accentColor: AppColors.fiberGreen,
            padding: EdgeInsets.zero,
            child: Column(
              children: [
                ListTile(
                  leading: const Icon(PhosphorIconsRegular.export),
                  title: Text(l10n.glp_exportBackupBtn),
                  onTap: () => _exportBackup(context, ref),
                ),
                const Divider(height: 1, indent: 54),
                ListTile(
                  leading: const Icon(PhosphorIconsRegular.downloadSimple),
                  title: Text(l10n.glp_restoreBackupTitle),
                  onTap: () => _importBackup(context, ref),
                ),
                const Divider(height: 1, indent: 54),
                ListTile(
                  leading: Icon(
                    PhosphorIconsRegular.trash,
                    color: Theme.of(context).colorScheme.error,
                  ),
                  title: Text(
                    l10n.profile_deleteData,
                    style: TextStyle(
                      color: Theme.of(context).colorScheme.error,
                    ),
                  ),
                  onTap: () => _confirmDeleteData(context, ref),
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),

          // Medical Disclaimer & Legal
          LumiSectionCard(
            accentColor: AppColors.warning,
            padding: EdgeInsets.zero,
            child: Column(
              children: [
                ListTile(
                  leading: const Icon(
                    PhosphorIconsDuotone.info,
                    color: AppColors.warning,
                  ),
                  title: Text(l10n.glp_medicalDisclaimerTitle),
                  trailing: const Icon(PhosphorIconsRegular.caretRight),
                  onTap: () => _showMedicalSources(context),
                ),
                const Divider(height: 1, indent: 54),
                ListTile(
                  leading: const Icon(PhosphorIconsRegular.arrowCounterClockwise),
                  title: Text(l10n.paywall_restore),
                  onTap: () => _restorePurchases(context, ref),
                ),
                const Divider(height: 1, indent: 54),
                ListTile(
                  leading: const Icon(PhosphorIconsRegular.envelope),
                  title: Text(l10n.profile_about),
                  subtitle: const Text('berkaydumangoz@gmail.com'),
                  trailing: const Icon(PhosphorIconsRegular.arrowSquareOut),
                  onTap: () => _openUrl('mailto:berkaydumangoz@gmail.com'),
                ),
                const Divider(height: 1, indent: 54),
                ListTile(
                  leading: const Icon(PhosphorIconsRegular.shieldCheck),
                  title: Text(l10n.profile_privacyPolicy),
                  trailing: const Icon(PhosphorIconsRegular.arrowSquareOut),
                  onTap: () => _openUrl(BuildConfig.privacyPolicyUrl),
                ),
                const Divider(height: 1, indent: 54),
                ListTile(
                  leading: const Icon(PhosphorIconsRegular.fileText),
                  title: Text(l10n.paywall_terms),
                  trailing: const Icon(PhosphorIconsRegular.arrowSquareOut),
                  onTap: () => _openUrl(BuildConfig.termsOfUseUrl),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
