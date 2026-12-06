import 'dart:async';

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

    return Scaffold(
      body: Column(
        children: [
          Expanded(child: widget.child),
          if (!isPremium && AdmobService.hasAdUnits) const BannerAdWidget(),
        ],
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: currentIndex,
        onDestinationSelected: (index) => _onTap(context, index),
        destinations: [
          NavigationDestination(
            icon: const Icon(PhosphorIconsRegular.house),
            selectedIcon: const Icon(PhosphorIconsFill.house),
            label: l10n.tab_timer,
          ),
          NavigationDestination(
            icon: const Icon(PhosphorIconsRegular.syringe),
            selectedIcon: const Icon(PhosphorIconsFill.syringe),
            label: l10n.glp_shotsTabLabel,
          ),
          NavigationDestination(
            icon: const Icon(PhosphorIconsRegular.bowlFood),
            selectedIcon: const Icon(PhosphorIconsFill.bowlFood),
            label: l10n.tab_meals,
          ),
          NavigationDestination(
            icon: const Icon(PhosphorIconsRegular.chartLineUp),
            selectedIcon: const Icon(PhosphorIconsFill.chartLineUp),
            label: l10n.tab_stats,
          ),
          NavigationDestination(
            icon: const Icon(PhosphorIconsRegular.userCircle),
            selectedIcon: const Icon(PhosphorIconsFill.userCircle),
            label: l10n.tab_profile,
          ),
        ],
      ),
    );
  }
}
