import 'dart:math' as math;

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/app_theme.dart';
import 'checkin_models.dart';

Future<void> showOutcomeOverlay(
  BuildContext context, {
  required DayOutcome outcome,
  required int streakDays,
  required int dayNumber,
  required int missedDays,
  required void Function(String reason, String note) onMissedSurveySubmitted,
}) {
  return showGeneralDialog<void>(
    context: context,
    barrierDismissible: outcome != DayOutcome.missed,
    barrierLabel: 'Day Outcome',
    barrierColor: Colors.black.withValues(alpha: 0.78),
    transitionDuration: const Duration(milliseconds: 360),
    pageBuilder: (context, animation, secondaryAnimation) {
      return _OutcomeOverlayContent(
        outcome: outcome,
        streakDays: streakDays,
        dayNumber: dayNumber,
        missedDays: missedDays,
        onMissedSurveySubmitted: onMissedSurveySubmitted,
      );
    },
    transitionBuilder: (context, animation, secondaryAnimation, child) {
      final scale = animation.drive(
        Tween<double>(
          begin: 0.90,
          end: 1.0,
        ).chain(CurveTween(curve: Curves.easeOutCubic)),
      );
      return FadeTransition(
        opacity: animation,
        child: ScaleTransition(scale: scale, child: child),
      );
    },
  );
}

class _OutcomeOverlayContent extends StatefulWidget {
  const _OutcomeOverlayContent({
    required this.outcome,
    required this.streakDays,
    required this.dayNumber,
    required this.missedDays,
    required this.onMissedSurveySubmitted,
  });

  final DayOutcome outcome;
  final int streakDays;
  final int dayNumber;
  final int missedDays;
  final void Function(String reason, String note) onMissedSurveySubmitted;

  @override
  State<_OutcomeOverlayContent> createState() => _OutcomeOverlayContentState();
}

