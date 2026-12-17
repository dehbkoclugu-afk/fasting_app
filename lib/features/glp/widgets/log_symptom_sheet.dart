import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:phosphor_flutter/phosphor_flutter.dart';
import 'package:fasting_app/l10n/generated/app_localizations.dart';

import '../../../core/theme/app_colors.dart';
import '../../../data/database/app_database.dart';
import '../providers/glp_provider.dart';
import 'lumi_art_card.dart';

class LogSymptomSheet extends ConsumerStatefulWidget {
  final SymptomLog? existing;

  const LogSymptomSheet({super.key, this.existing});

  @override
  ConsumerState<LogSymptomSheet> createState() => _LogSymptomSheetState();
}

class _LogSymptomSheetState extends ConsumerState<LogSymptomSheet> {
  late int _nausea;
  late int _fatigue;
  late int _constipation;
  late int _reflux;
  late int _headache;
  late int _foodNoise;
  late int _appetite;
  late DateTime _loggedAt;
  late TextEditingController _notesCtrl;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    final e = widget.existing;
    _nausea = e?.nausea ?? 0;
    _fatigue = e?.fatigue ?? 0;
    _constipation = e?.constipation ?? 0;
    _reflux = e?.reflux ?? 0;
    _headache = e?.headache ?? 0;
    _foodNoise = e?.foodNoise ?? 1;
    _appetite = e?.appetite ?? 2;
    _loggedAt = e?.loggedAt ?? DateTime.now();
    _notesCtrl = TextEditingController(text: e?.notes ?? '');
  }

  @override
  void dispose() {
    _notesCtrl.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (_saving) return;
    setState(() => _saving = true);
    try {
      HapticFeedback.mediumImpact();
      await ref
          .read(glpProvider.notifier)
          .logSymptoms(
            loggedAt: _loggedAt,
            nausea: _nausea,
            fatigue: _fatigue,
            constipation: _constipation,
            reflux: _reflux,
            headache: _headache,
            foodNoise: _foodNoise,
            appetite: _appetite,
            notes: _notesCtrl.text.trim(),
            existingId: widget.existing?.id,
          );
      if (!mounted) return;
      // Any side effect rated at the top of the scale gets a safety prompt
      // before the sheet closes. The app is not a medical device; this only
      // points the user to their prescriber and the label's urgent signs.
      final severe = [_nausea, _fatigue, _constipation, _reflux, _headache]
          .any((v) => v >= 3);
      if (severe) {
        final l10n = AppLocalizations.of(context)!;
        await showDialog<void>(
          context: context,
          builder: (context) => AlertDialog(
            icon: const Icon(
              PhosphorIconsDuotone.warningCircle,
              color: AppColors.error,
            ),
            title: Text(l10n.glp_redFlagTitle),
            content: Text(l10n.glp_redFlagBody),
            actions: [
              FilledButton(
                onPressed: () => Navigator.pop(context),
                child: Text(l10n.common_ok),
              ),
            ],
          ),
        );
        if (!mounted) return;
      }
      Navigator.pop(context, true);
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);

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
                        color: AppColors.levelViolet.withValues(alpha: 0.14),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: const Icon(
                        PhosphorIconsDuotone.heartbeat,
                        color: AppColors.levelViolet,
                        size: 20,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        l10n.glp_symptomCheckInTitle,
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
                    _ScaleCard(
                      title: l10n.glp_foodNoiseLabel,
                      subtitle: l10n.glp_foodNoiseHint,
                      value: _foodNoise,
                      max: 5,
                      color: AppColors.levelViolet,
                      onChanged: (v) => setState(() => _foodNoise = v),
                    ),
                    const SizedBox(height: 12),
                    _ScaleCard(
                      title: l10n.glp_appetiteLabel,
                      subtitle: l10n.glp_appetiteHint,
                      value: _appetite,
                      max: 5,
                      color: AppColors.secondary,
                      onChanged: (v) => setState(() => _appetite = v),
                    ),
                    const SizedBox(height: 18),
                    Text(
                      l10n.glp_sideEffectsTitle,
                      style: theme.textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 10),
                    _SeverityRow(
                      label: l10n.glp_symptomNausea,
                      value: _nausea,
                      l10n: l10n,
                      onChanged: (v) => setState(() => _nausea = v),
                    ),
                    _SeverityRow(
                      label: l10n.glp_symptomFatigue,
                      value: _fatigue,
                      l10n: l10n,
                      onChanged: (v) => setState(() => _fatigue = v),
                    ),
                    _SeverityRow(
                      label: l10n.glp_symptomConstipation,
                      value: _constipation,
                      l10n: l10n,
                      onChanged: (v) => setState(() => _constipation = v),
                    ),
                    _SeverityRow(
                      label: l10n.glp_symptomReflux,
                      value: _reflux,
                      l10n: l10n,
                      onChanged: (v) => setState(() => _reflux = v),
                    ),
                    _SeverityRow(
                      label: l10n.glp_symptomHeadache,
                      value: _headache,
                      l10n: l10n,
                      onChanged: (v) => setState(() => _headache = v),
                    ),
                    const SizedBox(height: 12),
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

class _ScaleCard extends StatelessWidget {
  final String title;
  final String subtitle;
  final int value;
  final int max;
  final Color color;
  final ValueChanged<int> onChanged;

  const _ScaleCard({
    required this.title,
    required this.subtitle,
    required this.value,
    required this.max,
    required this.color,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return LumiSectionCard(
      accentColor: color,
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 8),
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
                      title,
                      style: theme.textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    Text(
                      subtitle,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: theme.colorScheme.onSurface.withValues(
                          alpha: 0.65,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 4,
                ),
                decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.14),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Text(
                  '$value/$max',
                  style: theme.textTheme.titleSmall?.copyWith(
                    color: color,
                    fontWeight: FontWeight.w800,
                    fontFeatures: const [FontFeature.tabularFigures()],
                  ),
                ),
              ),
            ],
          ),
          Slider(
            value: value.toDouble().clamp(0, max.toDouble()),
            min: 0,
            max: max.toDouble(),
            divisions: max,
            activeColor: color,
            onChanged: (v) {
              HapticFeedback.selectionClick();
              onChanged(v.round());
            },
          ),
        ],
      ),
    );
  }
}

