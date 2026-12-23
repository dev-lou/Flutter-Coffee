import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../providers/order_provider.dart';
import '../models/order_model.dart';
import '../core/theme/app_theme.dart';
import '../widgets/bottom_nav.dart';
import '../widgets/app_button.dart';

const _accent = AppTheme.accentDefault;

class TrackingScreen extends ConsumerStatefulWidget {
  const TrackingScreen({super.key});

  @override
  ConsumerState<TrackingScreen> createState() => _TrackingScreenState();
}

class _TrackingScreenState extends ConsumerState<TrackingScreen>
    with TickerProviderStateMixin {
  Timer? _countdownTimer;
  int _remainingSeconds = 0;

  late final AnimationController _pulseController;
  late final AnimationController _staggerController;

  @override
  void initState() {
    super.initState();
    _startCountdown();
    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1500),
    )..repeat(reverse: true);
    _staggerController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1000),
    )..forward();
  }

  void _startCountdown() {
    _countdownTimer = Timer.periodic(const Duration(seconds: 1), (_) {
      final order = ref.read(activeOrderProvider).value;
      if (order == null) return;
      if (_remainingSeconds > 0) {
        setState(() => _remainingSeconds--);
      }
      _advanceStatus(order);
    });
  }

  Future<void> _advanceStatus(OrderModel order) async {
    final total = order.estimatedMinutes * 60;
    if (total <= 0) return;
    final elapsed = total - _remainingSeconds;
    String next;
    if (_remainingSeconds <= 0) {
      next = 'delivered';
    } else if (elapsed >= (total * 0.5).round()) {
      next = 'on_the_way';
    } else if (elapsed >= (total * 0.25).round()) {
      next = 'brewing';
    } else {
      next = 'confirmed';
    }
    if (next != order.status) {
      try {
        await ref
            .read(ordersRepositoryProvider)
            .updateOrderStatus(order.orderId, next);
      } catch (_) {}
    }
  }

  @override
  void dispose() {
    _countdownTimer?.cancel();
    _pulseController.dispose();
    _staggerController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final orderAsync = ref.watch(activeOrderProvider);

    return Scaffold(
      bottomNavigationBar: const BottomNav(currentIndex: 3),
      body: SafeArea(
        child: orderAsync.when(
          loading: () =>
              const Center(child: CircularProgressIndicator(color: _accent)),
          error: (e, _) => Center(
            child: Text(
              'Error: $e',
              style: const TextStyle(color: AppTheme.danger),
            ),
          ),
          data: (order) {
            if (order == null) return const _EmptyTracking();

            if (_remainingSeconds == 0 && order.estimatedMinutes > 0) {
              _remainingSeconds = order.estimatedMinutes * 60;
            }

            final statusSteps = [
              {
                'key': 'confirmed',
                'title': 'Order Confirmed',
                'icon': Icons.check_circle_outline,
              },
              {'key': 'brewing', 'title': 'Brewing', 'icon': Icons.local_cafe},
              {
                'key': 'on_the_way',
                'title': 'On the Way',
                'icon': Icons.delivery_dining,
              },
              {'key': 'delivered', 'title': 'Done!', 'icon': Icons.celebration},
            ];

            final currentIndex = statusSteps.indexWhere(
              (s) => s['key'] == order.status,
            );
            final stepIndex = currentIndex < 0 ? 0 : currentIndex;

            return SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SizedBox(height: 16),
                  // Header
                  FadeTransition(
                    opacity: CurvedAnimation(
                      parent: _staggerController,
                      curve: const Interval(0.0, 0.4),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          'ORDER TRACKING',
                          style: AppFonts.heading(
                            fontSize: 28,
                            fontWeight: FontWeight.w700,
                            letterSpacing: -0.02,
                          ),
                        ),
                        IconButton(
                          icon: const Icon(Icons.history_rounded),
                          color: _accent,
                          onPressed: () => context.go('/history'),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 6),
                  FadeTransition(
                    opacity: CurvedAnimation(
                      parent: _staggerController,
                      curve: const Interval(0.1, 0.5),
                    ),
                    child: Text(
                      'Order #${order.orderId.substring(0, 8).toUpperCase()}',
                      style: TextStyle(
                        color: AppTheme.foreground.withValues(alpha: 0.35),
                        fontSize: 13,
                        letterSpacing: 0.5,
                      ),
                    ),
                  ),
                  const SizedBox(height: 28),

                  // Barista card
                  FadeTransition(
                    opacity: CurvedAnimation(
                      parent: _staggerController,
                      curve: const Interval(0.15, 0.55),
                    ),
                    child: SlideTransition(
                      position:
                          Tween<Offset>(
                            begin: const Offset(0, 0.15),
                            end: Offset.zero,
                          ).animate(
                            CurvedAnimation(
                              parent: _staggerController,
                              curve: const Interval(0.15, 0.55),
                            ),
                          ),
                      child: Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: AppTheme.card,
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(color: AppTheme.border),
                          boxShadow: [
                            BoxShadow(
                              color: const Color(0xFF0E1A2B).withValues(
                                alpha: 0.05,
                              ),
                              blurRadius: 22,
                              spreadRadius: -12,
                              offset: const Offset(0, 10),
                            ),
                          ],
                        ),
                        child: Row(
                          children: [
                            Container(
                              width: 48,
                              height: 48,
                              decoration: BoxDecoration(
                                color: _accent.withValues(alpha: 0.12),
                                shape: BoxShape.circle,
                              ),
                              child: const Icon(
                                Icons.person_outline_rounded,
                                color: _accent,
                              ),
                            ),
                            const SizedBox(width: 14),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'Your Barista',
                                    style: TextStyle(
                                      color: AppTheme.foreground.withValues(
                                        alpha: 0.4,
                                      ),
                                      fontSize: 12,
                                    ),
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    order.barista,
                                    style: const TextStyle(
                                      color: AppTheme.foreground,
                                      fontSize: 16,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 10,
                                vertical: 6,
                              ),
                              decoration: BoxDecoration(
                                color: _accent.withValues(alpha: 0.1),
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: Row(
                                children: [
                                  Icon(
                                    Icons.star_rounded,
                                    color: _accent,
                                    size: 16,
                                  ),
                                  const SizedBox(width: 4),
                                  const Text(
                                    '4.9',
                                    style: TextStyle(
                                      color: AppTheme.foreground,
                                      fontSize: 13,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 28),

                  // Countdown
                  FadeTransition(
                    opacity: CurvedAnimation(
                      parent: _staggerController,
                      curve: const Interval(0.2, 0.6),
                    ),
                    child: Center(
                      child: Column(
                        children: [
                          AnimatedBuilder(
                            animation: _pulseController,
                            builder: (context, child) {
                              return Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 36,
                                  vertical: 20,
                                ),
                                decoration: BoxDecoration(
                                  color: AppTheme.card,
                                  borderRadius: BorderRadius.circular(28),
                                  border: Border.all(
                                    color: _accent.withValues(
                                      alpha:
                                          0.25 + _pulseController.value * 0.25,
                                    ),
                                  ),
                                  boxShadow: [
                                    BoxShadow(
                                      color: _accent.withValues(
                                        alpha:
                                            0.08 +
                                            _pulseController.value * 0.06,
                                      ),
                                      blurRadius: 30,
                                      spreadRadius: -8,
                                      offset: const Offset(0, 14),
                                    ),
                                  ],
                                ),
                                child: child,
                              );
                            },
                            child: Column(
                              children: [
                                AnimatedSwitcher(
                                  duration: const Duration(milliseconds: 300),
                                  child: Text(
                                    _formatTime(_remainingSeconds),
                                    key: ValueKey(_remainingSeconds),
                                    style: AppFonts.price(
                                      fontSize: 46,
                                      fontWeight: FontWeight.w600,
                                      color: _accent,
                                      letterSpacing: -0.02,
                                    ),
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  'Estimated time remaining',
                                  style: TextStyle(
                                    color: AppTheme.foreground.withValues(alpha: 0.35),
                                    fontSize: 12,
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 32),

                  // Status steps
                  ...statusSteps.asMap().entries.map((entry) {
                    final i = entry.key;
                    final step = entry.value;
                    final isCompleted = i < stepIndex;
                    final isActive = i == stepIndex;

                    return FadeTransition(
                      opacity: CurvedAnimation(
                        parent: _staggerController,
                        curve: Interval(0.3 + i * 0.12, 0.6 + i * 0.12),
                      ),
                      child: SlideTransition(
                        position:
                            Tween<Offset>(
                              begin: const Offset(0, 0.2),
                              end: Offset.zero,
                            ).animate(
                              CurvedAnimation(
                                parent: _staggerController,
                                curve: Interval(0.3 + i * 0.12, 0.6 + i * 0.12),
                              ),
                            ),
                        child: Padding(
                          padding: const EdgeInsets.only(bottom: 12),
                          child: Row(
                            children: [
                              if (i > 0)
                                SizedBox(
                                  width: 30,
                                  child: AnimatedContainer(
                                    duration: const Duration(milliseconds: 600),
                                    width: 2,
                                    height: 24,
                                    decoration: BoxDecoration(
                                      color: i <= stepIndex
                                          ? _accent.withValues(alpha: 0.4)
                                          : AppTheme.foreground.withValues(
                                              alpha: 0.06,
                                            ),
                                      borderRadius: BorderRadius.circular(1),
                                    ),
                                  ),
                                ),
                              Expanded(
                                child: _PremiumStatusStep(
                                  title: step['title'] as String,
                                  subtitle: isCompleted
                                      ? 'Completed'
                                      : isActive
                                      ? 'In progress'
                                      : 'Waiting',
                                  icon: step['icon'] as IconData,
                                  isActive: isActive,
                                  isCompleted: isCompleted,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    );
                  }),
                  const SizedBox(height: 24),

                  // Order summary
                  FadeTransition(
                    opacity: CurvedAnimation(
                      parent: _staggerController,
                      curve: const Interval(0.7, 1.0),
                    ),
                    child: Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: AppTheme.foreground.withValues(alpha: 0.02),
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(
                          color: AppTheme.foreground.withValues(alpha: 0.05),
                        ),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'Order Summary',
                            style: TextStyle(
                              color: AppTheme.foreground,
                              fontSize: 15,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          const SizedBox(height: 14),
                          ...order.items.asMap().entries.map(
                            (e) => FadeTransition(
                              opacity: CurvedAnimation(
                                parent: _staggerController,
                                curve: Interval(
                                  0.75 + e.key * 0.05,
                                  0.95 + e.key * 0.05,
                                ),
                              ),
                              child: Padding(
                                padding: const EdgeInsets.only(bottom: 10),
                                child: Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                  children: [
                                    Text(
                                      '${e.value.quantity}× ${e.value.name} (${e.value.size})',
                                      style: TextStyle(
                                        color: AppTheme.foreground.withValues(
                                          alpha: 0.5,
                                        ),
                                        fontSize: 13,
                                        fontWeight: FontWeight.w500,
                                      ),
                                    ),
                                    Text(
                                      '₱${(e.value.price * e.value.quantity).toStringAsFixed(0)}',
                                      style: const TextStyle(
                                        color: AppTheme.foreground,
                                        fontSize: 13,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                          Container(
                            margin: const EdgeInsets.only(top: 6),
                            height: 0.5,
                            color: AppTheme.foreground.withValues(alpha: 0.08),
                          ),
                          const SizedBox(height: 12),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              const Text(
                                'Total',
                                style: TextStyle(
                                  color: AppTheme.foreground,
                                  fontSize: 15,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                              Text(
                                '₱${order.totalAmount.toStringAsFixed(0)}',
                                style: const TextStyle(
                                  color: _accent,
                                  fontSize: 17,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 24),

                  // Reorder
                  if (order.status == 'delivered')
                    FadeTransition(
                      opacity: CurvedAnimation(
                        parent: _staggerController,
                        curve: const Interval(0.85, 1.0),
                      ),
                      child: AppButton(
                        expand: true,
                        label: 'Order Again',
                        onTap: () => context.go('/menu'),
                      ),
                    ),
                  const SizedBox(height: 32),
                ],
              ),
            );
          },
        ),
      ),
    );
  }

  String _formatTime(int seconds) {
    final m = (seconds / 60).floor();
    final s = seconds % 60;
    return '${m.toString().padLeft(2, '0')}:${s.toString().padLeft(2, '0')}';
  }
}

// ─── Premium status step ─────────────────────────────────────────────────

class _PremiumStatusStep extends StatelessWidget {
  final String title;
  final String subtitle;
  final IconData icon;
  final bool isActive;
  final bool isCompleted;

  const _PremiumStatusStep({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.isActive,
    required this.isCompleted,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: isActive
            ? _accent.withValues(alpha: 0.06)
            : AppTheme.foreground.withValues(alpha: 0.02),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: isActive
              ? _accent.withValues(alpha: 0.2)
              : AppTheme.foreground.withValues(alpha: 0.04),
        ),
        boxShadow: isActive
            ? [
                BoxShadow(
                  color: _accent.withValues(alpha: 0.06),
                  blurRadius: 16,
                  offset: const Offset(0, 2),
                ),
              ]
            : [],
      ),
      child: Row(
        children: [
          AnimatedContainer(
            duration: const Duration(milliseconds: 400),
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: isCompleted || isActive
                  ? _accent.withValues(alpha: 0.12)
                  : AppTheme.foreground.withValues(alpha: 0.04),
              shape: BoxShape.circle,
            ),
            child: Icon(
              isCompleted ? Icons.check_circle : icon,
              color: isCompleted || isActive
                  ? _accent
                  : AppTheme.foreground.withValues(alpha: 0.25),
              size: 20,
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: TextStyle(
                    color: isActive || isCompleted
                        ? AppTheme.foreground
                        : AppTheme.foreground.withValues(alpha: 0.35),
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  subtitle,
                  style: TextStyle(
                    color: isActive
                        ? _accent.withValues(alpha: 0.8)
                        : AppTheme.foreground.withValues(alpha: 0.25),
                    fontSize: 12,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),
          if (isActive)
            AnimatedBuilder(
              animation: AlwaysStoppedAnimation(1.0),
              builder: (_, __) => Container(
                width: 8,
                height: 8,
                decoration: BoxDecoration(
                  color: _accent,
                  shape: BoxShape.circle,
                  boxShadow: [
                    BoxShadow(
                      color: _accent.withValues(alpha: 0.5),
                      blurRadius: 8,
                    ),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }
}

// ─── Empty state ─────────────────────────────────────────────────────────

class _EmptyTracking extends StatefulWidget {
  const _EmptyTracking();

  @override
  State<_EmptyTracking> createState() => _EmptyTrackingState();
}

class _EmptyTrackingState extends State<_EmptyTracking>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c;

  @override
  void initState() {
    super.initState();
    _c = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1200),
    )..forward();
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          FadeTransition(
            opacity: CurvedAnimation(parent: _c, curve: Curves.easeOut),
            child: ScaleTransition(
              scale: Tween(
                begin: 0.8,
                end: 1.0,
              ).animate(CurvedAnimation(parent: _c, curve: Curves.easeOutBack)),
              child: Container(
                width: 100,
                height: 100,
                decoration: BoxDecoration(
                  color: _accent.withValues(alpha: 0.06),
                  shape: BoxShape.circle,
                  border: Border.all(color: _accent.withValues(alpha: 0.1)),
                ),
                child: Icon(
                  Icons.track_changes_outlined,
                  size: 44,
                  color: _accent.withValues(alpha: 0.35),
                ),
              ),
            ),
          ),
          const SizedBox(height: 24),
          FadeTransition(
            opacity: CurvedAnimation(
              parent: _c,
              curve: const Interval(0.3, 1.0),
            ),
            child: const Text(
              'No active order',
              style: TextStyle(
                color: AppTheme.foreground,
                fontSize: 18,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          const SizedBox(height: 8),
          FadeTransition(
            opacity: CurvedAnimation(
              parent: _c,
              curve: const Interval(0.5, 1.0),
            ),
            child: Text(
              'Place an order to track it here',
              style: TextStyle(
                color: AppTheme.foreground.withValues(alpha: 0.35),
                fontSize: 13,
              ),
            ),
          ),
          const SizedBox(height: 24),
          FadeTransition(
            opacity: CurvedAnimation(
              parent: _c,
              curve: const Interval(0.6, 1.0),
            ),
            child: AppButton(
              variant: AppButtonVariant.secondary,
              label: 'Order Something',
              onTap: () => context.go('/menu'),
            ),
          ),
        ],
      ),
    );
  }
}
