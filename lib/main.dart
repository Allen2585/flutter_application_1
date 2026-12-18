import 'dart:math' as math;

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import 'core/app_theme.dart';
import 'core/supabase_sync.dart';
import 'features/account/account_screen.dart';
import 'features/account/admin_inbox_screen.dart';
import 'features/auth/auth_screen.dart';
import 'features/checkin/celebration_overlay.dart';
import 'features/checkin/checkin_models.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await SupabaseSync.initialize();
  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: Brightness.light,
      systemNavigationBarColor: AppColors.surface,
      systemNavigationBarIconBrightness: Brightness.light,
    ),
  );
  runApp(const SteadfastApp());
}

class SteadfastApp extends StatefulWidget {
  const SteadfastApp({super.key});

  @override
  State<SteadfastApp> createState() => _SteadfastAppState();
}

class _SteadfastAppState extends State<SteadfastApp> {
  final SteadfastStore _store = SteadfastStore();

  @override
  void dispose() {
    _store.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Steadfast',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.dark,
      home: ListenableBuilder(
        listenable: _store,
        builder: (context, _) {
          if (_store.isPasswordRecovery) {
            return _ResetPasswordView(store: _store);
          }
          if (!_store.isSignedIn) {
            return AuthScreen(store: _store);
          }
          if (_store.isAccountLocked) {
            return _LockedAccountView(store: _store);
          }
          return _MainShell(store: _store);
        },
      ),
    );
  }
}

class _MainShell extends StatefulWidget {
  const _MainShell({required this.store});
  final SteadfastStore store;

