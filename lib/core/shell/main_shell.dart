import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import 'package:phosphor_flutter/phosphor_flutter.dart';
import 'package:fasting_app/l10n/generated/app_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../features/timer/providers/timer_provider.dart';
import '../../features/timer/providers/fasting_session_provider.dart';
import '../../features/stats/providers/stats_provider.dart';
import '../../features/meals/providers/meal_provider.dart';
import '../../features/timer/providers/water_provider.dart';
import '../../features/timer/widgets/completion_overlay.dart';
import '../../features/paywall/providers/subscription_provider.dart';
import '../../services/admob_service.dart';
import '../constants/fasting_plans.dart';
import '../utils/metabolic_phase_l10n.dart';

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
    // A fast that ended while the app was closed can complete during restore,
    // before this shell's listener exists; refresh once it is on screen.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted && ref.read(timerProvider).status == TimerStatus.completed) {
        _refreshFastingData();
      }
    });
  }

  void _refreshFastingData() {
    ref.read(fastingSessionProvider.notifier).loadSessions();
    for (final period in const [7, 30, 365]) {
      ref.invalidate(statsProvider(period));
    }
    ref.invalidate(heatmapProvider);
  }

  DateTime _day(DateTime date) => DateTime(date.year, date.month, date.day);

  void _refreshDay() {
    if (!mounted) return;
    final current = _day(DateTime.now());
    if (current == _lastDay) return;
    _lastDay = current;
    unawaited(ref.read(mealProvider.notifier).loadToday());
    unawaited(ref.read(waterProvider.notifier).loadToday());
    ref.invalidate(statsProvider);
    ref.invalidate(heatmapProvider);
    ref.read(fastingSessionProvider.notifier).loadSessions();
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
    if (location.startsWith('/timer')) return 0;
    if (location.startsWith('/explore')) return 1;
    if (location.startsWith('/stats')) return 2;
    if (location.startsWith('/achievements')) return 3;
    if (location.startsWith('/profile')) return 4;
    return 0;
  }

  void _onTap(BuildContext context, int index) {
    HapticFeedback.selectionClick();
    switch (index) {
      case 0:
        context.go('/timer');
        return;
      case 1:
        context.go('/explore');
        return;
      case 2:
        context.go('/stats');
        return;
      case 3:
        context.go('/achievements');
        return;
      case 4:
        context.go('/profile');
        return;
    }
  }

  @override
  Widget build(BuildContext context) {
    ref.listen<TimerState>(timerProvider, (previous, next) {
      if (previous?.status != TimerStatus.completed &&
          next.status == TimerStatus.completed) {
        _refreshFastingData();
      }
    });
    final currentIndex = _currentIndex(context);
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final completionVisible = ref.watch(
      timerProvider.select((timer) => timer.status == TimerStatus.completed),
    );
    final timer = ref.read(timerProvider);
    final destinations = <(IconData, IconData, String)>[
      (
        PhosphorIcons.house(),
        PhosphorIcons.house(PhosphorIconsStyle.fill),
        l10n.tab_timer,
      ),
      (
        PhosphorIcons.compass(),
        PhosphorIcons.compass(PhosphorIconsStyle.fill),
        l10n.tab_explore,
      ),
      (
        PhosphorIcons.chartBar(),
        PhosphorIcons.chartBar(PhosphorIconsStyle.fill),
        l10n.tab_stats,
      ),
      (
        PhosphorIcons.trophy(),
        PhosphorIcons.trophy(PhosphorIconsStyle.fill),
        l10n.tab_achievements,
      ),
      (
        PhosphorIcons.user(),
        PhosphorIcons.user(PhosphorIconsStyle.fill),
        l10n.tab_profile,
      ),
    ];

    return Scaffold(
      body: Stack(
        children: [
          Positioned.fill(child: widget.child),
          if (completionVisible)
            Positioned.fill(
              child: CompletionOverlay(
                durationMinutes: timer.elapsedSeconds ~/ 60,
                targetMinutes: timer.targetSeconds ~/ 60,
                planName: FastingPlans.getById(timer.planId).name,
                phaseName: metabolicPhaseName(l10n, timer.currentPhase),
                onDismiss: () {
                  ref.read(timerProvider.notifier).resetTimer();
                  final subscription = ref.read(subscriptionProvider);
                  if (subscription.entitlementVerified &&
                      !subscription.isPremium) {
                    AdmobService().showInterstitialAd();
                  }
                },
              ),
            ),
        ],
      ),
      bottomNavigationBar: completionVisible
          ? null
          : SafeArea(
              top: false,
              minimum: const EdgeInsets.only(bottom: 6),
              child: DecoratedBox(
                decoration: BoxDecoration(
                  color: theme.colorScheme.surface,
                  border: Border(
                    top: BorderSide(
                      color: theme.dividerColor.withValues(alpha: .45),
                    ),
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(
                        alpha: theme.brightness == Brightness.dark ? .24 : .06,
                      ),
                      blurRadius: 18,
                      offset: const Offset(0, -4),
                    ),
                  ],
                ),
                child: SizedBox(
                  height: 70,
                  child: Row(
                    children: List.generate(destinations.length, (index) {
                      final selected = index == currentIndex;
                      final destination = destinations[index];
                      final color = selected
                          ? theme.colorScheme.primary
                          : theme.colorScheme.onSurface.withValues(alpha: .54);
                      return Expanded(
                        child: Semantics(
                          selected: selected,
                          button: true,
                          label: destination.$3,
                          child: InkResponse(
                            onTap: () => _onTap(context, index),
                            radius: 34,
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                AnimatedContainer(
                                  duration: const Duration(milliseconds: 180),
                                  width: selected ? 22 : 0,
                                  height: 3,
                                  margin: const EdgeInsets.only(bottom: 5),
                                  decoration: BoxDecoration(
                                    color: color,
                                    borderRadius: BorderRadius.circular(99),
                                  ),
                                ),
                                PhosphorIcon(
                                  selected ? destination.$2 : destination.$1,
                                  size: 22,
                                  color: color,
                                ),
                                const SizedBox(height: 3),
                                Text(
                                  destination.$3,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: theme.textTheme.labelSmall?.copyWith(
                                    color: color,
                                    fontWeight: selected
                                        ? FontWeight.w800
                                        : FontWeight.w600,
                                    fontSize: 10.5,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      );
                    }),
                  ),
                ),
              ),
            ),
    );
  }
}
