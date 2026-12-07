import 'package:flutter/material.dart';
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
      appBar: AppBar(title: Text(l10n.meals_title)),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: AppSpacing.screenPadding.copyWith(bottom: 48),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 8),
              if (BuildConfig.isFoodScanEnabled) ...[
                LumiArtCard(
                  assetPath: 'assets/lumi_cards/card_protein.webp',
                  accentColor: AppColors.primary,
                  minHeight: 168,
                  artReserveWidth: 132,
                  padding: const EdgeInsets.all(18),
                  onTap: () => context.push('/food-scan'),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        l10n.meals_title,
                        style: theme.textTheme.headlineSmall?.copyWith(
                          fontWeight: FontWeight.w800,
                          letterSpacing: -.45,
                        ),
                      ),
                      const SizedBox(height: 5),
                      Text(
                        l10n.foodScan_scanCtaDesc,
                        maxLines: 3,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: theme.colorScheme.onSurface.withValues(
                            alpha: 0.72,
                          ),
                          height: 1.25,
                        ),
                      ),
                      const SizedBox(height: 12),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 13,
                          vertical: 8,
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
                              size: 16,
                            ),
                            const SizedBox(width: 5),
                            Flexible(
                              child: Text(
                                l10n.foodScan_scanCta,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: theme.textTheme.labelMedium?.copyWith(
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
                const SizedBox(height: 10),
              ],
              LumiArtCard(
                assetPath: 'assets/lumi_cards/card_lumi_hungry.webp',
                accentColor: AppColors.secondary,
                minHeight: 92,
                artReserveWidth: 104,
                onTap: () => _showAddMealSheet(context),
                child: Row(
                  children: [
                    Icon(
                      PhosphorIcons.pencilSimple(),
                      size: 20,
                      color: AppColors.secondary,
                    ),
                    const SizedBox(width: 9),
                    Expanded(
                      child: Text(
                        l10n.meals_manualEntry,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.titleSmall?.copyWith(
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 18),

              // 2×2 Lumi Illustrated Nutrient Grid
              Row(
                children: [
                  Expanded(
                    child: _buildNutrientCard(
                      context,
                      label: l10n.meals_protein,
                      value: '${mealState.totalProtein.toStringAsFixed(0)}g',
                      target: '${mealState.proteinGoal}g',
                      progress: mealState.proteinProgress,
                      color: AppColors.secondary,
                      spritePath: 'assets/lumi_cards/sprite_protein.webp',
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: _buildNutrientCard(
                      context,
                      label: l10n.glp_fiberLabel,
                      value: '${mealState.totalFiber.toStringAsFixed(0)}g',
                      target: '${mealState.fiberGoal}g',
                      progress: mealState.fiberProgress,
                      color: AppColors.fiberGreen,
                      spritePath: 'assets/lumi_cards/sprite_fiber.webp',
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              Row(
                children: [
                  Expanded(
                    child: _buildNutrientCard(
                      context,
                      label: l10n.meals_calories,
                      value: '${mealState.totalCalories}',
                      target: '${mealState.calorieGoal}',
                      progress: mealState.calorieGoal <= 0
                          ? 0
                          : mealState.totalCalories / mealState.calorieGoal,
                      color: AppColors.primary,
                      spritePath: 'assets/lumi_cards/sprite_water.webp',
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: _buildNutrientCard(
                      context,
                      label: l10n.meals_fat,
                      value: '${mealState.totalFat.toStringAsFixed(0)}g',
                      target: '60g',
                      progress: mealState.totalFat / 60,
                      color: AppColors.levelViolet,
                      spritePath: 'assets/mascot/companion_happy.webp',
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 22),

              // Today's meals from DB
              SectionHeader(title: l10n.meals_todayMeals),
              if (mealState.meals.isEmpty)
                LumiArtCard(
                  assetPath: 'assets/lumi_cards/card_fiber.webp',
                  accentColor: AppColors.fiberGreen,
                  minHeight: 118,
                  artReserveWidth: 116,
                  onTap: () => BuildConfig.isFoodScanEnabled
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
                        BuildConfig.isFoodScanEnabled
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
                            'P:${meal.protein.toStringAsFixed(0)}g · ${l10n.glp_fiberShort}:${meal.fiber.toStringAsFixed(0)}g · C:${meal.carbs.toStringAsFixed(0)}g · F:${meal.fat.toStringAsFixed(0)}g',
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
                height: 168,
                child: ListView(
                  scrollDirection: Axis.horizontal,
                  children: [
                    _buildRecipeCard(
                      context,
                      l10n.recipe_oatSmoothie,
                      '16g P · 7g ${l10n.glp_fiberShort}',
                      'assets/lumi_cards/card_fiber.webp',
                    ),
                    const SizedBox(width: 12),
                    _buildRecipeCard(
                      context,
                      l10n.recipe_avocadoToast,
                      '22g P · 7g ${l10n.glp_fiberShort}',
                      'assets/lumi_cards/card_protein.webp',
                    ),
                    const SizedBox(width: 12),
                    _buildRecipeCard(
                      context,
                      l10n.recipe_yogurtBowl,
                      '20g P · 4g ${l10n.glp_fiberShort}',
                      'assets/lumi_cards/card_lumi_hungry.webp',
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

  Widget _buildNutrientCard(
    BuildContext context, {
    required String label,
    required String value,
    required String target,
    required double progress,
    required Color color,
    required String spritePath,
  }) {
    final theme = Theme.of(context);
    return LumiBentoArtCard(
      spritePath: spritePath,
      accentColor: color,
      height: 98,
      spriteSize: 56,
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.start,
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
          Text.rich(
            TextSpan(
              text: value,
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w800,
                fontFeatures: const [FontFeature.tabularFigures()],
              ),
              children: [
                TextSpan(
                  text: ' / $target',
                  style: theme.textTheme.labelSmall?.copyWith(
                    color: theme.colorScheme.onSurface.withValues(alpha: 0.58),
                  ),
                ),
              ],
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          const SizedBox(height: 6),
          Padding(
            padding: const EdgeInsetsDirectional.only(end: 46),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(4),
              child: LinearProgressIndicator(
                value: progress.clamp(0, 1).toDouble(),
                minHeight: 5,
                backgroundColor: color.withValues(alpha: .16),
                valueColor: AlwaysStoppedAnimation(color),
              ),
            ),
          ),
        ],
      ),
    );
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

  Widget _buildRecipeCard(
    BuildContext context,
    String title,
    String cal,
    String artPath,
  ) {
    final theme = Theme.of(context);
    return SizedBox(
      width: 156,
      child: Container(
        height: 184,
        clipBehavior: Clip.antiAlias,
        decoration: BoxDecoration(
          color: lumiCardSurface(context),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: lumiCardBorder(context)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Expanded(
              child: Image.asset(
                lumiThemedCardPath(artPath, theme.brightness),
                fit: BoxFit.cover,
                alignment: Alignment.centerRight,
                errorBuilder: (_, __, ___) =>
                    ColoredBox(color: lumiCardSurface(context)),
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
    );
  }
}