  @override
  State<_MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<_MainShell> {
  int _tabIndex = 0;

  void _showStatusSnackBar(String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          backgroundColor: AppColors.surfaceElevated,
          behavior: SnackBarBehavior.floating,
          content: Text(
            message,
            style: const TextStyle(color: AppColors.textPrimary),
          ),
        ),
      );
  }

  void _openAdminInbox() {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => AdminInboxScreen(store: widget.store),
      ),
    );
  }

  void _openCheckInSheet(CheckInPeriod period) {
    if (!widget.store.canCheckIn(period)) {
      final message = widget.store.isCompleted(period)
          ? '${period.label} is already completed for Day ${widget.store.currentDay}.'
          : widget.store.isNightWaitingOnMorning
          ? 'Complete your Morning Check-In first to start the Night countdown.'
          : 'Night Check-In unlocks in ${widget.store.formattedNightCountdown}.';
      _showStatusSnackBar(message);
      return;
    }

    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (sheetContext) {
        return _CheckInSurveySheet(
          period: period,
          onSubmit:
              ({
                required mood,
                required stayedClean,
                required urgeLevel,
                required triggers,
                required note,
              }) {
                Navigator.of(sheetContext).pop();
                final outcome = widget.store.submitCheckIn(
                  period: period,
                  mood: mood,
                  stayedClean: stayedClean,
                  urgeLevel: urgeLevel,
                  triggers: triggers,
                  note: note,
                );
                showOutcomeOverlay(
                  context,
                  outcome: outcome,
                  streakDays: widget.store.streakDays,
                  dayNumber: widget.store.currentDay,
                  missedDays: widget.store.consecutiveMissedDays,
                  onMissedSurveySubmitted: (reason, text) {
                    widget.store.submitMissedSurvey(reason: reason, note: text);
                  },
                );
              },
        );
      },
    );
  }

  void _triggerOutcomePreview(DayOutcome outcome) {
    showOutcomeOverlay(
      context,
      outcome: outcome,
      streakDays: outcome == DayOutcome.complete
          ? math.max(widget.store.streakDays, 1)
          : widget.store.streakDays,
      dayNumber: widget.store.currentDay,
      missedDays: outcome == DayOutcome.missed
          ? math.min(
              SteadfastStore.maxConsecutiveMissedDays,
              widget.store.consecutiveMissedDays + 1,
            )
          : widget.store.consecutiveMissedDays,
      onMissedSurveySubmitted: (reason, text) {
        widget.store.submitMissedSurvey(reason: reason, note: text);
      },
    );
  }

  void _startTenSecondDemoTimer() {
    widget.store.startTenSecondTestCountdown();
    setState(() => _tabIndex = 0);
  }

  void _unlockNightNow() {
    widget.store.unlockNightNowForDemo();
    setState(() => _tabIndex = 0);
    _showStatusSnackBar('Night Check-In is now unlocked for testing.');
  }

  Widget _buildActiveTab(bool isWide) {
    switch (_tabIndex) {
      case 0:
        return _TodayTab(
          store: widget.store,
          isWide: isWide,
          onOpenCheckIn: _openCheckInSheet,
          onPreviewOutcome: _triggerOutcomePreview,
          onOpenInbox: _openAdminInbox,
        );
      case 1:
        return _HistoryTab(store: widget.store);
      case 2:
        return _LibraryTab(store: widget.store);
      case 3:
        return _GuideTab(store: widget.store);
      default:
        return _ProfileTab(
          store: widget.store,
          onOpenInbox: _openAdminInbox,
          onPreviewOutcome: _triggerOutcomePreview,
          onStartTenSecondCountdown: _startTenSecondDemoTimer,
          onUnlockNightNow: _unlockNightNow,
        );
    }
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final isWide = constraints.maxWidth >= 720;

        final content = Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 920),
            child: AnimatedSwitcher(
              duration: const Duration(milliseconds: 220),
              child: KeyedSubtree(
                key: ValueKey(_tabIndex),
                child: _buildActiveTab(isWide),
              ),
            ),
          ),
        );

        if (isWide) {
          return Scaffold(
            body: SafeArea(
              child: Row(
                children: [
                  NavigationRail(
                    selectedIndex: _tabIndex,
                    labelType: NavigationRailLabelType.all,
                    onDestinationSelected: (i) => setState(() => _tabIndex = i),
                    leading: const Padding(
                      padding: EdgeInsets.symmetric(vertical: 16),
                      child: _BrandMark(),
                    ),
                    destinations: const [
                      NavigationRailDestination(
                        icon: Icon(Icons.home_outlined),
                        selectedIcon: Icon(Icons.home_rounded),
                        label: Text('Today'),
                      ),
                      NavigationRailDestination(
                        icon: Icon(Icons.history_rounded),
                        selectedIcon: Icon(Icons.history_rounded),
                        label: Text('History'),
                      ),
                      NavigationRailDestination(
                        icon: Icon(Icons.menu_book_outlined),
                        selectedIcon: Icon(Icons.menu_book_rounded),
                        label: Text('Library'),
                      ),
                      NavigationRailDestination(
                        icon: Icon(Icons.psychology_outlined),
                        selectedIcon: Icon(Icons.psychology_rounded),
                        label: Text('Guide'),
                      ),
                      NavigationRailDestination(
                        icon: Icon(Icons.person_outline_rounded),
                        selectedIcon: Icon(Icons.person_rounded),
                        label: Text('Profile'),
                      ),
                    ],
                  ),
                  const VerticalDivider(
                    width: 1,
                    thickness: 1,
                    color: AppColors.border,
                  ),
                  Expanded(child: content),
                ],
              ),
            ),
          );
        }

        return Scaffold(
          body: SafeArea(child: content),
          bottomNavigationBar: DecoratedBox(
            decoration: const BoxDecoration(
              border: Border(top: BorderSide(color: AppColors.border)),
            ),
            child: NavigationBar(
              selectedIndex: _tabIndex,
              onDestinationSelected: (i) => setState(() => _tabIndex = i),
              destinations: const [
                NavigationDestination(
                  icon: Icon(Icons.home_outlined),
                  selectedIcon: Icon(Icons.home_rounded),
                  label: 'Today',
                ),
                NavigationDestination(
                  icon: Icon(Icons.history_rounded),
                  selectedIcon: Icon(Icons.history_rounded),
                  label: 'History',
                ),
                NavigationDestination(
                  icon: Icon(Icons.menu_book_outlined),
                  selectedIcon: Icon(Icons.menu_book_rounded),
                  label: 'Library',
                ),
                NavigationDestination(
                  icon: Icon(Icons.psychology_outlined),
                  selectedIcon: Icon(Icons.psychology_rounded),
                  label: 'Guide',
                ),
                NavigationDestination(
                  icon: Icon(Icons.person_outline_rounded),
                  selectedIcon: Icon(Icons.person_rounded),
                  label: 'Profile',
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _BrandMark extends StatelessWidget {
  const _BrandMark();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 40,
      height: 40,
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [AppColors.emeraldBright, AppColors.emerald],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(12),
      ),
      child: const Icon(
        Icons.shield_rounded,
        color: AppColors.background,
        size: 22,
      ),
    );
  }
}

enum _CheckInCardStatus { available, waitingOnMorning, countingDown, completed }

class _TodayTab extends StatelessWidget {
  const _TodayTab({
    required this.store,
    required this.isWide,
    required this.onOpenCheckIn,
    required this.onPreviewOutcome,
    required this.onOpenInbox,
  });

  final SteadfastStore store;
  final bool isWide;
  final void Function(CheckInPeriod period) onOpenCheckIn;
  final void Function(DayOutcome outcome) onPreviewOutcome;
  final VoidCallback onOpenInbox;

  String get _progressHeadline {
    if (store.completedTodayCount == 2) return 'Full day locked in!';
    if (store.isNightWaitingOnCountdown) return 'Night check-in unlocks soon';
    if (store.isNightUnlocked) return 'Night check-in is ready!';
    return 'Start with Morning check-in';
  }

  @override
  Widget build(BuildContext context) {
    final commitmentProgress =
        store.currentDay / SteadfastStore.totalCommitmentDays;

    final morningStatus = store.morningDone
        ? _CheckInCardStatus.completed
        : _CheckInCardStatus.available;

    final nightStatus = store.nightDone
        ? _CheckInCardStatus.completed
        : store.isNightWaitingOnMorning
        ? _CheckInCardStatus.waitingOnMorning
        : store.isNightWaitingOnCountdown
        ? _CheckInCardStatus.countingDown
        : _CheckInCardStatus.available;

    final nightSubtitle = switch (nightStatus) {
      _CheckInCardStatus.completed => 'Completed · Locked',
      _CheckInCardStatus.waitingOnMorning => 'Complete Morning first',
      _CheckInCardStatus.countingDown =>
        'Unlocks in ${store.formattedNightCountdown}',
      _CheckInCardStatus.available => 'Unlocked · Tap to check in',
    };

    final hasFailures = store.failedValidationCount > 0;

    return ListView(
      padding: const EdgeInsets.all(AppSpacing.md),
      children: [
        Row(
          children: [
            if (!isWide) ...[const _BrandMark(), const SizedBox(width: 12)],
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'STEADFAST',
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w800,
                      letterSpacing: 1.6,
                      color: AppColors.emeraldBright,
                    ),
                  ),
                  Text(
                    'Stay rooted, ${store.userProfile.fullName.split(' ').first}',
                    overflow: TextOverflow.ellipsis,
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                ],
              ),
            ),
            _StatusPill(
              icon: Icons.local_fire_department_rounded,
              label: '${store.streakDays}d streak',
              color: store.streakDays > 0
                  ? AppColors.amber
                  : AppColors.textMuted,
            ),
            const SizedBox(width: 8),
            InkWell(
              borderRadius: BorderRadius.circular(999),
              onTap: onOpenInbox,
              child: _StatusPill(
                icon: Icons.inbox_rounded,
                label: '${store.validationEvents.length}',
                color: hasFailures ? AppColors.rose : AppColors.emeraldBright,
              ),
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.lg),
        _SurfaceCard(
          gradient: const LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Color(0xFF102420), AppColors.surface],
          ),
          borderColor: AppColors.emerald.withValues(alpha: 0.35),
          child: Row(
            children: [
              SizedBox(
                width: 96,
                height: 96,
                child: CustomPaint(
                  painter: _RingProgressPainter(
                    progress: commitmentProgress.clamp(0.03, 1.0),
                    trackColor: AppColors.border,
                    progressColor: AppColors.emeraldBright,
                    strokeWidth: 9,
                  ),
                  child: Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          '${store.currentDay}',
                          style: const TextStyle(
                            fontSize: 24,
                            fontWeight: FontWeight.w800,
                            color: AppColors.textPrimary,
                            height: 1.0,
                          ),
                        ),
                        const Text(
                          'OF 30',
                          style: TextStyle(
                            fontSize: 10,
                            fontWeight: FontWeight.w700,
                            letterSpacing: 0.8,
                            color: AppColors.emeraldBright,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      _progressHeadline,
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                    const SizedBox(height: 6),
                    Text(
                      'Check in morning and night during your first 30 days. '
                      'Consecutive missed days: ${store.consecutiveMissedDays} / '
                      '${SteadfastStore.maxConsecutiveMissedDays}.',
                      style: Theme.of(context).textTheme.bodyMedium,
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        _MiniCheckBadge(label: 'AM', done: store.morningDone),
                        const SizedBox(width: 8),
                        _MiniCheckBadge(label: 'PM', done: store.nightDone),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: AppSpacing.md),
        IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(
                child: _CheckInActionCard(
                  period: CheckInPeriod.morning,
                  status: morningStatus,
                  subtitle: store.morningDone
                      ? 'Completed · Locked'
                      : 'Due ${store.morningReminder.format(context)}',
                  onTap: () => onOpenCheckIn(CheckInPeriod.morning),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _CheckInActionCard(
                  period: CheckInPeriod.night,
                  status: nightStatus,
                  subtitle: nightSubtitle,
                  progress: store.isNightWaitingOnCountdown
                      ? store.nightUnlockProgress
                      : null,
                  onTap: () => onOpenCheckIn(CheckInPeriod.night),
                ),
              ),
            ],
          ),
        ),
        if (store.isNightWaitingOnCountdown) ...[
          const SizedBox(height: 12),
          _CountdownBanner(store: store),
        ],
        const SizedBox(height: AppSpacing.md),
        SizedBox(
          width: double.infinity,
          child: OutlinedButton.icon(
            style: OutlinedButton.styleFrom(
              foregroundColor: AppColors.textPrimary,
              side: const BorderSide(color: AppColors.border),
              padding: const EdgeInsets.symmetric(vertical: 14),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(14),
              ),
            ),
            onPressed: () => onPreviewOutcome(store.todayOutcome),
            icon: const Icon(Icons.auto_awesome_rounded, size: 18),
            label: Text(
              store.completedTodayCount == 2
                  ? 'Replay 3D Day Celebration'
                  : store.completedTodayCount == 1
                  ? 'Preview Partial-Day 3D Message'
                  : 'Simulate Missed-Day Survey',
            ),
          ),
        ),
        if (store.settings.showDailyQuote) ...[
          const SizedBox(height: AppSpacing.md),
          _SurfaceCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const Icon(
                      Icons.format_quote_rounded,
                      color: AppColors.emeraldBright,
                      size: 20,
                    ),
                    const SizedBox(width: 6),
                    Text(
                      store.activeQuote.tag,
                      style: const TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w800,
                        letterSpacing: 1.0,
                        color: AppColors.emeraldBright,
                      ),
                    ),
                    const Spacer(),
                    IconButton(
                      tooltip: 'Next quote',
                      onPressed: store.nextQuote,
                      icon: const Icon(
                        Icons.refresh_rounded,
                        size: 18,
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ],
                ),
                Text(
                  '"${store.activeQuote.text}"',
                  style: const TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.w600,
                    color: AppColors.textPrimary,
                    height: 1.45,
                  ),
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    Text(
                      '— ${store.activeQuote.author}',
                      style: const TextStyle(
                        fontSize: 12,
                        color: AppColors.textSecondary,
                      ),
                    ),
                    const Spacer(),
                    const Icon(
                      Icons.devices_rounded,
                      size: 14,
                      color: AppColors.textMuted,
                    ),
                    const SizedBox(width: 5),
                    const Text(
                      'Phone · Pad · PC · TV',
                      style: TextStyle(
                        fontSize: 11,
                        color: AppColors.textMuted,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ],
    );
  }
}

class _CountdownBanner extends StatelessWidget {
  const _CountdownBanner({required this.store});
  final SteadfastStore store;

  @override
  Widget build(BuildContext context) {
    return _SurfaceCard(
      borderColor: AppColors.amber.withValues(alpha: 0.4),
      gradient: const LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [Color(0xFF2B1C07), AppColors.surface],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.timer_rounded, color: AppColors.amber, size: 18),
              const SizedBox(width: 8),
              const Expanded(
                child: Text(
                  'NIGHT CHECK-IN LOCKED',
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 1.1,
                    color: AppColors.amber,
                  ),
                ),
              ),
              Text(
                store.formattedNightCountdown,
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w800,
                  letterSpacing: 1.0,
                  color: AppColors.textPrimary,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          ClipRRect(
            borderRadius: BorderRadius.circular(999),
            child: LinearProgressIndicator(
              value: store.nightUnlockProgress,
              minHeight: 6,
              backgroundColor: AppColors.border,
              color: AppColors.amber,
            ),
          ),
          const SizedBox(height: 8),
          const Text(
            'Stay grounded through the day. Your Night Check-In unlocks automatically when the timer reaches 00:00:00.',
            style: TextStyle(
              fontSize: 12,
              color: AppColors.textSecondary,
              height: 1.4,
            ),
          ),
        ],
      ),
    );
  }
}

