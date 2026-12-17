import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:phosphor_flutter/phosphor_flutter.dart';
import 'package:fasting_app/l10n/generated/app_localizations.dart';

import '../../../core/config/build_config.dart';
import '../../../core/theme/app_colors.dart';
import '../../../shared/widgets/gradient_button.dart';
import '../../glp/widgets/lumi_art_card.dart';
import '../providers/meal_provider.dart';

class AddMealSheet extends ConsumerStatefulWidget {
  const AddMealSheet({super.key});

  @override
  ConsumerState<AddMealSheet> createState() => _AddMealSheetState();
}

class _AddMealSheetState extends ConsumerState<AddMealSheet> {
  final _nameController = TextEditingController();
  final _caloriesController = TextEditingController();
  final _proteinController = TextEditingController();
  final _fiberController = TextEditingController();
  final _carbsController = TextEditingController();
  final _fatController = TextEditingController();
  String _mealType = 'lunch';
  bool _saving = false;

  final _quickMeals = const [
    {
      'name': 'Berry Protein Oats',
      'tr': 'Orman Meyveli Protein Yulaf',
      'cal': 320,
      'p': 16.0,
      'fib': 7.0,
      'c': 46.0,
      'f': 8.0,
      'art': 'assets/images/editorial/v4/quick/oats.webp',
    },
    {
      'name': 'Greek Yogurt & Berries',
      'tr': 'Süzme Yoğurt & Meyveler',
      'cal': 240,
      'p': 20.0,
      'fib': 4.0,
      'c': 24.0,
      'f': 6.0,
      'art': 'assets/images/editorial/v4/quick/yogurt.webp',
    },
    {
      'name': 'Egg & Avocado Toast',
      'tr': 'Yumurta & Avokadolu Tost',
      'cal': 390,
      'p': 22.0,
      'fib': 7.0,
      'c': 30.0,
      'f': 18.0,
      'art': 'assets/images/editorial/v4/quick/egg-toast.webp',
    },
    {
      'name': 'Chicken Quinoa Bowl',
      'tr': 'Tavuklu Kinoa Kasesi',
      'cal': 430,
      'p': 42.0,
      'fib': 6.0,
      'c': 38.0,
      'f': 11.0,
      'art': 'assets/images/editorial/v4/quick/chicken-quinoa.webp',
    },
    {
      'name': 'Red Lentil Soup',
      'tr': 'Kırmızı Mercimek Çorbası',
      'cal': 310,
      'p': 18.0,
      'fib': 10.0,
      'c': 48.0,
      'f': 6.0,
      'art': 'assets/images/editorial/v4/quick/lentil.webp',
    },
    {
      'name': 'Salmon & Broccoli',
      'tr': 'Somon & Brokoli',
      'cal': 520,
      'p': 38.0,
      'fib': 5.0,
      'c': 22.0,
      'f': 21.0,
      'art': 'assets/images/editorial/v4/quick/salmon.webp',
    },
    {
      'name': 'Turkey Veggie Wrap',
      'tr': 'Hindili Sebze Dürüm',
      'cal': 360,
      'p': 32.0,
      'fib': 6.0,
      'c': 38.0,
      'f': 9.0,
      'art': 'assets/images/editorial/v4/quick/turkey-wrap.webp',
    },
    {
      'name': 'Chickpea Tahini Bowl',
      'tr': 'Nohutlu Tahin Kasesi',
      'cal': 410,
      'p': 19.0,
      'fib': 11.0,
      'c': 52.0,
      'f': 14.0,
      'art': 'assets/images/editorial/v4/quick/chickpea.webp',
    },
    {
      'name': 'Tuna White Bean Salad',
      'tr': 'Ton Balıklı Fasulye Salatası',
      'cal': 350,
      'p': 35.0,
      'fib': 8.0,
      'c': 28.0,
      'f': 10.0,
      'art': 'assets/images/editorial/v4/quick/tuna.webp',
    },
    {
      'name': 'Cottage Cheese & Apple',
      'tr': 'Lor Peyniri & Elma',
      'cal': 230,
      'p': 24.0,
      'fib': 4.0,
      'c': 25.0,
      'f': 5.0,
      'art': 'assets/images/editorial/v4/quick/cottage.webp',
    },
    {
      'name': 'Hummus & Crisp Veggies',
      'tr': 'Humus & Çıtır Sebzeler',
      'cal': 280,
      'p': 12.0,
      'fib': 8.0,
      'c': 34.0,
      'f': 12.0,
      'art': 'assets/images/editorial/v4/quick/hummus.webp',
    },
    {
      'name': 'Kefir & Chia Bowl',
      'tr': 'Kefir & Chia Kasesi',
      'cal': 300,
      'p': 16.0,
      'fib': 7.0,
      'c': 36.0,
      'f': 9.0,
      'art': 'assets/images/editorial/v4/quick/kefir.webp',
    },
  ];

