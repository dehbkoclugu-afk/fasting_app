import 'dart:async';

import 'package:drift/drift.dart' show Value;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:phosphor_flutter/phosphor_flutter.dart';
import 'package:fasting_app/l10n/generated/app_localizations.dart';

import '../../../core/constants/glp_medications.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/utils/glp_l10n_helpers.dart';
import '../../../core/utils/glp_pharmacokinetics.dart';
import '../../../data/database/app_database.dart';
import '../../../services/review_prompt_service.dart';
import '../../profile/providers/settings_provider.dart';
import '../providers/glp_provider.dart';
import 'lumi_art_card.dart';
import 'lumi_selectors.dart';

class LogShotSheet extends ConsumerStatefulWidget {
  final GlpInjection? existing;
  final InjectionSite? initialSite;

  const LogShotSheet({super.key, this.existing, this.initialSite});

  @override
  ConsumerState<LogShotSheet> createState() => _LogShotSheetState();
}

class _LogShotSheetState extends ConsumerState<LogShotSheet> {
  late String _medicationId;
  late double _doseMg;
  late InjectionSite _site;
  late DateTime _injectedAt;
  late TextEditingController _customDoseCtrl;
  late TextEditingController _notesCtrl;
  int _painLevel = 0;
  bool _decrementPen = true;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    final existing = widget.existing;
    final settings = ref.read(settingsProvider);
    final glpState = ref.read(glpProvider);