class _CheckInActionCard extends StatelessWidget {
  const _CheckInActionCard({
    required this.period,
    required this.status,
    required this.subtitle,
    required this.onTap,
    this.progress,
  });

  final CheckInPeriod period;
  final _CheckInCardStatus status;
  final String subtitle;
  final double? progress;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final isLocked =
        status == _CheckInCardStatus.waitingOnMorning ||
        status == _CheckInCardStatus.countingDown;
    final isDone = status == _CheckInCardStatus.completed;

    final accent = switch (status) {
      _CheckInCardStatus.completed => AppColors.emeraldBright,
      _CheckInCardStatus.countingDown => AppColors.amber,
      _CheckInCardStatus.waitingOnMorning => AppColors.slateMissed,
      _CheckInCardStatus.available =>
        period == CheckInPeriod.morning
            ? AppColors.amber
            : AppColors.emeraldBright,
    };

    final trailingIcon = switch (status) {
      _CheckInCardStatus.completed => Icons.check_circle_rounded,
      _CheckInCardStatus.countingDown => Icons.timer_outlined,
      _CheckInCardStatus.waitingOnMorning => Icons.lock_outline_rounded,
      _CheckInCardStatus.available => Icons.radio_button_unchecked_rounded,
    };

    final borderColor = switch (status) {
      _CheckInCardStatus.completed => AppColors.emerald.withValues(alpha: 0.55),
      _CheckInCardStatus.countingDown => AppColors.amber.withValues(
        alpha: 0.45,
      ),
      _CheckInCardStatus.waitingOnMorning => AppColors.border,
      _CheckInCardStatus.available => AppColors.border,
    };

