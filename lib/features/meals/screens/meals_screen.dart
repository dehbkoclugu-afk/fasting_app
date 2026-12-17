import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:phosphor_flutter/phosphor_flutter.dart';
import 'package:fasting_app/l10n/generated/app_localizations.dart';
import '../../../core/config/build_config.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../shared/widgets/glass_card.dart';
import '../../../shared/widgets/section_header.dart';
import '../../glp/widgets/lumi_art_card.dart';
import '../providers/meal_provider.dart';
import '../widgets/add_meal_sheet.dart';
import '../../paywall/providers/subscription_provider.dart';

class MealsScreen extends ConsumerWidget {
  const MealsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final mealState = ref.watch(mealProvider);
    final isPremium = ref.watch(isPremiumProvider);
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context)!;

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.tab_meals),
        actions: [
          Padding(
            padding: const EdgeInsetsDirectional.only(end: 14),
            child: FilledButton.icon(
              onPressed: () => _showAddMealSheet(context),
              icon: const Icon(PhosphorIconsBold.plus, size: 15),
              label: Text(l10n.meals_addMeal),
              style: FilledButton.styleFrom(
                backgroundColor: AppColors.primary,
                foregroundColor: Colors.white,
                minimumSize: const Size(0, 36),
                padding: const EdgeInsets.symmetric(horizontal: 14),
              ),
            ),
          ),
        ],
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: AppSpacing.screenPadding.copyWith(bottom: 48),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 8),
              // Unified GLP-1 Nutrition Ring Summary Hero (no duplicate Bento grid!)
              LumiSectionCard(
                accentColor: AppColors.primary,
                child: Column(
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: _NutritionRingMetric(
                            label: l10n.meals_protein,
                            value: '${mealState.totalProtein.toStringAsFixed(0)}g',
                            target: '/ ${mealState.proteinGoal}g',
                            progress: mealState.proteinProgress,
                            color: AppColors.secondary,
                          ),
                        ),
                        Container(
                          width: 1,
                          height: 76,
                          color: lumiCardBorder(context),
                        ),
                        Expanded(
                          child: _NutritionRingMetric(
                            label: l10n.glp_fiberLabel,
                            value: '${mealState.totalFiber.toStringAsFixed(0)}g',
                            target: '/ ${mealState.fiberGoal}g',
                            progress: mealState.fiberProgress,
                            color: AppColors.fiberGreen,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 14),
                    Divider(height: 1, color: lumiCardBorder(context)),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Expanded(
                          child: _CompactMacroStat(
                            label: l10n.meals_calories,
                            value:
                                '${mealState.totalCalories} / ${mealState.calorieGoal}',
                            color: AppColors.primary,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: _CompactMacroStat(
                            label: l10n.meals_fat,
                            value:
                                '${mealState.totalFat.toStringAsFixed(0)}g / 60g',
                            color: AppColors.levelViolet,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              if (BuildConfig.isFoodScanEnabled) ...[
                const SizedBox(height: 12),
                LumiArtCard(
                  assetPath: 'assets/lumi_cards/card_protein.webp',
                  accentColor: AppColors.primary,
                  minHeight: 132,
                  artReserveWidth: 132,
                  padding: const EdgeInsets.all(16),
                  onTap: () => context.push('/food-scan'),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        l10n.foodScan_scanCta,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        l10n.foodScan_scanCtaDesc,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: theme.colorScheme.onSurface.withValues(
                            alpha: 0.70,
                          ),
                        ),
                      ),
                      const SizedBox(height: 10),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 6,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.primary,
                          borderRadius: BorderRadius.circular(999),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              isPremium
                                  ? PhosphorIcons.camera(
                                    PhosphorIconsStyle.fill,
                                  )
                                  : PhosphorIcons.lockKey(
                                    PhosphorIconsStyle.fill,
                                  ),
                              color: Colors.white,
                              size: 14,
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
              const SizedBox(height: 20),

              // Today's meals from DB
              SectionHeader(title: l10n.meals_todayMeals),
              if (mealState.meals.isEmpty)
                LumiArtCard(
                  assetPath: 'assets/lumi_cards/card_fiber.webp',
                  accentColor: AppColors.fiberGreen,
                  minHeight: 118,
                  artReserveWidth: 116,
                  onTap: () => (isPremium && BuildConfig.isFoodScanEnabled)
                      ? context.push('/food-scan')
                      : _showAddMealSheet(context),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Icon(
                        PhosphorIcons.bowlFood(PhosphorIconsStyle.fill),
                        color: AppColors.fiberGreen,
                        size: 22,
                      ),
                      const SizedBox(height: 6),
                      Text(
                        l10n.meals_noMeals,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.titleSmall?.copyWith(
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        (isPremium && BuildConfig.isFoodScanEnabled)
                            ? l10n.foodScan_scanCta
                            : l10n.meals_addMeal,
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: AppColors.primary,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                  ),
                )
              else
                ...mealState.meals.map((meal) {
                  final mealIcon = _getMealIcon(meal.mealType);
                  final mealColor = _getMealColor(meal.mealType);
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: Dismissible(
                      key: Key('meal_${meal.id}'),
                      direction: DismissDirection.endToStart,
                      background: Container(
                        alignment: Alignment.centerRight,
                        padding: const EdgeInsets.only(right: 20),
                        decoration: BoxDecoration(
                          color: Colors.red.withValues(alpha: 0.1),
                          borderRadius: AppSpacing.borderRadiusMd,
                        ),
                        child: const Icon(Icons.delete, color: Colors.red),
                      ),
                      onDismissed: (_) {
                        ref.read(mealProvider.notifier).removeMeal(meal.id);
                      },
                      child: _buildMealItem(
                        context,
                        time:
                            '${meal.dateTime_.hour.toString().padLeft(2, '0')}:${meal.dateTime_.minute.toString().padLeft(2, '0')}',
                        name: meal.name,
                        description:
                            '${l10n.meals_protein} ${meal.protein.toStringAsFixed(0)}g · ${l10n.glp_fiberShort} ${meal.fiber.toStringAsFixed(0)}g · ${l10n.meals_carbs} ${meal.carbs.toStringAsFixed(0)}g · ${l10n.meals_fat} ${meal.fat.toStringAsFixed(0)}g',
                        calories: meal.calories,
                        icon: mealIcon,
                        color: mealColor,
                      ),
                    ),
                  );
                }),

              const SizedBox(height: 24),

              // Suggestions
              SectionHeader(title: l10n.meals_breakfastSuggestions),
              SizedBox(
                // Matches the 184 px recipe card so it is not squeezed.
                height: 184,
                child: ListView(
                  scrollDirection: Axis.horizontal,
                  children: [
                    _buildRecipeCard(
                      context,
                      l10n.recipe_oatSmoothie,
                      '16g ${l10n.meals_protein} · 7g ${l10n.glp_fiberShort}',
                      'assets/lumi_cards/sprite_fiber.webp',
                      onTap: () => _quickAddRecipe(
                        context,
                        ref,
                        name: l10n.recipe_oatSmoothie,
                        calories: 320,
                        protein: 16,
                        fiber: 7,
                        carbs: 46,
                        fat: 8,
                      ),
                    ),
                    const SizedBox(width: 12),
                    _buildRecipeCard(
                      context,
                      l10n.recipe_avocadoToast,
                      '22g ${l10n.meals_protein} · 7g ${l10n.glp_fiberShort}',
                      'assets/lumi_cards/sprite_protein.webp',
                      onTap: () => _quickAddRecipe(
                        context,
                        ref,
                        name: l10n.recipe_avocadoToast,
                        calories: 390,
                        protein: 22,
                        fiber: 7,
                        carbs: 30,
                        fat: 18,
                      ),
                    ),
                    const SizedBox(width: 12),
                    _buildRecipeCard(
                      context,
                      l10n.recipe_yogurtBowl,
                      '20g ${l10n.meals_protein} · 4g ${l10n.glp_fiberShort}',
                      'assets/mascot/companion_hungry.webp',
                      onTap: () => _quickAddRecipe(
                        context,
                        ref,
                        name: l10n.recipe_yogurtBowl,
                        calories: 240,
                        protein: 20,
                        fiber: 4,
                        carbs: 24,
                        fat: 6,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
            ],
          ),
        ),
      ),
    );
  }

  void _showAddMealSheet(BuildContext context) {
    showModalBottomSheet(
      context: context,
      useRootNavigator: true,
      isScrollControlled: true,
      showDragHandle: true,
      useSafeArea: true,
      backgroundColor: Theme.of(context).colorScheme.surface,
      clipBehavior: Clip.antiAlias,
      builder: (_) => const AddMealSheet(),
    );
  }

  IconData _getMealIcon(String mealType) {
    switch (mealType) {
      case 'breakfast':
        return PhosphorIcons.sun(PhosphorIconsStyle.fill);
      case 'lunch':
        return PhosphorIcons.sun(PhosphorIconsStyle.fill);
      case 'dinner':
        return PhosphorIcons.moon(PhosphorIconsStyle.fill);
      case 'snack':
        return PhosphorIcons.cookie(PhosphorIconsStyle.fill);
      default:
        return PhosphorIcons.forkKnife(PhosphorIconsStyle.fill);
    }
  }

  Color _getMealColor(String mealType) {
    switch (mealType) {
      case 'breakfast':
        return Colors.orange;
      case 'lunch':
        return Colors.orange;
      case 'dinner':
        return AppColors.primary;
      case 'snack':
        return Colors.brown;
      default:
        return AppColors.primary;
    }
  }

  Widget _buildMealItem(
    BuildContext context, {
    required String time,
    required String name,
    required String description,
    required int calories,
    required IconData icon,
    required Color color,
  }) {
    final theme = Theme.of(context);
    return GlassCard(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icon, color: color, size: 20),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(name, style: theme.textTheme.titleSmall),
                Text(
                  description,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: theme.colorScheme.onSurface.withValues(alpha: 0.5),
                  ),
                ),
              ],
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                '$calories kcal',
                style: theme.textTheme.labelMedium?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
              ),
              Text(
                time,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: theme.colorScheme.onSurface.withValues(alpha: 0.4),
                  fontSize: 11,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Future<void> _quickAddRecipe(
    BuildContext context,
    WidgetRef ref, {
    required String name,
    required int calories,
    required double protein,
    required double fiber,
    required double carbs,
    required double fat,
  }) async {
    final l10n = AppLocalizations.of(context)!;
    HapticFeedback.lightImpact();
    await ref
        .read(mealProvider.notifier)
        .addMeal(
          name: name,
          calories: calories,
          protein: protein,
          fiber: fiber,
          carbs: carbs,
          fat: fat,
          mealType: 'breakfast',
        );
    if (!context.mounted) return;
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(l10n.meals_added(name))));
  }

  Widget _buildRecipeCard(
    BuildContext context,
    String title,
    String cal,
    String artPath, {
    required VoidCallback onTap,
  }) {
    final theme = Theme.of(context);
    return SizedBox(
      width: 156,
      height: 184,
      child: Material(
        color: lumiCardSurface(context),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
          side: BorderSide(color: lumiCardBorder(context)),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(12, 12, 12, 4),
                  child: Image.asset(
                    artPath,
                    fit: BoxFit.contain,
                    alignment: Alignment.center,
                    filterQuality: FilterQuality.high,
                    errorBuilder: (_, __, ___) =>
                        ColoredBox(color: lumiCardSurface(context)),
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(11, 8, 11, 10),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.labelLarge?.copyWith(
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      cal,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _NutritionRingMetric extends StatelessWidget {
  final String label;
  final String value;
  final String target;
  final double progress;
  final Color color;

  const _NutritionRingMetric({
    required this.label,
    required this.value,
    required this.target,
    required this.progress,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final clamped = progress.clamp(0.0, 1.0);
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 6),
      child: Row(
        children: [
          SizedBox(
            width: 54,
            height: 54,
            child: Stack(
              alignment: Alignment.center,
              children: [
                CircularProgressIndicator(
                  value: clamped,
                  strokeWidth: 5.5,
                  strokeCap: StrokeCap.round,
                  backgroundColor: color.withValues(alpha: 0.14),
                  valueColor: AlwaysStoppedAnimation(color),
                ),
                Text(
                  '${(clamped * 100).round()}%',
                  style: theme.textTheme.labelSmall?.copyWith(
                    fontSize: 10.5,
                    fontWeight: FontWeight.w800,
                    color: color,
                    fontFeatures: const [FontFeature.tabularFigures()],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.labelSmall?.copyWith(
                    color: color,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  value,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w800,
                    fontFeatures: const [FontFeature.tabularFigures()],
                  ),
                ),
                Text(
                  target,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.labelSmall?.copyWith(
                    color: cs.onSurface.withValues(alpha: 0.55),
                    fontFeatures: const [FontFeature.tabularFigures()],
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

class _CompactMacroStat extends StatelessWidget {
  final String label;
  final String value;
  final Color color;

  const _CompactMacroStat({
    required this.label,
    required this.value,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    return Row(
      children: [
        Container(
          width: 8,
          height: 8,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: theme.textTheme.labelSmall?.copyWith(
                  color: cs.onSurface.withValues(alpha: 0.58),
                ),
              ),
              Text(
                value,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: theme.textTheme.labelLarge?.copyWith(
                  fontWeight: FontWeight.w800,
                  fontFeatures: const [FontFeature.tabularFigures()],
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