    if (existing != null) {
      _medicationId = existing.medicationId;
      _doseMg = existing.doseMg;
      _site = InjectionSite.fromKey(existing.site);
      _injectedAt = existing.injectedAt;
      _painLevel = existing.painLevel ?? 0;
      _notesCtrl = TextEditingController(text: existing.notes);
      _decrementPen = false;
    } else {
      _medicationId = settings.medicationId;
      _doseMg = settings.currentDoseMg;
      final med = GlpMedication.byId(_medicationId);
      _site =
          widget.initialSite ??
          GlpPharmacokinetics.recommendNextSite(
            glpState.shotRecords,
            isOral: med.isOral,
          );
      _injectedAt = DateTime.now();
      _notesCtrl = TextEditingController();
    }
    _customDoseCtrl = TextEditingController(text: formatDoseMg(_doseMg));
  }

  @override
  void dispose() {
    _customDoseCtrl.dispose();
    _notesCtrl.dispose();
    super.dispose();
  }

  GlpMedication get _med => GlpMedication.byId(_medicationId);

  Future<void> _pickDateTime() async {
    final now = DateTime.now();
    final minDate = DateTime(2020);
    final clampedInitial = _injectedAt.isBefore(minDate)
        ? minDate
        : (_injectedAt.isAfter(now) ? now : _injectedAt);
    final date = await showDatePicker(
      context: context,
      initialDate: clampedInitial,
      firstDate: minDate,
      lastDate: now,
    );
    if (date == null || !mounted) return;
    final time = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.fromDateTime(_injectedAt),
    );
    if (!mounted) return;
    final picked = DateTime(
      date.year,
      date.month,
      date.day,
      time?.hour ?? _injectedAt.hour,
      time?.minute ?? _injectedAt.minute,
    );
    final saveNow = DateTime.now();
    // A future shot shifts the next reminder and hides from the level curve.
    setState(() => _injectedAt = picked.isAfter(saveNow) ? saveNow : picked);
  }

  Future<void> _save() async {
    if (_saving) return;
    final raw = _customDoseCtrl.text.trim().replaceAll(',', '.');
    final parsed = double.tryParse(raw);
    if (raw.isNotEmpty && (parsed == null || !parsed.isFinite || parsed <= 0 || parsed > 1000)) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(AppLocalizations.of(context)!.common_retry)),
      );
      return;
    }
    final dose = (parsed != null && parsed.isFinite && parsed > 0)
        ? parsed
        : _doseMg;
    setState(() => _saving = true);
    try {
      // Typo guard: 25 instead of 2.5 mg would be logged silently otherwise.
      final maxPreset = _med.presetDosesMg.reduce((a, b) => a > b ? a : b);
      if (dose > maxPreset * 1.5) {
        final l10n = AppLocalizations.of(context)!;
        final ok = await showDialog<bool>(
          context: context,
          builder: (ctx) => AlertDialog(
            title: Text('${formatDoseMg(dose)} mg?'),
            content: Text(
              '${_med.genericName}: ${formatDoseMg(_med.presetDosesMg.first)}'
              '–${formatDoseMg(maxPreset)} mg',
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(ctx, false),
                child: Text(l10n.common_cancel),
              ),
              FilledButton(
                onPressed: () => Navigator.pop(ctx, true),
                child: Text(l10n.common_save),
              ),
            ],
          ),
        );
        if (ok != true || !mounted) return;
      }
      HapticFeedback.mediumImpact();

      final notifier = ref.read(glpProvider.notifier);
      if (widget.existing != null) {
        await notifier.editShot(
          widget.existing!.copyWith(
            medicationId: _medicationId,
            brandLabel: _med.genericName,
            doseMg: dose,
            site: _site.key,
            injectedAt: _injectedAt,
            painLevel: Value(_painLevel),
            notes: _notesCtrl.text.trim(),
          ),
        );
      } else {
        await notifier.logShot(
          medicationId: _medicationId,
          brandLabel: _med.genericName,
          doseMg: dose,
          site: _site,
          injectedAt: _injectedAt,
          painLevel: _painLevel,
          notes: _notesCtrl.text.trim(),
          decrementPen: _decrementPen,
        );
        unawaited(ReviewPromptService.onShotLogged());
      }
      if (mounted) Navigator.pop(context, true);
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final glpState = ref.watch(glpProvider);
    final recommendedSite = GlpPharmacokinetics.recommendNextSite(
      glpState.shotRecords,
      isOral: _med.isOral,
    );
    final dateStr = DateFormat.yMMMd(
      Localizations.localeOf(context).toLanguageTag(),
    ).add_Hm().format(_injectedAt);

    return Padding(
      padding: EdgeInsets.only(
        bottom: MediaQuery.of(context).viewInsets.bottom,
      ),
      child: DraggableScrollableSheet(
        expand: false,
        initialChildSize: 0.86,
        maxChildSize: 0.94,
        minChildSize: 0.55,
        builder: (context, scrollController) {
          return Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 4, 14, 10),
                child: Row(
                  children: [
                    Container(
                      width: 36,
                      height: 36,
                      decoration: BoxDecoration(
                        color: AppColors.primary.withValues(alpha: 0.14),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: const Icon(
                        PhosphorIconsDuotone.syringe,
                        color: AppColors.primary,
                        size: 20,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        widget.existing != null
                            ? l10n.glp_editShotTitle
                            : l10n.glp_logShotTitle,
                        style: theme.textTheme.titleLarge?.copyWith(
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                    IconButton.filledTonal(
                      onPressed: () => Navigator.pop(context),
                      icon: const Icon(PhosphorIconsBold.x, size: 18),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: ListView(
                  controller: scrollController,
                  padding: const EdgeInsets.fromLTRB(20, 4, 20, 20),
                  children: [
                    Text(
                      l10n.glp_medicationLabel,
                      style: theme.textTheme.labelLarge?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 8),
                    LumiOptionGrid<String>(
                      columns: 2,
                      itemHeight: 46,
                      spacing: 8,
                      options: [
                        for (final med in GlpMedication.all)
                          LumiSelectOption<String>(
                            value: med.id,
                            label: localizedMedicationName(
                              med,
                              Localizations.localeOf(context).languageCode,
                            ),
                            dotColor: med.accentColor,
                          ),
                      ],
                      isSelected: (id) => id == _medicationId,
                      onSelected: (id) {
                        final med = GlpMedication.byId(id);
                        setState(() {
                          _medicationId = med.id;
                          _doseMg = med.presetDosesMg.first;
                          _customDoseCtrl.text = formatDoseMg(_doseMg);
                          if (med.isOral) {
                            _site = InjectionSite.oral;
                          } else if (_site == InjectionSite.oral) {
                            _site = InjectionSite.abdomenLeft;
                          }
                        });
                      },
                    ),
                    const SizedBox(height: 18),
                    Text(
                      l10n.glp_doseMgLabel,
                      style: theme.textTheme.labelLarge?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 8),
                    LumiOptionGrid<double>(
                      columns: 3,
                      itemHeight: 44,
                      spacing: 8,
                      options: [
                        for (final dose in _med.presetDosesMg)
                          LumiSelectOption<double>(
                            value: dose,
                            label: '${formatDoseMg(dose)} mg',
                          ),
                      ],
                      isSelected: (dose) => (_doseMg - dose).abs() < 0.001,
                      onSelected: (dose) {
                        setState(() {
                          _doseMg = dose;
                          _customDoseCtrl.text = formatDoseMg(dose);
                        });
                      },
                    ),
                    const SizedBox(height: 10),
                    TextField(
                      controller: _customDoseCtrl,
                      keyboardType: const TextInputType.numberWithOptions(
                        decimal: true,
                      ),
                      onChanged: (raw) {
                        final v = double.tryParse(
                          raw.trim().replaceAll(',', '.'),
                        );
                        if (v != null && v.isFinite && v > 0) {
                          setState(() => _doseMg = v);
                        }
                      },
                      decoration: InputDecoration(
                        labelText: l10n.glp_customDoseHint,
                        suffixText: 'mg',
                      ),
                    ),
                    const SizedBox(height: 18),
                    if (!_med.isOral) ...[
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Flexible(
                            child: Text(
                              l10n.glp_injectionSiteLabel,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: theme.textTheme.labelLarge?.copyWith(
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Flexible(
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 8,
                                vertical: 3,
                              ),
                              decoration: BoxDecoration(
                                color: AppColors.primary.withValues(alpha: 0.12),
                                borderRadius: BorderRadius.circular(10),
                              ),
                              child: Text(
                                '${l10n.glp_recommended}: ${localizedSiteName(l10n, recommendedSite)}',
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: theme.textTheme.labelSmall?.copyWith(
                                  color: AppColors.primary,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      GridView(
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        gridDelegate:
                            const SliverGridDelegateWithFixedCrossAxisCount(
                              crossAxisCount: 2,
                              mainAxisExtent: 48,
                              mainAxisSpacing: 8,
                              crossAxisSpacing: 8,
                            ),
                        children: [
                          for (final site in InjectionSite.subcutaneousSites)
                            InkWell(
                              onTap: () {
                                HapticFeedback.selectionClick();
                                setState(() => _site = site);
                              },
                              borderRadius: BorderRadius.circular(14),
                              child: Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 12,
                                ),
                                decoration: BoxDecoration(
                                  color: _site == site
                                      ? AppColors.primary.withValues(
                                        alpha: 0.14,
                                      )
                                      : cs.surfaceContainerHigh,
                                  borderRadius: BorderRadius.circular(14),
                                  border: Border.all(
                                    color: _site == site
                                        ? AppColors.primary
                                        : (site == recommendedSite
                                            ? AppColors.primary.withValues(
                                              alpha: 0.45,
                                            )
                                            : Colors.transparent),
                                    width: _site == site ? 2 : 1,
                                  ),
                                ),
                                child: Row(
                                  children: [
                                    Icon(
                                      _site == site
                                          ? PhosphorIconsFill.checkCircle
                                          : PhosphorIconsRegular.circle,
                                      size: 16,
                                      color: _site == site
                                          ? AppColors.primary
                                          : cs.onSurface.withValues(
                                            alpha: 0.45,
                                          ),
                                    ),
                                    const SizedBox(width: 8),
                                    Expanded(
                                      child: Text(
                                        localizedSiteName(l10n, site),
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: theme.textTheme.labelMedium
                                            ?.copyWith(
                                              fontWeight: _site == site
                                                  ? FontWeight.w700
                                                  : FontWeight.w500,
                                            ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                        ],
                      ),
                      const SizedBox(height: 16),
                    ],
                    LumiSectionCard(
                      accentColor: AppColors.primary,
                      padding: EdgeInsets.zero,
                      child: ListTile(
                        leading: const Icon(
                          PhosphorIconsDuotone.calendarBlank,
                          color: AppColors.primary,
                        ),
                        title: Text(l10n.glp_dateTimeLabel),
                        trailing: Text(
                          dateStr,
                          style: theme.textTheme.labelLarge?.copyWith(
                            color: AppColors.primary,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        onTap: _pickDateTime,
                      ),
                    ),
                    const SizedBox(height: 14),
                    if (widget.existing == null)
                      SwitchListTile(
                        contentPadding: EdgeInsets.zero,
                        title: Text(l10n.glp_decrementPenLabel),
                        value: _decrementPen,
                        onChanged: (v) => setState(() => _decrementPen = v),
                      ),
                    const SizedBox(height: 8),
                    TextField(
                      controller: _notesCtrl,
                      maxLines: 2,
                      decoration: InputDecoration(
                        labelText: l10n.glp_notesOptionalLabel,
                      ),
                    ),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 8, 20, 20),
                child: SizedBox(
                  width: double.infinity,
                  child: FilledButton(
                    onPressed: _saving ? null : _save,
                    style: FilledButton.styleFrom(
                      backgroundColor: AppColors.primary,
                      foregroundColor: Colors.white,
                      minimumSize: const Size.fromHeight(54),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
                    ),
                    child: Text(
                      l10n.common_save,
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}
