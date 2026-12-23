import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../core/theme/app_theme.dart';
import '../core/theme/color_lerp.dart';
import '../models/order_model.dart';
import '../models/cart_item_model.dart';
import '../models/drink_model.dart';
import '../providers/order_provider.dart';
import '../providers/cart_provider.dart';
import '../repositories/drinks_repository.dart';
import '../widgets/bottom_nav.dart';
import '../widgets/app_button.dart';

const _accent = AppTheme.accentDefault;

class OrderHistoryScreen extends ConsumerWidget {
  const OrderHistoryScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final historyAsync = ref.watch(orderHistoryProvider);

    return Scaffold(
      bottomNavigationBar: const BottomNav(currentIndex: 3),
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 16),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Row(
                children: [
                  Text(
                    'ORDER HISTORY',
                    style: AppFonts.heading(
                      fontSize: 28,
                      fontWeight: FontWeight.w700,
                      letterSpacing: -0.02,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            Expanded(
              child: historyAsync.when(
                loading: () => const Center(
                  child: CircularProgressIndicator(color: _accent),
                ),
                error: (e, _) => Center(
                  child: Text(
                    'Error: $e',
                    style: const TextStyle(color: AppTheme.danger),
                  ),
                ),
                data: (orders) {
                  if (orders.isEmpty) {
                    return _EmptyHistory();
                  }
                  return ListView.builder(
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    itemCount: orders.length,
                    itemBuilder: (context, index) {
                      return _OrderHistoryCard(
                        order: orders[index],
                        onReorder: () => _reorder(context, ref, orders[index]),
                      );
                    },
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _reorder(
    BuildContext context,
    WidgetRef ref,
    OrderModel order,
  ) async {
    final drinksRepo = DrinksRepository();
    final cartNotifier = ref.read(cartProvider.notifier);
    for (final item in order.items) {
      DrinkModel? drink;
      try {
        drink = await drinksRepo.getDrinkById(item.drinkId);
      } catch (_) {
        drink = null;
      }
      final flavorColors = drink?.flavorColors ??
          const FlavorColor(
            liquidTop: Color(0xFF8B5A2B),
            liquidMid: Color(0xFF6F4320),
            liquidBot: Color(0xFF5A3618),
            foam: Color(0xFFF5E6D3),
            bgFrom: Color(0xFF1A1A2E),
            bgTo: Color(0xFF16213E),
            accent: Color(0xFF8B5A2B),
          );
      cartNotifier.addItem(
        CartItemModel(
          drinkId: item.drinkId,
          name: item.name,
          size: item.size,
          quantity: item.quantity,
          price: item.price,
          flavorColors: flavorColors,
        ),
      );
    }
    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Added to cart')),
      );
      context.go('/order');
    }
  }
}

class _OrderHistoryCard extends StatelessWidget {
  final OrderModel order;
  final VoidCallback onReorder;

  const _OrderHistoryCard({required this.order, required this.onReorder});

  @override
  Widget build(BuildContext context) {
    final statusColor = _statusColor(order.status);
    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppTheme.card,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppTheme.border),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF0E1A2B).withValues(alpha: 0.05),
            blurRadius: 20,
            spreadRadius: -12,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                '#${order.orderId.substring(0, 8).toUpperCase()}',
                style: const TextStyle(
                  color: AppTheme.foreground,
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: statusColor.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  order.status.replaceAll('_', ' ').toUpperCase(),
                  style: TextStyle(
                    color: statusColor,
                    fontSize: 10,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 0.6,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            _formatDate(order.createdAt),
            style: TextStyle(
              color: AppTheme.foreground.withValues(alpha: 0.4),
              fontSize: 12,
            ),
          ),
          const SizedBox(height: 12),
          ...order.items.map(
            (item) => Padding(
              padding: const EdgeInsets.only(bottom: 4),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Text(
                      '${item.quantity}× ${item.name} (${item.size})',
                      style: TextStyle(
                        color: AppTheme.foreground.withValues(alpha: 0.6),
                        fontSize: 13,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                  Text(
                    '₱${(item.price * item.quantity).toStringAsFixed(0)}',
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
          Container(
            margin: const EdgeInsets.only(top: 8),
            height: 0.5,
            color: AppTheme.foreground.withValues(alpha: 0.08),
          ),
          const SizedBox(height: 10),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Total',
                style: const TextStyle(
                  color: AppTheme.foreground,
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                ),
              ),
              Text(
                '₱${order.totalAmount.toStringAsFixed(0)}',
                style: const TextStyle(
                  color: _accent,
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          AppButton(
            expand: true,
            variant: AppButtonVariant.secondary,
            label: 'Reorder',
            onTap: onReorder,
          ),
        ],
      ),
    );
  }

  Color _statusColor(String status) {
    switch (status) {
      case 'delivered':
        return Colors.green;
      case 'cancelled':
        return AppTheme.danger;
      default:
        return _accent;
    }
  }

  String _formatDate(DateTime dt) {
    const months = [
      'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
      'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec',
    ];
    return '${months[dt.month - 1]} ${dt.day}, ${dt.year}  •  ${dt.hour.toString().padLeft(2, '0')}:${dt.minute.toString().padLeft(2, '0')}';
  }
}

class _EmptyHistory extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 100,
            height: 100,
            decoration: BoxDecoration(
              color: _accent.withValues(alpha: 0.06),
              shape: BoxShape.circle,
              border: Border.all(color: _accent.withValues(alpha: 0.1)),
            ),
            child: Icon(
              Icons.receipt_long_outlined,
              size: 44,
              color: _accent.withValues(alpha: 0.35),
            ),
          ),
          const SizedBox(height: 24),
          const Text(
            'No orders yet',
            style: TextStyle(
              color: AppTheme.foreground,
              fontSize: 18,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Your past orders will appear here',
            style: TextStyle(
              color: AppTheme.foreground.withValues(alpha: 0.35),
              fontSize: 13,
            ),
          ),
          const SizedBox(height: 24),
          AppButton(
            variant: AppButtonVariant.secondary,
            label: 'Browse Menu',
            onTap: () => context.go('/menu'),
          ),
        ],
      ),
    );
  }
}
