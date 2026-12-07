import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../core/theme/app_colors.dart';
import 'lumi_art_card.dart';

class LumiSelectOption<T> {
  final T value;
  final String label;
  final String? subtitle;
  final Color? dotColor;

  const LumiSelectOption({
    required this.value,
    required this.label,
    this.subtitle,
    this.dotColor,
  });
}

/// Single-row structured segmented selector bar (zero ragged ChoiceChip wraps).
/// Ideal for the 7-day weekday bar (`Pzt..Paz`) and 5-option pen dose bar (`4..10`).
class LumiSegmentedSelector<T> extends StatelessWidget {
  final List<LumiSelectOption<T>> options;
  final T selected;
  final ValueChanged<T> onSelected;
  final double height;
  final Color accentColor;

  const LumiSegmentedSelector({
    super.key,
    required this.options,
    required this.selected,
    required this.onSelected,
    this.height = 44,
    this.accentColor = AppColors.primary,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final isDark = theme.brightness == Brightness.dark;

    return Container(
      height: height,
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color:
            isDark
                ? const Color(0xFF0C141E)
                : const Color(0xFFEBE5DB),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: lumiCardBorder(context)),
      ),
      child: Row(
        children: [
          for (final opt in options)
            Expanded(
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: () {
                  HapticFeedback.selectionClick();
                  onSelected(opt.value);
                },
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 180),
                  curve: Curves.easeOutCubic,
                  alignment: Alignment.center,
                  padding: const EdgeInsets.symmetric(horizontal: 2),
                  decoration: BoxDecoration(
                    color:
                        opt.value == selected
                            ? accentColor
                            : Colors.transparent,
                    borderRadius: BorderRadius.circular(12),
                    boxShadow:
                        opt.value == selected
                            ? [
                              BoxShadow(
                                color: accentColor.withValues(alpha: 0.28),
                                blurRadius: 8,
                                offset: const Offset(0, 2),
                              ),
                            ]
                            : null,
                  ),
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text(
                      opt.label,
                      maxLines: 1,
                      style: theme.textTheme.labelMedium?.copyWith(
                        color:
                            opt.value == selected
                                ? Colors.white
                                : cs.onSurface.withValues(alpha: 0.72),
                        fontWeight:
                            opt.value == selected
                                ? FontWeight.w800
                                : FontWeight.w600,
                        fontFeatures: const [FontFeature.tabularFigures()],
                      ),
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

/// Crisp uniform multi-column option grid replacing scattered `Wrap` ChoiceChips.
/// Every cell has identical width and clean emerald active framing.
class LumiOptionGrid<T> extends StatelessWidget {
  final List<LumiSelectOption<T>> options;
  final bool Function(T value) isSelected;
  final ValueChanged<T> onSelected;
  final int columns;
  final double itemHeight;
  final double spacing;

  const LumiOptionGrid({
    super.key,
    required this.options,
    required this.isSelected,
    required this.onSelected,
    this.columns = 3,
    this.itemHeight = 44,
    this.spacing = 8,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final rowCount = (options.length / columns).ceil();

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        for (var r = 0; r < rowCount; r++) ...[
          if (r > 0) SizedBox(height: spacing),
          Row(
            children: [
              for (var c = 0; c < columns; c++) ...[
                if (c > 0) SizedBox(width: spacing),
                Expanded(
                  child: () {
                    final idx = r * columns + c;
                    if (idx >= options.length) return const SizedBox.shrink();
                    final opt = options[idx];
                    final selected = isSelected(opt.value);
                    final accent = opt.dotColor ?? AppColors.primary;
                    return Material(
                      color: Colors.transparent,
                      child: InkWell(
                        onTap: () {
                          HapticFeedback.selectionClick();
                          onSelected(opt.value);
                        },
                        borderRadius: BorderRadius.circular(14),
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 160),
                          curve: Curves.easeOutCubic,
                          height: itemHeight,
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 6,
                          ),
                          decoration: BoxDecoration(
                            color:
                                selected
                                    ? accent.withValues(alpha: 0.14)
                                    : lumiCardSurface(context),
                            borderRadius: BorderRadius.circular(14),
                            border: Border.all(
                              color:
                                  selected ? accent : lumiCardBorder(context),
                              width: selected ? 1.6 : 1,
                            ),
                          ),
                          child:
                              opt.subtitle != null
                                  ? Row(
                                    children: [
                                      if (opt.dotColor != null) ...[
                                        Container(
                                          width: 8,
                                          height: 8,
                                          decoration: BoxDecoration(
                                            color: opt.dotColor,
                                            shape: BoxShape.circle,
                                          ),
                                        ),
                                        const SizedBox(width: 8),
                                      ],
                                      Expanded(
                                        child: Column(
                                          mainAxisAlignment:
                                              MainAxisAlignment.center,
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                            Text(
                                              opt.label,
                                              maxLines: 1,
                                              overflow: TextOverflow.ellipsis,
                                              style: theme
                                                  .textTheme
                                                  .labelMedium
                                                  ?.copyWith(
                                                    color:
                                                        selected
                                                            ? accent
                                                            : cs.onSurface,
                                                    fontWeight: FontWeight.w800,
                                                  ),
                                            ),
                                            const SizedBox(height: 1),
                                            Text(
                                              opt.subtitle!,
                                              maxLines: 1,
                                              overflow: TextOverflow.ellipsis,
                                              style: theme.textTheme.labelSmall
                                                  ?.copyWith(
                                                    fontSize: 10.5,
                                                    color: cs.onSurface
                                                        .withValues(
                                                          alpha: 0.58,
                                                        ),
                                                  ),
                                            ),
                                          ],
                                        ),
                                      ),
                                    ],
                                  )
                                  : Center(
                                    child: FittedBox(
                                      fit: BoxFit.scaleDown,
                                      child: Text(
                                        opt.label,
                                        maxLines: 1,
                                        style: theme.textTheme.labelMedium
                                            ?.copyWith(
                                              color:
                                                  selected
                                                      ? accent
                                                      : cs.onSurface,
                                              fontWeight:
                                                  selected
                                                      ? FontWeight.w800
                                                      : FontWeight.w600,
                                              fontFeatures: const [
                                                FontFeature.tabularFigures(),
                                              ],
                                            ),
                                      ),
                                    ),
                                  ),
                        ),
                      ),
                    );
                  }(),
                ),
              ],
            ],
          ),
        ],
      ],
    );
  }
}
