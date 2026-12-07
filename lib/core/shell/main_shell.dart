import 'dart:async';
import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import 'package:phosphor_flutter/phosphor_flutter.dart';
import 'package:fasting_app/l10n/generated/app_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../features/glp/providers/glp_provider.dart';
import '../../features/meals/providers/meal_provider.dart';
import '../../features/paywall/providers/subscription_provider.dart';
import '../../features/timer/providers/water_provider.dart';
import '../../services/admob_service.dart';
import '../../shared/widgets/banner_ad_widget.dart';
import '../theme/app_colors.dart';

class MainShell extends ConsumerStatefulWidget {
  final Widget child;

  const MainShell({super.key, required this.child});

  @override
  ConsumerState<MainShell> createState() => _MainShellState();
}

class _MainShellState extends ConsumerState<MainShell>
    with WidgetsBindingObserver {
  Timer? _dayTimer;
  late DateTime _lastDay;

  @override
  void initState() {
    super.initState();
    _lastDay = _day(DateTime.now());
    WidgetsBinding.instance.addObserver(this);
    _dayTimer = Timer.periodic(
      const Duration(minutes: 1),
      (_) => _refreshDay(),
    );
  }

  DateTime _day(DateTime date) => DateTime(date.year, date.month, date.day);

  void _refreshDay() {
    if (!mounted) return;
    final current = _day(DateTime.now());
    if (current == _lastDay) return;
    _lastDay = current;
    unawaited(ref.read(mealProvider.notifier).loadToday());
    unawaited(ref.read(waterProvider.notifier).loadToday());
    unawaited(ref.read(glpProvider.notifier).loadAll());
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) _refreshDay();
  }

  @override
  void dispose() {
    _dayTimer?.cancel();
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  int _currentIndex(BuildContext context) {
    final location = GoRouterState.of(context).uri.path;
    if (location.startsWith('/today') || location.startsWith('/timer')) {
      return 0;
    }
    if (location.startsWith('/shots')) return 1;
    if (location.startsWith('/meals')) return 2;
    if (location.startsWith('/progress') || location.startsWith('/stats')) {
      return 3;
    }
    if (location.startsWith('/profile')) return 4;
    return 0;
  }

  void _onTap(BuildContext context, int index) {
    HapticFeedback.selectionClick();
    switch (index) {
      case 0:
        context.go('/today');
        return;
      case 1:
        context.go('/shots');
        return;
      case 2:
        context.go('/meals');
        return;
      case 3:
        context.go('/progress');
        return;
      case 4:
        context.go('/profile');
        return;
    }
  }

  @override
  Widget build(BuildContext context) {
    final currentIndex = _currentIndex(context);
    final l10n = AppLocalizations.of(context)!;
    final isPremium = ref.watch(isPremiumProvider);

    final items = <_LumiNavItem>[
      _LumiNavItem(
        icon: PhosphorIconsRegular.house,
        selectedIcon: PhosphorIconsFill.house,
        label: l10n.tab_timer,
      ),
      _LumiNavItem(
        icon: PhosphorIconsRegular.syringe,
        selectedIcon: PhosphorIconsFill.syringe,
        label: l10n.glp_shotsTabLabel,
      ),
      _LumiNavItem(
        icon: PhosphorIconsRegular.bowlFood,
        selectedIcon: PhosphorIconsFill.bowlFood,
        label: l10n.tab_meals,
      ),
      _LumiNavItem(
        icon: PhosphorIconsRegular.chartLineUp,
        selectedIcon: PhosphorIconsFill.chartLineUp,
        label: l10n.tab_stats,
      ),
      _LumiNavItem(
        icon: PhosphorIconsRegular.userCircle,
        selectedIcon: PhosphorIconsFill.userCircle,
        label: l10n.profile_title,
      ),
    ];

    return Scaffold(
      body: Column(
        children: [
          Expanded(child: widget.child),
          if (!isPremium && AdmobService.hasAdUnits) const BannerAdWidget(),
        ],
      ),
      bottomNavigationBar: _LumiFloatingDock(
        items: items,
        currentIndex: currentIndex,
        onSelected: (index) => _onTap(context, index),
      ),
    );
  }
}

class _LumiNavItem {
  final IconData icon;
  final IconData selectedIcon;
  final String label;

  const _LumiNavItem({
    required this.icon,
    required this.selectedIcon,
    required this.label,
  });
}

/// Bespoke frosted floating bottom dock replacing the stock Material NavigationBar.
class _LumiFloatingDock extends StatelessWidget {
  final List<_LumiNavItem> items;
  final int currentIndex;
  final ValueChanged<int> onSelected;

  const _LumiFloatingDock({
    required this.items,
    required this.currentIndex,
    required this.onSelected,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final cs = theme.colorScheme;

    final surfaceColor =
        isDark
            ? const Color(0xFF101A27).withValues(alpha: 0.90)
            : const Color(0xFFFDFBF7).withValues(alpha: 0.92);
    final borderColor =
        isDark
            ? Colors.white.withValues(alpha: 0.10)
            : const Color(0xFF1B1F3B).withValues(alpha: 0.08);
    final shadowColor =
        isDark
            ? Colors.black.withValues(alpha: 0.42)
            : const Color(0xFF1B1F3B).withValues(alpha: 0.10);

    return SafeArea(
      top: false,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(14, 6, 14, 10),
        child: Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(28),
            boxShadow: [
              BoxShadow(
                color: shadowColor,
                blurRadius: 24,
                offset: const Offset(0, 8),
              ),
            ],
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(28),
            child: BackdropFilter(
              filter: ImageFilter.blur(sigmaX: 18, sigmaY: 18),
              child: Container(
                height: 66,
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 6),
                decoration: BoxDecoration(
                  color: surfaceColor,
                  borderRadius: BorderRadius.circular(28),
                  border: Border.all(color: borderColor),
                ),
                child: Row(
                  children: [
                    for (var i = 0; i < items.length; i++)
                      Expanded(
                        child: _DockButton(
                          item: items[i],
                          selected: i == currentIndex,
                          mutedColor: cs.onSurface.withValues(alpha: 0.55),
                          onTap: () => onSelected(i),
                        ),
                      ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _DockButton extends StatelessWidget {
  final _LumiNavItem item;
  final bool selected;
  final Color mutedColor;
  final VoidCallback onTap;

  const _DockButton({
    required this.item,
    required this.selected,
    required this.mutedColor,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final activeColor =
        theme.brightness == Brightness.dark
            ? AppColors.primaryLight
            : AppColors.primary;

    return Semantics(
      button: true,
      selected: selected,
      label: item.label,
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(22),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            curve: Curves.easeOutCubic,
            padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 5),
            decoration: BoxDecoration(
              color:
                  selected
                      ? AppColors.primary.withValues(alpha: 0.14)
                      : Colors.transparent,
              borderRadius: BorderRadius.circular(22),
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                AnimatedScale(
                  scale: selected ? 1.06 : 1.0,
                  duration: const Duration(milliseconds: 180),
                  curve: Curves.easeOutCubic,
                  child: Icon(
                    selected ? item.selectedIcon : item.icon,
                    size: 22,
                    color: selected ? activeColor : mutedColor,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  item.label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.labelSmall?.copyWith(
                    fontSize: 10.5,
                    color: selected ? activeColor : mutedColor,
                    fontWeight: selected ? FontWeight.w800 : FontWeight.w600,
                    letterSpacing: 0.0,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