class _OutcomeOverlayContentState extends State<_OutcomeOverlayContent>
    with TickerProviderStateMixin {
  late final AnimationController _entryController;
  late final AnimationController _ambientController;
  late final AnimationController _burstController;
  final TextEditingController _noteController = TextEditingController();

  String _selectedReason = SteadfastStore.missedReasons.first;

  @override
  void initState() {
    super.initState();
    _entryController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1100),
    )..forward();

    _ambientController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 5400),
    )..repeat();

    _burstController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 3200),
    )..forward();

    switch (widget.outcome) {
      case DayOutcome.complete:
        HapticFeedback.heavyImpact();
      case DayOutcome.partial:
        HapticFeedback.mediumImpact();
      case DayOutcome.missed:
        HapticFeedback.lightImpact();
    }
  }

  @override
  void dispose() {
    _entryController.dispose();
    _ambientController.dispose();
    _burstController.dispose();
    _noteController.dispose();
    super.dispose();
  }

  Color get _accentColor {
    switch (widget.outcome) {
      case DayOutcome.complete:
        return AppColors.emeraldBright;
      case DayOutcome.partial:
        return AppColors.amber;
      case DayOutcome.missed:
        return AppColors.slateMissed;
    }
  }

  Color get _secondaryGlow {
    switch (widget.outcome) {
      case DayOutcome.complete:
        return AppColors.gold;
      case DayOutcome.partial:
        return const Color(0xFFFDE68A);
      case DayOutcome.missed:
        return AppColors.rose;
    }
  }

  IconData get _emblemIcon {
    switch (widget.outcome) {
      case DayOutcome.complete:
        return Icons.emoji_events_rounded;
      case DayOutcome.partial:
        return Icons.auto_awesome_rounded;
      case DayOutcome.missed:
        return Icons.cloud_outlined;
    }
  }

  String get _eyebrow {
    switch (widget.outcome) {
      case DayOutcome.complete:
        return 'DAY ${widget.dayNumber} · 2 OF 2 COMPLETE';
      case DayOutcome.partial:
        return 'DAY ${widget.dayNumber} · 1 OF 2 COMPLETE';
      case DayOutcome.missed:
        return 'DAY ${widget.dayNumber} · MISSED CHECK-IN';
    }
  }

  String get _headline {
    switch (widget.outcome) {
      case DayOutcome.complete:
        return 'Victory Earned Today';
      case DayOutcome.partial:
        return 'You Showed Up — Keep Rising';
      case DayOutcome.missed:
        return 'We Missed You Today';
    }
  }

  String get _writeUp {
    switch (widget.outcome) {
      case DayOutcome.complete:
        final streakText = widget.streakDays <= 1
            ? 'Your full-day streak starts right here.'
            : 'That locks in ${widget.streakDays} straight full days.';
        return 'You honored both your morning intention and your evening reflection. '
            '$streakText Every promise you keep to yourself rewires your mind for freedom.';
      case DayOutcome.partial:
        return 'Completing one check-in is far stronger than staying silent. '
            'Carry that momentum forward—tomorrow, aim to protect both morning and night '
            'to unlock your full-day victory celebration.';
      case DayOutcome.missed:
        final remaining = math.max(
          0,
          SteadfastStore.maxConsecutiveMissedDays - widget.missedDays,
        );
        return 'Today slipped past without a check-in. No shame—just honest awareness. '
            'Tell us what got in the way so we can help you rebound tomorrow. '
            '($remaining consecutive days left before accountability locks.)';
    }
  }

  @override
  Widget build(BuildContext context) {
    return Material(
      type: MaterialType.transparency,
      child: Stack(
        children: [
          Positioned.fill(
            child: IgnorePointer(
              child: AnimatedBuilder(
                animation: Listenable.merge([
                  _ambientController,
                  _burstController,
                ]),
                builder: (context, _) {
                  return CustomPaint(
                    painter: _ParticleFieldPainter(
                      outcome: widget.outcome,
                      ambientProgress: _ambientController.value,
                      burstProgress: _burstController.value,
                    ),
                  );
                },
              ),
            ),
          ),
          SafeArea(
            child: Center(
              child: SingleChildScrollView(
                padding: EdgeInsets.fromLTRB(
                  AppSpacing.lg,
                  AppSpacing.lg,
                  AppSpacing.lg,
                  AppSpacing.lg + MediaQuery.of(context).viewInsets.bottom,
                ),
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 460),
                  child: Container(
                    padding: const EdgeInsets.all(AppSpacing.lg),
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [
                          Color.lerp(AppColors.surface, _accentColor, 0.14)!,
                          AppColors.surface,
                        ],
                      ),
                      borderRadius: BorderRadius.circular(28),
                      border: Border.all(
                        color: _accentColor.withValues(alpha: 0.45),
                        width: 1.2,
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: _accentColor.withValues(alpha: 0.28),
                          blurRadius: 48,
                          spreadRadius: 2,
                        ),
                      ],
                    ),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        _build3DEmblem(),
                        const SizedBox(height: AppSpacing.md),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 5,
                          ),
                          decoration: BoxDecoration(
                            color: _accentColor.withValues(alpha: 0.14),
                            borderRadius: BorderRadius.circular(999),
                            border: Border.all(
                              color: _accentColor.withValues(alpha: 0.35),
                            ),
                          ),
                          child: Text(
                            _eyebrow,
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w800,
                              letterSpacing: 1.0,
                              color: _accentColor,
                            ),
                          ),
                        ),
                        const SizedBox(height: 14),
                        Text(
                          _headline,
                          textAlign: TextAlign.center,
                          style: Theme.of(context).textTheme.headlineSmall,
                        ),
                        const SizedBox(height: 10),
                        Text(
                          _writeUp,
                          textAlign: TextAlign.center,
                          style: Theme.of(context).textTheme.bodyMedium,
                        ),
                        if (widget.outcome == DayOutcome.missed) ...[
                          const SizedBox(height: AppSpacing.md),
                          _buildMissedSurvey(),
                        ],
                        const SizedBox(height: AppSpacing.lg),
                        SizedBox(
                          width: double.infinity,
                          child: FilledButton(
                            style: FilledButton.styleFrom(
                              backgroundColor:
                                  widget.outcome == DayOutcome.missed
                                  ? AppColors.textPrimary
                                  : _accentColor,
                              foregroundColor: AppColors.background,
                              padding: const EdgeInsets.symmetric(vertical: 15),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(16),
                              ),
                            ),
                            onPressed: () {
                              if (widget.outcome == DayOutcome.missed) {
                                widget.onMissedSurveySubmitted(
                                  _selectedReason,
                                  _noteController.text,
                                );
                              }
                              Navigator.of(context).pop();
                            },
                            child: Text(
                              widget.outcome == DayOutcome.complete
                                  ? 'Celebrate & Continue'
                                  : widget.outcome == DayOutcome.partial
                                  ? 'Keep Moving Forward'
                                  : 'Save Reflection',
                              style: const TextStyle(
                                fontSize: 15,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          ),
                        ),
                      ],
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

  Widget _build3DEmblem() {
    return AnimatedBuilder(
      animation: Listenable.merge([_entryController, _ambientController]),
      builder: (context, _) {
        final entryScale = Curves.easeOutBack.transform(_entryController.value);
        final angle = _ambientController.value * 2 * math.pi;
        final rotateY =
            math.sin(angle) *
            (widget.outcome == DayOutcome.complete ? 0.45 : 0.24);
        final rotateX =
            math.cos(angle) *
            (widget.outcome == DayOutcome.complete ? 0.18 : 0.08);
        final bobY =
            math.sin(angle * 2) *
            (widget.outcome == DayOutcome.missed ? 3.0 : 6.0);

        return SizedBox(
          height: 124,
          child: Center(
            child: Transform.translate(
              offset: Offset(0, bobY),
              child: Transform.scale(
                scale: entryScale.clamp(0.2, 1.18),
                child: Transform(
                  alignment: Alignment.center,
                  transform: Matrix4.identity()
                    ..setEntry(3, 2, 0.0016)
                    ..rotateY(rotateY)
                    ..rotateX(rotateX),
                  child: Container(
                    width: 98,
                    height: 98,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      gradient: RadialGradient(
                        center: const Alignment(-0.3, -0.35),
                        radius: 0.9,
                        colors: [
                          Colors.white.withValues(alpha: 0.35),
                          _accentColor,
                          Color.lerp(_accentColor, Colors.black, 0.55)!,
                        ],
                      ),
                      border: Border.all(
                        color: _secondaryGlow.withValues(alpha: 0.7),
                        width: 2.5,
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: _accentColor.withValues(alpha: 0.55),
                          blurRadius: 34,
                          spreadRadius: 4,
                        ),
                      ],
                    ),
                    child: Icon(
                      _emblemIcon,
                      size: 46,
                      color: widget.outcome == DayOutcome.missed
                          ? AppColors.textPrimary
                          : AppColors.background,
                    ),
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildMissedSurvey() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.background.withValues(alpha: 0.65),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'What got in the way today?',
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w700,
              color: AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: 10),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: SteadfastStore.missedReasons.map((reason) {
              final selected = _selectedReason == reason;
              return InkWell(
                borderRadius: BorderRadius.circular(999),
                onTap: () => setState(() => _selectedReason = reason),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 180),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 7,
                  ),
                  decoration: BoxDecoration(
                    color: selected
                        ? AppColors.rose.withValues(alpha: 0.20)
                        : AppColors.surfaceElevated,
                    borderRadius: BorderRadius.circular(999),
                    border: Border.all(
                      color: selected ? AppColors.rose : AppColors.border,
                    ),
                  ),
                  child: Text(
                    reason,
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                      color: selected
                          ? AppColors.textPrimary
                          : AppColors.textSecondary,
                    ),
                  ),
                ),
              );
            }).toList(),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _noteController,
            maxLines: 2,
            style: const TextStyle(fontSize: 13, color: AppColors.textPrimary),
            decoration: const InputDecoration(
              hintText: 'Optional note to your future self...',
            ),
          ),
        ],
      ),
    );
  }
}