    final gradient = isDone
        ? const LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Color(0xFF0E2920), AppColors.surface],
          )
        : status == _CheckInCardStatus.countingDown
        ? const LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Color(0xFF281C08), AppColors.surface],
          )
        : null;

    return InkWell(
      borderRadius: BorderRadius.circular(20),
      onTap: onTap,
      child: _SurfaceCard(
        borderColor: borderColor,
        gradient: gradient,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: accent.withValues(alpha: isLocked ? 0.12 : 0.16),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(period.icon, color: accent, size: 20),
                ),
                const Spacer(),
                Icon(
                  trailingIcon,
                  color: status == _CheckInCardStatus.available
                      ? AppColors.textMuted
                      : accent,
                  size: 22,
                ),
              ],
            ),
            const SizedBox(height: 14),
            Text(
              period == CheckInPeriod.morning ? 'Morning' : 'Night',
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                color: status == _CheckInCardStatus.waitingOnMorning
                    ? AppColors.textSecondary
                    : AppColors.textPrimary,
              ),
            ),
            const SizedBox(height: 3),
            Text(
              subtitle,
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: switch (status) {
                  _CheckInCardStatus.completed => AppColors.emeraldBright,
                  _CheckInCardStatus.countingDown => AppColors.amber,
                  _CheckInCardStatus.waitingOnMorning => AppColors.textMuted,
                  _CheckInCardStatus.available => AppColors.textSecondary,
                },
              ),
            ),
            if (progress != null) ...[
              const SizedBox(height: 10),
              ClipRRect(
                borderRadius: BorderRadius.circular(999),
                child: LinearProgressIndicator(
                  value: progress,
                  minHeight: 4,
                  backgroundColor: AppColors.border,
                  color: AppColors.amber,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _HistoryTab extends StatelessWidget {
  const _HistoryTab({required this.store});
  final SteadfastStore store;

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(AppSpacing.md),
      children: [
        Text(
          'Survey & Streak Log',
          style: Theme.of(context).textTheme.headlineSmall,
        ),
        const SizedBox(height: 4),
        const Text(
          'Every morning, night, and missed-day reflection is saved here to reveal your patterns.',
          style: TextStyle(fontSize: 13, color: AppColors.textSecondary),
        ),
        const SizedBox(height: AppSpacing.md),
        Row(
          children: [
            Expanded(
              child: _MetricTile(
                label: 'Streak',
                value: '${store.streakDays}d',
                color: AppColors.emeraldBright,
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: _MetricTile(
                label: 'Check-Ins',
                value: '${store.entries.length}',
                color: AppColors.amber,
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: _MetricTile(
                label: 'Missed',
                value: '${store.consecutiveMissedDays}/10',
                color: store.consecutiveMissedDays > 0
                    ? AppColors.rose
                    : AppColors.textSecondary,
              ),
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.lg),
        if (store.entries.isEmpty && store.missedSurveys.isEmpty)
          const _SurfaceCard(
            child: Column(
              children: [
                Icon(
                  Icons.history_rounded,
                  color: AppColors.textMuted,
                  size: 36,
                ),
                SizedBox(height: 10),
                Text(
                  'No check-ins recorded yet',
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                    color: AppColors.textPrimary,
                  ),
                ),
                SizedBox(height: 4),
                Text(
                  'Complete a Morning or Night check-in on the Today tab to see your timeline build up.',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 13,
                    color: AppColors.textSecondary,
                  ),
                ),
              ],
            ),
          ),
        ...store.entries.map(
          (entry) => Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: _SurfaceCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(entry.mood.icon, color: entry.mood.color, size: 20),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          'Day ${entry.dayNumber} · ${entry.period.label}',
                          style: const TextStyle(
                            fontWeight: FontWeight.w700,
                            color: AppColors.textPrimary,
                          ),
                        ),
                      ),
                      _StatusPill(
                        icon: entry.stayedClean
                            ? Icons.verified_rounded
                            : Icons.warning_amber_rounded,
                        label: entry.stayedClean ? 'Clean' : 'Slipped',
                        color: entry.stayedClean
                            ? AppColors.emeraldBright
                            : AppColors.rose,
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Mood: ${entry.mood.label}  ·  Urge level: ${entry.urgeLevel}/5',
                    style: const TextStyle(
                      fontSize: 12,
                      color: AppColors.textSecondary,
                    ),
                  ),
                  if (entry.triggers.isNotEmpty) ...[
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 6,
                      runSpacing: 6,
                      children: entry.triggers
                          .map(
                            (t) => Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 9,
                                vertical: 4,
                              ),
                              decoration: BoxDecoration(
                                color: AppColors.surfaceElevated,
                                borderRadius: BorderRadius.circular(999),
                              ),
                              child: Text(
                                t,
                                style: const TextStyle(
                                  fontSize: 11,
                                  color: AppColors.textSecondary,
                                ),
                              ),
                            ),
                          )
                          .toList(),
                    ),
                  ],
                  if (entry.note.isNotEmpty) ...[
                    const SizedBox(height: 8),
                    Text(
                      entry.note,
                      style: const TextStyle(
                        fontSize: 13,
                        color: AppColors.textPrimary,
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ),
        ...store.missedSurveys.map(
          (m) => Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: _SurfaceCard(
              borderColor: AppColors.rose.withValues(alpha: 0.4),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const Icon(
                        Icons.cloud_outlined,
                        color: AppColors.rose,
                        size: 18,
                      ),
                      const SizedBox(width: 8),
                      Text(
                        'Day ${m.dayNumber} · Missed Check-In',
                        style: const TextStyle(
                          fontWeight: FontWeight.w700,
                          color: AppColors.textPrimary,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Text(
                    'Barrier: ${m.reason}',
                    style: const TextStyle(
                      fontSize: 13,
                      color: AppColors.textSecondary,
                    ),
                  ),
                  if (m.note.isNotEmpty) ...[
                    const SizedBox(height: 4),
                    Text(
                      m.note,
                      style: const TextStyle(
                        fontSize: 13,
                        color: AppColors.textPrimary,
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _LibraryTab extends StatelessWidget {
  const _LibraryTab({required this.store});
  final SteadfastStore store;

  void _showPreviewNotice(BuildContext context, String title) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        backgroundColor: AppColors.surfaceElevated,
        content: Text(
          'EPUB reader & store checkout for "$title" arrives in Milestone 3.',
          style: const TextStyle(color: AppColors.textPrimary),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final active = store.activeReadingBook;

    return ListView(
      padding: const EdgeInsets.all(AppSpacing.md),
      children: [
        Text('eBook Library', style: Theme.of(context).textTheme.headlineSmall),
        const SizedBox(height: 4),
        const Text(
          'Free and paid books with automatic resume-where-you-left-off reminders.',
          style: TextStyle(fontSize: 13, color: AppColors.textSecondary),
        ),
        const SizedBox(height: AppSpacing.md),
        _SurfaceCard(
          gradient: const LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Color(0xFF192836), AppColors.surface],
          ),
          borderColor: AppColors.amber.withValues(alpha: 0.35),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'CONTINUE READING',
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w800,
                  letterSpacing: 1.1,
                  color: AppColors.amber,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                active.title,
                style: Theme.of(context).textTheme.titleMedium,
              ),
              const SizedBox(height: 2),
              Text(
                '${active.author} · ${active.chapterLabel}',
                style: const TextStyle(
                  fontSize: 12,
                  color: AppColors.textSecondary,
                ),
              ),
              const SizedBox(height: 12),
              ClipRRect(
                borderRadius: BorderRadius.circular(999),
                child: LinearProgressIndicator(
                  value: active.progress,
                  minHeight: 7,
                  backgroundColor: AppColors.border,
                  color: AppColors.amber,
                ),
              ),
              const SizedBox(height: 12),
              Align(
                alignment: Alignment.centerRight,
                child: FilledButton.icon(
                  style: FilledButton.styleFrom(
                    backgroundColor: AppColors.amber,
                    foregroundColor: AppColors.background,
                  ),
                  onPressed: () => _showPreviewNotice(context, active.title),
                  icon: const Icon(Icons.play_arrow_rounded, size: 18),
                  label: Text('Resume (${(active.progress * 100).round()}%)'),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: AppSpacing.lg),
        LayoutBuilder(
          builder: (context, constraints) {
            final cols = constraints.maxWidth >= 560 ? 2 : 1;
            const gap = 12.0;
            final cardWidth = (constraints.maxWidth - gap * (cols - 1)) / cols;

            return Wrap(
              spacing: gap,
              runSpacing: gap,
              children: SteadfastStore.catalogBooks.map((book) {
                return SizedBox(
                  width: cardWidth,
                  child: InkWell(
                    borderRadius: BorderRadius.circular(20),
                    onTap: () => _showPreviewNotice(context, book.title),
                    child: _SurfaceCard(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              const Icon(
                                Icons.auto_stories_rounded,
                                color: AppColors.emeraldBright,
                                size: 22,
                              ),
                              const Spacer(),
                              _StatusPill(
                                icon: book.isOwned
                                    ? Icons.check_circle_rounded
                                    : Icons.lock_outline_rounded,
                                label: book.isOwned ? 'Owned' : book.priceLabel,
                                color: book.isOwned
                                    ? AppColors.emeraldBright
                                    : AppColors.amber,
                              ),
                            ],
                          ),
                          const SizedBox(height: 12),
                          Text(
                            book.title,
                            style: const TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.w700,
                              color: AppColors.textPrimary,
                            ),
                          ),
                          const SizedBox(height: 3),
                          Text(
                            '${book.author} · ${book.category}',
                            style: const TextStyle(
                              fontSize: 12,
                              color: AppColors.textSecondary,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                );
              }).toList(),
            );
          },
        ),
      ],
    );
  }
}

class _GuideTab extends StatelessWidget {
  const _GuideTab({required this.store});
  final SteadfastStore store;

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(AppSpacing.md),
      children: [
        Text(
          'Spiritual AI Companion',
          style: Theme.of(context).textTheme.headlineSmall,
        ),
        const SizedBox(height: 4),
        const Text(
          'Choose your tradition for grounded, honest encouragement aligned to your faith.',
          style: TextStyle(fontSize: 13, color: AppColors.textSecondary),
        ),
        const SizedBox(height: AppSpacing.md),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: FaithTradition.values.map((tradition) {
              final selected = store.faith == tradition;
              return Padding(
                padding: const EdgeInsets.only(right: 8),
                child: InkWell(
                  borderRadius: BorderRadius.circular(999),
                  onTap: () => store.updateFaith(tradition),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 180),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 8,
                    ),
                    decoration: BoxDecoration(
                      color: selected
                          ? AppColors.emerald.withValues(alpha: 0.2)
                          : AppColors.surface,
                      borderRadius: BorderRadius.circular(999),
                      border: Border.all(
                        color: selected ? AppColors.emerald : AppColors.border,
                      ),
                    ),
                    child: Text(
                      tradition.label,
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: selected
                            ? FontWeight.w700
                            : FontWeight.w500,
                        color: selected
                            ? AppColors.emeraldBright
                            : AppColors.textSecondary,
                      ),
                    ),
                  ),
                ),
              );
            }).toList(),
          ),
        ),
        const SizedBox(height: AppSpacing.md),
        _SurfaceCard(
          borderColor: AppColors.emerald.withValues(alpha: 0.35),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                store.faith.label.toUpperCase(),
                style: const TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w800,
                  letterSpacing: 1.0,
                  color: AppColors.emeraldBright,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                store.faith.subtitle,
                style: const TextStyle(
                  fontSize: 12,
                  color: AppColors.textSecondary,
                ),
              ),
              const SizedBox(height: 12),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: AppColors.surfaceElevated,
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Text(
                  store.faith.dailyReflection,
                  style: const TextStyle(
                    fontSize: 14,
                    color: AppColors.textPrimary,
                    height: 1.45,
                  ),
                ),
              ),
              const SizedBox(height: 12),
              const Text(
                'Live AI chat securely connects through Supabase Edge Functions in Milestone 4.',
                style: TextStyle(fontSize: 12, color: AppColors.textMuted),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _ProfileTab extends StatelessWidget {
  const _ProfileTab({
    required this.store,
    required this.onOpenInbox,
    required this.onPreviewOutcome,
    required this.onStartTenSecondCountdown,
    required this.onUnlockNightNow,
  });

  final SteadfastStore store;
  final VoidCallback onOpenInbox;
  final void Function(DayOutcome outcome) onPreviewOutcome;
  final VoidCallback onStartTenSecondCountdown;
  final VoidCallback onUnlockNightNow;

  @override
  Widget build(BuildContext context) {
    final totalEvents = store.validationEvents.length;
    final failedEvents = store.failedValidationCount;
    final totalSurveys = store.totalSurveyResponses;

    return ListView(
      padding: const EdgeInsets.all(AppSpacing.md),
      children: [
        Text(
          'Profile & Account',
          style: Theme.of(context).textTheme.headlineSmall,
        ),
        const SizedBox(height: 4),
        const Text(
          'Manage your details, app settings, saved cards, and validation logs.',
          style: TextStyle(fontSize: 13, color: AppColors.textSecondary),
        ),
        const SizedBox(height: AppSpacing.md),
        AccountHubSection(store: store),
        const SizedBox(height: AppSpacing.md),
        _SurfaceCard(
          borderColor: failedEvents > 0
              ? AppColors.rose.withValues(alpha: 0.45)
              : AppColors.emerald.withValues(alpha: 0.35),
          gradient: const LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Color(0xFF132230), AppColors.surface],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  const Icon(
                    Icons.fact_check_rounded,
                    color: AppColors.emeraldBright,
                    size: 18,
                  ),
                  const SizedBox(width: 8),
                  const Expanded(
                    child: Text(
                      'OWNER TOOLS · VALIDATION INBOX',
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w800,
                        letterSpacing: 1.0,
                        color: AppColors.emeraldBright,
                      ),
                    ),
                  ),
                  if (failedEvents > 0)
                    _StatusPill(
                      icon: Icons.error_outline_rounded,
                      label: '$failedEvents failed',
                      color: AppColors.rose,
                    ),
                ],
              ),
              const SizedBox(height: 8),
              const Text(
                'Inspect every sign-up check, sign-in attempt, profile update, setting change, survey answer, and payment card validation.',
                style: TextStyle(
                  fontSize: 12,
                  color: AppColors.textSecondary,
                  height: 1.4,
                ),
              ),
              const SizedBox(height: 10),
              Text(
                '$totalEvents event(s)  ·  $failedEvents failed  ·  $totalSurveys survey answer(s)',
                style: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                  color: AppColors.textPrimary,
                ),
              ),
              const SizedBox(height: 12),
              SizedBox(
                width: double.infinity,
                child: FilledButton.icon(
                  style: FilledButton.styleFrom(
                    backgroundColor: AppColors.emerald,
                    foregroundColor: AppColors.background,
                    padding: const EdgeInsets.symmetric(vertical: 13),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  onPressed: onOpenInbox,
                  icon: const Icon(Icons.inbox_rounded, size: 18),
                  label: const Text(
                    'Open Validation & Survey Inbox',
                    style: TextStyle(fontWeight: FontWeight.w800),
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: AppSpacing.md),
        _SurfaceCard(
          borderColor: AppColors.amber.withValues(alpha: 0.3),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'MILESTONE 1 TEST CONTROLS',
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w800,
                  letterSpacing: 1.0,
                  color: AppColors.amber,
                ),
              ),
              const SizedBox(height: 6),
              const Text(
                'Preview every 3D motion state, the Night countdown lock, and the 10-day lockout vault right now (removed before launch).',
                style: TextStyle(fontSize: 12, color: AppColors.textSecondary),
              ),
              const SizedBox(height: 12),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  OutlinedButton.icon(
                    onPressed: store.nightDone
                        ? null
                        : onStartTenSecondCountdown,
                    icon: const Icon(Icons.timer_rounded, size: 16),
                    label: const Text('10s Night Countdown'),
                  ),
                  OutlinedButton.icon(
                    onPressed: store.nightDone ? null : onUnlockNightNow,
                    icon: const Icon(Icons.lock_open_rounded, size: 16),
                    label: const Text('Unlock Night Now'),
                  ),
                  OutlinedButton(
                    onPressed: () => onPreviewOutcome(DayOutcome.complete),
                    child: const Text('2/2 Celebration'),
                  ),
                  OutlinedButton(
                    onPressed: () => onPreviewOutcome(DayOutcome.partial),
                    child: const Text('1/2 Encouragement'),
                  ),
                  OutlinedButton(
                    onPressed: () => onPreviewOutcome(DayOutcome.missed),
                    child: const Text('0/2 Missed Survey'),
                  ),
                  OutlinedButton(
                    onPressed: store.simulateNextDay,
                    child: Text('Next Day (Day ${store.currentDay + 1})'),
                  ),
                  OutlinedButton(
                    style: OutlinedButton.styleFrom(
                      foregroundColor: AppColors.rose,
                      side: BorderSide(
                        color: AppColors.rose.withValues(alpha: 0.5),
                      ),
                    ),
                    onPressed: store.triggerDemoLockout,
                    child: const Text('Test 10-Day Lock'),
                  ),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _CheckInSurveySheet extends StatefulWidget {
  const _CheckInSurveySheet({required this.period, required this.onSubmit});

  final CheckInPeriod period;
  final void Function({
    required MoodOption mood,
    required bool stayedClean,
    required int urgeLevel,
    required List<String> triggers,
    required String note,
  })
  onSubmit;

  @override
  State<_CheckInSurveySheet> createState() => _CheckInSurveySheetState();
}

class _CheckInSurveySheetState extends State<_CheckInSurveySheet> {
  MoodOption _mood = MoodOption.steady;
  bool _stayedClean = true;
  double _urgeLevel = 2;
  final Set<String> _selectedTriggers = {};
  final TextEditingController _noteController = TextEditingController();

  @override
  void dispose() {
    _noteController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(
        bottom: MediaQuery.of(context).viewInsets.bottom,
      ),
      child: Container(
        constraints: BoxConstraints(
          maxHeight: MediaQuery.of(context).size.height * 0.9,
        ),
        decoration: const BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
          border: Border(top: BorderSide(color: AppColors.border)),
        ),
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(AppSpacing.lg),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Container(
                  width: 42,
                  height: 4,
                  decoration: BoxDecoration(
                    color: AppColors.border,
                    borderRadius: BorderRadius.circular(999),
                  ),
                ),
              ),
              const SizedBox(height: AppSpacing.md),
              Row(
                children: [
                  Icon(widget.period.icon, color: AppColors.emeraldBright),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          widget.period.label,
                          style: Theme.of(context).textTheme.titleMedium,
                        ),
                        Text(
                          widget.period.subtitle,
                          style: const TextStyle(
                            fontSize: 12,
                            color: AppColors.textSecondary,
                          ),
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    onPressed: () => Navigator.of(context).pop(),
                    icon: const Icon(Icons.close_rounded),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.md),
              const Text(
                'How are you feeling right now?',
                style: TextStyle(fontWeight: FontWeight.w700),
              ),
              const SizedBox(height: 10),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: MoodOption.values.map((m) {
                  final selected = _mood == m;
                  return InkWell(
                    borderRadius: BorderRadius.circular(14),
                    onTap: () => setState(() => _mood = m),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 160),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 9,
                      ),
                      decoration: BoxDecoration(
                        color: selected
                            ? m.color.withValues(alpha: 0.18)
                            : AppColors.surfaceElevated,
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(
                          color: selected ? m.color : AppColors.border,
                        ),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(m.icon, size: 17, color: m.color),
                          const SizedBox(width: 6),
                          Text(
                            m.label,
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: selected
                                  ? FontWeight.w700
                                  : FontWeight.w500,
                              color: AppColors.textPrimary,
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                }).toList(),
              ),
              const SizedBox(height: AppSpacing.md),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 8,
                ),
                decoration: BoxDecoration(
                  color: AppColors.surfaceElevated,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: AppColors.border),
                ),
                child: Row(
                  children: [
                    const Expanded(
                      child: Text(
                        'Did you stay clean since last check-in?',
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                    Switch(
                      value: _stayedClean,
                      onChanged: (v) => setState(() => _stayedClean = v),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.md),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'Urge intensity',
                    style: TextStyle(fontWeight: FontWeight.w700),
                  ),
                  Text(
                    '${_urgeLevel.round()} / 5',
                    style: const TextStyle(
                      fontWeight: FontWeight.w700,
                      color: AppColors.emeraldBright,
                    ),
                  ),
                ],
              ),
              Slider(
                value: _urgeLevel,
                min: 1,
                max: 5,
                divisions: 4,
                activeColor: _urgeLevel >= 4
                    ? AppColors.rose
                    : _urgeLevel >= 3
                    ? AppColors.amber
                    : AppColors.emeraldBright,
                inactiveColor: AppColors.border,
                onChanged: (v) => setState(() => _urgeLevel = v),
              ),
              const SizedBox(height: 6),
              const Text(
                'Top triggers (optional)',
                style: TextStyle(fontWeight: FontWeight.w700),
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: SteadfastStore.availableTriggers.map((trigger) {
                  final selected = _selectedTriggers.contains(trigger);
                  return InkWell(
                    borderRadius: BorderRadius.circular(999),
                    onTap: () {
                      setState(() {
                        if (selected) {
                          _selectedTriggers.remove(trigger);
                        } else {
                          _selectedTriggers.add(trigger);
                        }
                      });
                    },
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 7,
                      ),
                      decoration: BoxDecoration(
                        color: selected
                            ? AppColors.emerald.withValues(alpha: 0.2)
                            : AppColors.surfaceElevated,
                        borderRadius: BorderRadius.circular(999),
                        border: Border.all(
                          color: selected
                              ? AppColors.emerald
                              : AppColors.border,
                        ),
                      ),
                      child: Text(
                        trigger,
                        style: TextStyle(
                          fontSize: 12,
                          color: selected
                              ? AppColors.emeraldBright
                              : AppColors.textSecondary,
                        ),
                      ),
                    ),
                  );
                }).toList(),
              ),
              const SizedBox(height: AppSpacing.md),
              TextField(
                controller: _noteController,
                maxLines: 2,
                style: const TextStyle(color: AppColors.textPrimary),
                decoration: const InputDecoration(
                  hintText:
                      'Short reflection on what helped or challenged you...',
                ),
              ),
              const SizedBox(height: AppSpacing.lg),
              SizedBox(
                width: double.infinity,
                child: FilledButton(
                  style: FilledButton.styleFrom(
                    backgroundColor: AppColors.emerald,
                    foregroundColor: AppColors.background,
                    padding: const EdgeInsets.symmetric(vertical: 15),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                  ),
                  onPressed: () {
                    widget.onSubmit(
                      mood: _mood,
                      stayedClean: _stayedClean,
                      urgeLevel: _urgeLevel.round(),
                      triggers: _selectedTriggers.toList(),
                      note: _noteController.text,
                    );
                  },
                  child: const Text(
                    'Complete Check-In',
                    style: TextStyle(fontSize: 15, fontWeight: FontWeight.w800),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _LockedAccountView extends StatelessWidget {
  const _LockedAccountView({required this.store});
  final SteadfastStore store;

  void _openPurchasedVault(BuildContext context) {
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: AppColors.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (context) {
        final owned = store.purchasedVaultBooks;
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(AppSpacing.lg),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Purchased Books Vault',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                const SizedBox(height: 6),
                const Text(
                  'Even when accountability features are locked, paid eBooks remain permanently accessible here.',
                  style: TextStyle(
                    fontSize: 12,
                    color: AppColors.textSecondary,
                  ),
                ),
                const SizedBox(height: 16),
                ...owned.map(
                  (book) => ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: const Icon(
                      Icons.auto_stories_rounded,
                      color: AppColors.amber,
                    ),
                    title: Text(book.title),
                    subtitle: Text('${book.author} · ${book.chapterLabel}'),
                    trailing: const Icon(Icons.arrow_forward_rounded),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(AppSpacing.lg),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 440),
              child: _SurfaceCard(
                borderColor: AppColors.rose.withValues(alpha: 0.5),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      padding: const EdgeInsets.all(18),
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: AppColors.rose.withValues(alpha: 0.14),
                      ),
                      child: const Icon(
                        Icons.lock_rounded,
                        color: AppColors.rose,
                        size: 40,
                      ),
                    ),
                    const SizedBox(height: 18),
                    Text(
                      'Accountability Locked',
                      textAlign: TextAlign.center,
                      style: Theme.of(context).textTheme.headlineSmall,
                    ),
                    const SizedBox(height: 10),
                    const Text(
                      'This profile missed 10 consecutive days of check-ins. '
                      'Daily tracking, streaks, and AI coaching are permanently paused. '
                      'Your purchased eBooks stay unlocked below.',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 13,
                        color: AppColors.textSecondary,
                        height: 1.5,
                      ),
                    ),
                    const SizedBox(height: 22),
                    SizedBox(
                      width: double.infinity,
                      child: FilledButton.icon(
                        style: FilledButton.styleFrom(
                          backgroundColor: AppColors.amber,
                          foregroundColor: AppColors.background,
                          padding: const EdgeInsets.symmetric(vertical: 14),
                        ),
                        onPressed: () => _openPurchasedVault(context),
                        icon: const Icon(Icons.menu_book_rounded),
                        label: const Text('Open Purchased Books Vault'),
                      ),
                    ),
                    const SizedBox(height: 10),
                    TextButton(
                      onPressed: store.resetDemoAccount,
                      child: const Text(
                        'Exit Lock Preview (Milestone 1 Demo)',
                        style: TextStyle(color: AppColors.textSecondary),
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

class _SurfaceCard extends StatelessWidget {
  const _SurfaceCard({required this.child, this.gradient, this.borderColor});

  final Widget child;
  final Gradient? gradient;
  final Color? borderColor;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: gradient == null ? AppColors.surface : null,
        gradient: gradient,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: borderColor ?? AppColors.border),
      ),
      child: child,
    );
  }
}

class _StatusPill extends StatelessWidget {
  const _StatusPill({
    required this.icon,
    required this.label,
    required this.color,
  });

  final IconData icon;
  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.14),
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: color.withValues(alpha: 0.35)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: color),
          const SizedBox(width: 5),
          Text(
            label,
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w700,
              color: color,
            ),
          ),
        ],
      ),
    );
  }
}

class _MiniCheckBadge extends StatelessWidget {
  const _MiniCheckBadge({required this.label, required this.done});
  final String label;
  final bool done;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: done
            ? AppColors.emerald.withValues(alpha: 0.18)
            : AppColors.surfaceElevated,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: done ? AppColors.emerald : AppColors.border),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            done ? Icons.check_rounded : Icons.schedule_rounded,
            size: 13,
            color: done ? AppColors.emeraldBright : AppColors.textMuted,
          ),
          const SizedBox(width: 4),
          Text(
            label,
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w800,
              color: done ? AppColors.emeraldBright : AppColors.textSecondary,
            ),
          ),
        ],
      ),
    );
  }
}