  String _localizedMealName(BuildContext context, Map<String, Object> meal) {
    final lang = Localizations.localeOf(context).languageCode;
    if (lang == 'tr' && meal['tr'] is String) return meal['tr']! as String;
    return meal['name']! as String;
  }

  @override
  void dispose() {
    _nameController.dispose();
    _caloriesController.dispose();
    _proteinController.dispose();
    _fiberController.dispose();
    _carbsController.dispose();
    _fatController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context)!;

    return DraggableScrollableSheet(
      initialChildSize: .94,
      maxChildSize: .97,
      minChildSize: .68,
      expand: false,
      builder: (context, scrollController) => SafeArea(
        top: false,
        child: SingleChildScrollView(
          controller: scrollController,
          keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
          padding: EdgeInsets.fromLTRB(
            20,
            4,
            20,
            MediaQuery.viewInsetsOf(context).bottom +
                MediaQuery.viewPaddingOf(context).bottom +
                32,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      l10n.meals_addMeal,
                      style: theme.textTheme.headlineSmall?.copyWith(
                        fontWeight: FontWeight.w800,
                        letterSpacing: -.4,
                      ),
                    ),
                  ),
                  IconButton.filledTonal(
                    onPressed: _saving
                        ? null
                        : () => Navigator.of(context).pop(),
                    icon: const Icon(PhosphorIconsBold.x, size: 18),
                  ),
                ],
              ),
              if (BuildConfig.isFoodScanEnabled) ...[
                const SizedBox(height: 14),
                LumiArtCard(
                  assetPath: 'assets/lumi_cards/card_protein.webp',
                  accentColor: AppColors.primary,
                  minHeight: 158,
                  artReserveWidth: 118,
                  onTap: _openPhotoScan,
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        l10n.foodScan_scanCta,
                        style: theme.textTheme.titleLarge?.copyWith(
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        l10n.foodScan_scanCtaDesc,
                        maxLines: 3,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: theme.colorScheme.onSurface.withValues(
                            alpha: 0.72,
                          ),
                        ),
                      ),
                      const SizedBox(height: 10),
                      Wrap(
                        spacing: 8,
                        runSpacing: 6,
                        children: [
                          _scanAction(
                            icon: PhosphorIcons.camera(PhosphorIconsStyle.fill),
                            label: l10n.foodScan_takePhoto,
                          ),
                          _scanAction(
                            icon: PhosphorIcons.images(PhosphorIconsStyle.fill),
                            label: l10n.foodScan_chooseFromGallery,
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 24),
              ] else
                const SizedBox(height: 16),
              _sectionTitle(
                context,
                l10n.meals_mealType,
                PhosphorIconsDuotone.clock,
              ),
              const SizedBox(height: 10),
              GridView.count(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                crossAxisCount: 2,
                mainAxisSpacing: 10,
                crossAxisSpacing: 10,
                childAspectRatio: 1.9,
                children: [
                  _mealTypeCard(
                    'breakfast',
                    l10n.meals_breakfast,
                    PhosphorIconsDuotone.sunHorizon,
                    'assets/images/editorial/v4/quick/oats.webp',
                  ),
                  _mealTypeCard(
                    'lunch',
                    l10n.meals_lunch,
                    PhosphorIconsDuotone.sun,
                    'assets/images/editorial/v4/quick/chicken-quinoa.webp',
                  ),
                  _mealTypeCard(
                    'dinner',
                    l10n.meals_dinner,
                    PhosphorIconsDuotone.moonStars,
                    'assets/images/editorial/v4/quick/salmon.webp',
                  ),
                  _mealTypeCard(
                    'snack',
                    l10n.meals_snack,
                    PhosphorIconsDuotone.cookie,
                    'assets/images/editorial/v4/quick/yogurt.webp',
                  ),
                ],
              ),
              const SizedBox(height: 24),
              _sectionTitle(
                context,
                l10n.meals_quickAdd,
                PhosphorIconsDuotone.lightning,
              ),
              const SizedBox(height: 10),
              GridView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: _quickMeals.length,
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2,
                  mainAxisSpacing: 10,
                  crossAxisSpacing: 10,
                  childAspectRatio: 1,
                ),
                itemBuilder: (context, index) =>
                    _quickMealCard(context, _quickMeals[index]),
              ),
              const SizedBox(height: 24),
              _sectionTitle(
                context,
                l10n.meals_manualEntry,
                PhosphorIcons.notepad(),
              ),
              const SizedBox(height: 10),
              Container(
                padding: const EdgeInsets.fromLTRB(14, 16, 14, 14),
                decoration: BoxDecoration(
                  color: theme.colorScheme.surfaceContainer,
                  borderRadius: BorderRadius.circular(24),
                  border: Border.all(
                    color: theme.colorScheme.outlineVariant.withValues(
                      alpha: .45,
                    ),
                  ),
                ),
                child: Column(
                  children: [
                    _field(
                      l10n.meals_mealName,
                      _nameController,
                      TextInputType.text,
                      icon: PhosphorIcons.forkKnife(),
                      textInputAction: TextInputAction.next,
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Expanded(
                          child: _field(
                            l10n.meals_calories,
                            _caloriesController,
                            TextInputType.number,
                            suffix: 'kcal',
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: _field(
                            l10n.meals_protein,
                            _proteinController,
                            const TextInputType.numberWithOptions(decimal: true),
                            suffix: 'g',
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Expanded(
                          child: _field(
                            l10n.meals_carbohydrate,
                            _carbsController,
                            const TextInputType.numberWithOptions(decimal: true),
                            suffix: 'g',
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: _field(
                            l10n.meals_fat,
                            _fatController,
                            const TextInputType.numberWithOptions(decimal: true),
                            suffix: 'g',
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    _field(
                      l10n.glp_fiberLabel,
                      _fiberController,
                      const TextInputType.numberWithOptions(decimal: true),
                      suffix: 'g',
                      textInputAction: TextInputAction.done,
                    ),
                    const SizedBox(height: 16),
                    GradientButton(
                      text: l10n.meals_add,
                      onPressed: _saving ? null : _saveMeal,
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

  Widget _sectionTitle(BuildContext context, String title, IconData icon) =>
      Row(
        children: [
          Icon(icon, size: 19, color: AppColors.primary),
          const SizedBox(width: 8),
          Text(
            title,
            style: Theme.of(
              context,
            ).textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w800),
          ),
        ],
      );

  Widget _scanAction({required IconData icon, required String label}) =>
      Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
        decoration: BoxDecoration(
          color: Theme.of(context).brightness == Brightness.dark
              ? Colors.white.withValues(alpha: .14)
              : const Color(0xE65A3E50),
          borderRadius: BorderRadius.circular(999),
          border: Border.all(
            color: Theme.of(context).brightness == Brightness.dark
                ? Colors.white.withValues(alpha: .16)
                : const Color(0xFF5A3E50),
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, color: Colors.white, size: 15),
            const SizedBox(width: 5),
            Text(
              label,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 10,
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ),
      );

  void _openPhotoScan() {
    final router = GoRouter.of(context);
    Navigator.of(context).pop();
    router.push('/food-scan');
  }

  Widget _mealTypeCard(
    String value,
    String label,
    IconData icon,
    String artPath,
  ) {
    final selected = _mealType == value;
    return InkWell(
      borderRadius: BorderRadius.circular(18),
      onTap: () {
        HapticFeedback.selectionClick();
        setState(() => _mealType = value);
      },
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        curve: Curves.easeOutCubic,
        height: 76,
        clipBehavior: Clip.antiAlias,
        decoration: BoxDecoration(
          color: selected
              ? AppColors.primary.withValues(alpha: 0.12)
              : lumiCardSurface(context),
          borderRadius: BorderRadius.circular(18),
          border: Border.all(
            color: selected ? AppColors.primary : lumiCardBorder(context),
            width: selected ? 1.8 : 1,
          ),
        ),
        child: Row(
          children: [
            Expanded(
              child: Padding(
                padding: const EdgeInsetsDirectional.only(start: 12, end: 6),
                child: Row(
                  children: [
                    Icon(
                      icon,
                      size: 20,
                      color: selected
                          ? AppColors.primary
                          : Theme.of(
                              context,
                            ).colorScheme.onSurface.withValues(alpha: 0.72),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        label,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: Theme.of(context).textTheme.labelMedium
                            ?.copyWith(
                              color: selected
                                  ? AppColors.primary
                                  : Theme.of(context).colorScheme.onSurface,
                              fontWeight: selected
                                  ? FontWeight.w800
                                  : FontWeight.w700,
                            ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            SizedBox(
              width: 52,
              height: 76,
              child: Image.asset(
                artPath,
                fit: BoxFit.cover,
                excludeFromSemantics: true,
                errorBuilder: (_, __, ___) => const SizedBox.shrink(),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _quickMealCard(BuildContext context, Map<String, Object> meal) {
    return InkWell(
      borderRadius: BorderRadius.circular(18),
      onTap: () => _quickAdd(meal),
      child: Container(
        clipBehavior: Clip.antiAlias,
        decoration: BoxDecoration(
          color: Theme.of(context).colorScheme.surfaceContainerLow,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(
            color: Theme.of(context).colorScheme.outlineVariant,
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Expanded(
              child: Image.asset(
                lumiThemedCardPath(
                  meal['art']! as String,
                  Theme.of(context).brightness,
                ),
                fit: BoxFit.cover,
                errorBuilder: (_, __, ___) =>
                    ColoredBox(color: lumiCardSurface(context)),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(10, 8, 8, 9),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    _localizedMealName(context, meal),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: Theme.of(context).textTheme.labelMedium?.copyWith(
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      Text(
                        '${meal['cal']} kcal',
                        style: Theme.of(context).textTheme.labelSmall?.copyWith(
                          color: Theme.of(context).colorScheme.onSurfaceVariant,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const Spacer(),
                      const Icon(
                        PhosphorIconsFill.plusCircle,
                        color: AppColors.primary,
                        size: 22,
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _field(
    String label,
    TextEditingController controller,
    TextInputType type, {
    String? suffix,
    IconData? icon,
    TextInputAction textInputAction = TextInputAction.next,
  }) {
    final foreground = Theme.of(context).colorScheme.onSurface;
    return TextField(
      controller: controller,
      keyboardType: type,
      textInputAction: textInputAction,
      style: TextStyle(color: foreground, fontWeight: FontWeight.w700),
      decoration: InputDecoration(
        labelText: label,
        labelStyle: TextStyle(color: foreground.withValues(alpha: .68)),
        suffixText: suffix,
        prefixIcon: icon == null
            ? null
            : Icon(icon, size: 18, color: foreground.withValues(alpha: .72)),
        filled: true,
        fillColor: Theme.of(context).colorScheme.surface,
        isDense: false,
      ),
    );
  }

  Future<void> _quickAdd(Map<String, Object> meal) async {
    if (_saving) return;
    final mealName = _localizedMealName(context, meal);
    setState(() => _saving = true);
    try {
      await ref
          .read(mealProvider.notifier)
          .addMeal(
            name: mealName,
            calories: meal['cal']! as int,
            protein: meal['p']! as double,
            fiber: (meal['fib'] as double?) ?? 0.0,
            carbs: meal['c']! as double,
            fat: meal['f']! as double,
            mealType: _mealType,
          );
      if (!mounted) return;
      final l10n = AppLocalizations.of(context)!;
      final messenger = ScaffoldMessenger.of(context);
      final navigator = Navigator.of(context);
      HapticFeedback.lightImpact();
      navigator.pop();
      messenger.showSnackBar(
        SnackBar(content: Text(l10n.meals_added(mealName))),
      );
    } catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(AppLocalizations.of(context)!.common_retry)),
        );
      }
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  Future<void> _saveMeal() async {
    if (_saving) return;
    final l10n = AppLocalizations.of(context)!;
    final name = _nameController.text.trim();
    final calories = int.tryParse(_caloriesController.text.trim()) ?? 0;
    final protein = _parseMacro(_proteinController.text);
    final fiber = _parseMacro(_fiberController.text);
    final carbs = _parseMacro(_carbsController.text);
    final fat = _parseMacro(_fatController.text);
    if (name.isEmpty ||
        calories <= 0 ||
        calories > 100000 ||
        protein == null ||
        fiber == null ||
        carbs == null ||
        fat == null) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(l10n.meals_nameCalorieRequired)));
      return;
    }

    setState(() => _saving = true);
    try {
      await ref
          .read(mealProvider.notifier)
          .addMeal(
            name: name,
            calories: calories,
            protein: protein,
            fiber: fiber,
            carbs: carbs,
            fat: fat,
            mealType: _mealType,
          );
      if (!mounted) return;
      final messenger = ScaffoldMessenger.of(context);
      final navigator = Navigator.of(context);
      HapticFeedback.lightImpact();
      navigator.pop();
      messenger.showSnackBar(SnackBar(content: Text(l10n.meals_added(name))));
    } catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text(l10n.common_retry)));
      }
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  double? _parseMacro(String raw) {
    if (raw.trim().isEmpty) return 0;
    final value = double.tryParse(raw.trim().replaceAll(',', '.'));
    return value != null && value.isFinite && value >= 0 && value <= 100000
        ? value
        : null;
  }
}
