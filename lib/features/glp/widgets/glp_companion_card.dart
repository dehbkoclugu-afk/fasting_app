import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:phosphor_flutter/phosphor_flutter.dart';
import 'package:fasting_app/l10n/generated/app_localizations.dart';

import '../../../core/theme/app_colors.dart';
import '../../../data/database/app_database.dart';
import 'lumi_art_card.dart';

enum GlpCompanionMood {
  happy,
  celebrate,
  thirsty,
  hungry,
  resting,
  shotDay;

  String get assetPath => switch (this) {
    GlpCompanionMood.happy => 'assets/mascot/companion_happy.webp',
    GlpCompanionMood.celebrate => 'assets/mascot/companion_celebrate.webp',
    GlpCompanionMood.thirsty => 'assets/mascot/companion_thirsty.webp',
    GlpCompanionMood.hungry => 'assets/mascot/companion_hungry.webp',
    GlpCompanionMood.resting => 'assets/mascot/companion_resting.webp',
    GlpCompanionMood.shotDay => 'assets/mascot/companion_shot_day.webp',
  };

  Color get accentColor => switch (this) {
    GlpCompanionMood.happy => AppColors.primary,
    GlpCompanionMood.celebrate => AppColors.fiberGreen,
    GlpCompanionMood.thirsty => AppColors.tertiary,
    GlpCompanionMood.hungry => AppColors.secondary,
    GlpCompanionMood.resting => AppColors.levelViolet,
    GlpCompanionMood.shotDay => AppColors.primary,
  };

  String message(AppLocalizations l10n) => switch (this) {
    GlpCompanionMood.happy => l10n.glp_companionHappy,
    GlpCompanionMood.celebrate => l10n.glp_companionCelebrate,
    GlpCompanionMood.thirsty => l10n.glp_companionThirsty,
    GlpCompanionMood.hungry => l10n.glp_companionHungry,
    GlpCompanionMood.resting => l10n.glp_companionResting,
    GlpCompanionMood.shotDay => l10n.glp_companionShotDay,
  };

  /// Pure mood resolver driven by live GLP-1 schedule, symptoms, hydration & protein.
  static GlpCompanionMood resolve({
    required bool hasLoggedShot,
    required bool isShotDue,
    required double waterProgress,
    required double proteinProgress,
    SymptomLog? todaySymptom,
  }) {
    if (!hasLoggedShot || isShotDue) {
      return GlpCompanionMood.shotDay;
    }
    if (todaySymptom != null &&
        (todaySymptom.nausea >= 2 ||
            todaySymptom.fatigue >= 2 ||
            todaySymptom.reflux >= 2 ||
            todaySymptom.constipation >= 2 ||
            todaySymptom.headache >= 2)) {
      return GlpCompanionMood.resting;
    }
    if (waterProgress >= 0.8 && proteinProgress >= 0.8) {
      return GlpCompanionMood.celebrate;
    }
    if (waterProgress < 0.4) {
      return GlpCompanionMood.thirsty;
    }
    if (proteinProgress < 0.4) {
      return GlpCompanionMood.hungry;
    }
    return GlpCompanionMood.happy;
  }
}

/// Interactive animated Lumi wellness companion sprite with gentle breathing
/// motion, tap-to-bounce haptic feedback, and automatic reduced-motion support.
class GlpCompanionAvatar extends StatefulWidget {
  final GlpCompanionMood mood;
  final double size;
  final VoidCallback? onTap;

  const GlpCompanionAvatar({
    super.key,
    required this.mood,
    this.size = 108,
    this.onTap,
  });

  @override
  State<GlpCompanionAvatar> createState() => _GlpCompanionAvatarState();
}