class _Particle {
  const _Particle({
    required this.angle,
    required this.distance,
    required this.size,
    required this.phase,
    required this.xFactor,
    required this.color,
  });

  final double angle;
  final double distance;
  final double size;
  final double phase;
  final double xFactor;
  final Color color;
}

class _ParticleFieldPainter extends CustomPainter {
  _ParticleFieldPainter({
    required this.outcome,
    required this.ambientProgress,
    required this.burstProgress,
  }) : _particles = _generateParticles(outcome);

  final DayOutcome outcome;
  final double ambientProgress;
  final double burstProgress;
  final List<_Particle> _particles;

  static List<_Particle> _generateParticles(DayOutcome outcome) {
    final rng = math.Random(42);
    final colors = switch (outcome) {
      DayOutcome.complete => const [
        AppColors.emeraldBright,
        AppColors.gold,
        Color(0xFF38BDF8),
        Colors.white,
      ],
      DayOutcome.partial => const [
        AppColors.amber,
        Color(0xFFFDE68A),
        AppColors.emeraldBright,
      ],
      DayOutcome.missed => const [AppColors.slateMissed, Color(0xFF475569)],
    };

    final count = switch (outcome) {
      DayOutcome.complete => 58,
      DayOutcome.partial => 26,
      DayOutcome.missed => 24,
    };

    return List.generate(count, (i) {
      return _Particle(
        angle: rng.nextDouble() * 2 * math.pi,
        distance: 0.25 + rng.nextDouble() * 0.72,
        size: outcome == DayOutcome.complete
            ? 5 + rng.nextDouble() * 8
            : 3 + rng.nextDouble() * 4,
        phase: rng.nextDouble(),
        xFactor: rng.nextDouble(),
        color: colors[i % colors.length],
      );
    });
  }

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height * 0.42);
    final maxRadius = math.min(size.width, size.height) * 0.62;

    if (outcome == DayOutcome.complete) {
      final ringProgress = Curves.easeOut.transform(burstProgress);
      final ringPaint = Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3 * (1 - ringProgress * 0.7)
        ..color = AppColors.emeraldBright.withValues(
          alpha: (1 - ringProgress) * 0.55,
        );
      canvas.drawCircle(center, maxRadius * ringProgress, ringPaint);

      final secondRing = ((burstProgress - 0.14).clamp(0.0, 1.0));
      if (secondRing > 0) {
        final ring2Paint = Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2
          ..color = AppColors.gold.withValues(alpha: (1 - secondRing) * 0.4);
        canvas.drawCircle(center, maxRadius * 0.9 * secondRing, ring2Paint);
      }

      for (final p in _particles) {
        final eased = Curves.easeOutCubic.transform(
          (burstProgress * 1.15).clamp(0.0, 1.0),
        );
        final drift =
            math.sin(ambientProgress * 2 * math.pi + p.phase * 6) * 14;
        final radius = maxRadius * p.distance * eased;
        final x = center.dx + math.cos(p.angle) * radius + drift;
        final y =
            center.dy +
            math.sin(p.angle) * radius +
            burstProgress * 46 * (0.4 + p.phase);
        final alpha = (1.0 - burstProgress * 0.55).clamp(0.15, 1.0);
        final paint = Paint()..color = p.color.withValues(alpha: alpha);

        canvas.save();
        canvas.translate(x, y);
        canvas.rotate(p.angle + ambientProgress * 2 * math.pi);
        final spinScale = math.cos(ambientProgress * 4 * math.pi + p.phase * 8);
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            Rect.fromCenter(
              center: Offset.zero,
              width: p.size * 1.4,
              height: p.size * (0.35 + spinScale.abs() * 0.65),
            ),
            const Radius.circular(2),
          ),
          paint,
        );
        canvas.restore();
      }
    } else if (outcome == DayOutcome.partial) {
      for (final p in _particles) {
        final yProgress = (p.phase + ambientProgress) % 1.0;
        final x =
            p.xFactor * size.width +
            math.sin(yProgress * math.pi * 2 + p.phase * 4) * 18;
        final y = size.height * (1.0 - yProgress);
        final alpha = math.sin(yProgress * math.pi) * 0.55;
        canvas.drawCircle(
          Offset(x, y),
          p.size,
          Paint()..color = p.color.withValues(alpha: alpha),
        );
      }
    } else {
      for (final p in _particles) {
        final yProgress = (p.phase + ambientProgress * 1.35) % 1.0;
        final x = p.xFactor * size.width;
        final y = yProgress * size.height;
        final paint = Paint()
          ..color = p.color.withValues(alpha: 0.25)
          ..strokeWidth = 1.6
          ..strokeCap = StrokeCap.round;
        canvas.drawLine(Offset(x, y), Offset(x - 2, y + 18), paint);
      }
    }
  }

  @override
  bool shouldRepaint(covariant _ParticleFieldPainter oldDelegate) => true;
}