class _SeverityRow extends StatelessWidget {
  final String label;
  final int value;
  final AppLocalizations l10n;
  final ValueChanged<int> onChanged;

  const _SeverityRow({
    required this.label,
    required this.value,
    required this.l10n,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final labels = [
      l10n.glp_sevNone,
      l10n.glp_sevMild,
      l10n.glp_sevModerate,
      l10n.glp_sevSevere,
    ];
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(
        children: [
          SizedBox(
            width: 112,
            child: Text(
              label,
              style: theme.textTheme.bodyMedium?.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          Expanded(
            child: Row(
              children: List.generate(4, (i) {
                final selected = value == i;
                final activeColor = switch (i) {
                  0 => AppColors.primary,
                  1 => AppColors.fiberGreen,
                  2 => AppColors.warning,
                  _ => AppColors.error,
                };
                return Expanded(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 2),
                    child: InkWell(
                      onTap: () {
                        HapticFeedback.selectionClick();
                        onChanged(i);
                      },
                      borderRadius: BorderRadius.circular(10),
                      child: Container(
                        padding: const EdgeInsets.symmetric(vertical: 8),
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          color: selected
                              ? activeColor.withValues(alpha: 0.18)
                              : theme.colorScheme.surfaceContainerHigh,
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(
                            color: selected ? activeColor : Colors.transparent,
                          ),
                        ),
                        child: Text(
                          labels[i],
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: theme.textTheme.labelSmall?.copyWith(
                            fontWeight: selected
                                ? FontWeight.w700
                                : FontWeight.w500,
                            color: selected ? activeColor : null,
                          ),
                        ),
                      ),
                    ),
                  ),
                );
              }),
            ),
          ),
        ],
      ),
    );
  }
}