class _GlpCompanionAvatarState extends State<GlpCompanionAvatar>
    with TickerProviderStateMixin {
  late final AnimationController _breathCtrl;
  late final AnimationController _tapCtrl;
  late final Animation<double> _breathScale;
  late final Animation<double> _breathOffset;
  late final Animation<double> _tapScale;

  @override
  void initState() {
    super.initState();
    _breathCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2600),
    );
    _breathScale = Tween<double>(begin: 1.0, end: 1.032).animate(
      CurvedAnimation(parent: _breathCtrl, curve: Curves.easeInOut),
    );
    _breathOffset = Tween<double>(begin: 0.0, end: -3.5).animate(
      CurvedAnimation(parent: _breathCtrl, curve: Curves.easeInOut),
    );

    _tapCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 320),
    );
    _tapScale = TweenSequence<double>([
      TweenSequenceItem(
        tween: Tween(begin: 1.0, end: 0.90)
            .chain(CurveTween(curve: Curves.easeOut)),
        weight: 30,
      ),
      TweenSequenceItem(
        tween: Tween(begin: 0.90, end: 1.08)
            .chain(CurveTween(curve: Curves.easeOutBack)),
        weight: 45,
      ),
      TweenSequenceItem(
        tween: Tween(begin: 1.08, end: 1.0)
            .chain(CurveTween(curve: Curves.easeInOut)),
        weight: 25,
      ),
    ]).animate(_tapCtrl);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final disableAnimations = MediaQuery.disableAnimationsOf(context);
    if (disableAnimations) {
      _breathCtrl.stop();
      _breathCtrl.value = 0;
    } else if (!_breathCtrl.isAnimating) {
      _breathCtrl.repeat(reverse: true);
    }
  }

  @override
  void dispose() {
    _breathCtrl.dispose();
    _tapCtrl.dispose();
    super.dispose();
  }

  void _handleTap() {
    HapticFeedback.lightImpact();
    if (!MediaQuery.disableAnimationsOf(context)) {
      _tapCtrl.forward(from: 0);
    }
    widget.onTap?.call();
  }

  @override
  Widget build(BuildContext context) {
    final accent = widget.mood.accentColor;
    return GestureDetector(
      onTap: _handleTap,
      behavior: HitTestBehavior.opaque,
      child: AnimatedBuilder(
        animation: Listenable.merge([_breathCtrl, _tapCtrl]),
        builder: (context, child) {
          final scale = _breathScale.value * _tapScale.value;
          return Transform.translate(
            offset: Offset(0, _breathOffset.value),
            child: Transform.scale(scale: scale, child: child),
          );
        },
        child: Container(
          width: widget.size,
          height: widget.size,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            gradient: RadialGradient(
              colors: [
                accent.withValues(alpha: 0.22),
                AppColors.levelViolet.withValues(alpha: 0.08),
                accent.withValues(alpha: 0.0),
              ],
              stops: const [0.15, 0.6, 1.0],
            ),
          ),
          child: AnimatedSwitcher(
            duration: const Duration(milliseconds: 280),
            switchInCurve: Curves.easeOutCubic,
            switchOutCurve: Curves.easeInCubic,
            child: Image.asset(
              widget.mood.assetPath,
              key: ValueKey(widget.mood),
              width: widget.size,
              height: widget.size,
              fit: BoxFit.contain,
              errorBuilder: (_, __, ___) => Icon(
                Icons.pets_rounded,
                size: widget.size * 0.48,
                color: accent,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Expanded Lumi hero stage card featuring a 108px animated companion,
/// speech bubble, 3 live RPG status bars (Protein / Fiber / Water), and
/// a contextual one-tap CTA.
class GlpCompanionCard extends StatelessWidget {
  final GlpCompanionMood mood;
  final double proteinProgress;
  final double fiberProgress;
  final double waterProgress;
  final String? actionLabel;
  final VoidCallback? onAction;

  const GlpCompanionCard({
    super.key,
    required this.mood,
    required this.proteinProgress,
    required this.fiberProgress,
    required this.waterProgress,
    this.actionLabel,
    this.onAction,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final accent = mood.accentColor;

    return Container(
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: lumiCardSurface(context),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: lumiCardBorder(context, accent)),
        boxShadow: lumiCardShadow(context, accent),
        gradient: LinearGradient(
          colors: [
            accent.withValues(alpha: 0.16),
            AppColors.levelViolet.withValues(alpha: 0.06),
            lumiCardSurface(context),
          ],
          begin: AlignmentDirectional.topStart,
          end: AlignmentDirectional.bottomEnd,
        ),
      ),
      padding: const EdgeInsets.fromLTRB(12, 14, 14, 14),
      child: Column(
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                GlpCompanionAvatar(mood: mood, size: 108, onTap: onAction),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Soft speech bubble
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 9,
                        ),
                        decoration: BoxDecoration(
                          color: cs.surface.withValues(alpha: 0.85),
                          borderRadius: const BorderRadiusDirectional.only(
                            topStart: Radius.circular(6),
                            topEnd: Radius.circular(16),
                            bottomStart: Radius.circular(16),
                            bottomEnd: Radius.circular(16),
                          ),
                          border: Border.all(
                            color: accent.withValues(alpha: 0.22),
                          ),
                        ),
                        child: Text(
                          mood.message(l10n),
                          style: theme.textTheme.bodySmall?.copyWith(
                            fontWeight: FontWeight.w600,
                            height: 1.32,
                            color: cs.onSurface,
                          ),
                        ),
                      ),
                      const SizedBox(height: 10),
                      // 3 Live RPG Status Bars (MeAgain Capy-inspired)
                      _RpgStatBar(
                        icon: PhosphorIconsFill.barbell,
                        color: AppColors.secondary,
                        progress: proteinProgress,
                        pctText: '${(proteinProgress * 100).round()}%',
                      ),
                      const SizedBox(height: 5),
                      _RpgStatBar(
                        icon: PhosphorIconsFill.leaf,
                        color: AppColors.fiberGreen,
                        progress: fiberProgress,
                        pctText: '${(fiberProgress * 100).round()}%',
                      ),
                      const SizedBox(height: 5),
                      _RpgStatBar(
                        icon: PhosphorIconsFill.drop,
                        color: AppColors.tertiary,
                        progress: waterProgress,
                        pctText: '${(waterProgress * 100).round()}%',
                      ),
                    ],
                  ),
                ),
              ],
            ),
            if (actionLabel != null && onAction != null) ...[
              const SizedBox(height: 10),
              SizedBox(
                width: double.infinity,
                child: FilledButton.tonal(
                  onPressed: onAction,
                  style: FilledButton.styleFrom(
                    backgroundColor: accent.withValues(alpha: 0.14),
                    foregroundColor: accent,
                    minimumSize: const Size(0, 38),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 8,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                  child: Text(
                    actionLabel!,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.labelLarge?.copyWith(
                      color: accent,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ),
            ],
          ],
        ),
    );
  }
}

class _RpgStatBar extends StatelessWidget {
  final IconData icon;
  final Color color;
  final double progress;
  final String pctText;

  const _RpgStatBar({
    required this.icon,
    required this.color,
    required this.progress,
    required this.pctText,
  });

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final clamped = progress.clamp(0.0, 1.0);
    return Row(
      children: [
        Icon(icon, size: 13, color: color),
        const SizedBox(width: 6),
        Expanded(
          child: ClipRRect(
            borderRadius: BorderRadius.circular(6),
            child: LinearProgressIndicator(
              value: clamped,
              minHeight: 7,
              backgroundColor: color.withValues(alpha: 0.14),
              valueColor: AlwaysStoppedAnimation(color),
            ),
          ),
        ),
        const SizedBox(width: 6),
        SizedBox(
          width: 34,
          child: Text(
            pctText,
            textAlign: TextAlign.end,
            style: Theme.of(context).textTheme.labelSmall?.copyWith(
              fontSize: 10,
              fontWeight: FontWeight.w700,
              color: cs.onSurface.withValues(alpha: 0.68),
              fontFeatures: const [FontFeature.tabularFigures()],
            ),
          ),
        ),
      ],
    );
  }
}