class _MetricTile extends StatelessWidget {
  const _MetricTile({
    required this.label,
    required this.value,
    required this.color,
  });

  final String label;
  final String value;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return _SurfaceCard(
      child: Column(
        children: [
          Text(
            value,
            style: TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.w800,
              color: color,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            label,
            style: const TextStyle(
              fontSize: 11,
              color: AppColors.textSecondary,
            ),
          ),
        ],
      ),
    );
  }
}

class _RingProgressPainter extends CustomPainter {
  const _RingProgressPainter({
    required this.progress,
    required this.trackColor,
    required this.progressColor,
    required this.strokeWidth,
  });

  final double progress;
  final Color trackColor;
  final Color progressColor;
  final double strokeWidth;

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = (math.min(size.width, size.height) - strokeWidth) / 2;
    final rect = Rect.fromCircle(center: center, radius: radius);

    canvas.drawCircle(
      center,
      radius,
      Paint()
        ..color = trackColor
        ..style = PaintingStyle.stroke
        ..strokeWidth = strokeWidth,
    );

    canvas.drawArc(
      rect,
      -math.pi / 2,
      2 * math.pi * progress.clamp(0.0, 1.0),
      false,
      Paint()
        ..color = progressColor
        ..style = PaintingStyle.stroke
        ..strokeWidth = strokeWidth
        ..strokeCap = StrokeCap.round,
    );
  }

  @override
  bool shouldRepaint(covariant _RingProgressPainter oldDelegate) {
    return oldDelegate.progress != progress ||
        oldDelegate.progressColor != progressColor;
  }
}

class _ResetPasswordView extends StatefulWidget {
  const _ResetPasswordView({required this.store});
  final SteadfastStore store;

  @override
  State<_ResetPasswordView> createState() => _ResetPasswordViewState();
}

class _ResetPasswordViewState extends State<_ResetPasswordView> {
  final TextEditingController _passwordCtrl = TextEditingController();
  final TextEditingController _confirmCtrl = TextEditingController();
  String? _errorMessage;
  bool _isSaving = false;

  @override
  void dispose() {
    _passwordCtrl.dispose();
    _confirmCtrl.dispose();
    super.dispose();
  }

  Future<void> _saveNewPassword() async {
    FocusScope.of(context).unfocus();
    setState(() {
      _isSaving = true;
      _errorMessage = null;
    });

    final error = await widget.store.completePasswordReset(
      newPassword: _passwordCtrl.text,
      confirmPassword: _confirmCtrl.text,
    );

    if (!mounted) return;
    setState(() {
      _isSaving = false;
      _errorMessage = error;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(AppSpacing.lg),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 420),
              child: _SurfaceCard(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const Icon(
                      Icons.lock_reset_rounded,
                      color: AppColors.emeraldBright,
                      size: 40,
                    ),
                    const SizedBox(height: 12),
                    Text(
                      'Set a New Password',
                      textAlign: TextAlign.center,
                      style: Theme.of(context).textTheme.headlineSmall,
                    ),
                    const SizedBox(height: 6),
                    const Text(
                      'Use at least 8 characters with both letters and numbers.',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 13,
                        color: AppColors.textSecondary,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.md),
                    TextField(
                      controller: _passwordCtrl,
                      obscureText: true,
                      decoration: const InputDecoration(
                        labelText: 'New password',
                      ),
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: _confirmCtrl,
                      obscureText: true,
                      decoration: const InputDecoration(
                        labelText: 'Confirm new password',
                      ),
                    ),
                    if (_errorMessage != null) ...[
                      const SizedBox(height: 12),
                      Text(
                        _errorMessage!,
                        style: const TextStyle(
                          fontSize: 12,
                          color: AppColors.rose,
                        ),
                      ),
                    ],
                    const SizedBox(height: AppSpacing.lg),
                    FilledButton(
                      style: FilledButton.styleFrom(
                        backgroundColor: AppColors.emerald,
                        foregroundColor: AppColors.background,
                        padding: const EdgeInsets.symmetric(vertical: 14),
                      ),
                      onPressed: _isSaving ? null : _saveNewPassword,
                      child: _isSaving
                          ? const SizedBox(
                              width: 18,
                              height: 18,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            )
                          : const Text(
                              'Update Password',
                              style: TextStyle(fontWeight: FontWeight.w800),
                            ),
                    ),
                    const SizedBox(height: 8),
                    TextButton(
                      onPressed: widget.store.signOut,
                      child: const Text(
                        'Cancel & Sign Out',
                        style: TextStyle(color: AppColors.textSecondary),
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
