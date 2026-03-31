import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:uuid/uuid.dart';
import '../models/order_model.dart';
import '../providers/cart_provider.dart';
import '../providers/auth_provider.dart';
import '../providers/order_provider.dart';
import '../repositories/user_repository.dart';
import '../widgets/bottom_nav.dart';

const _accent = Color(0xFFC8860A);

class OrderScreen extends ConsumerStatefulWidget {
  const OrderScreen({super.key});

  @override
  ConsumerState<OrderScreen> createState() => _OrderScreenState();
}

class _OrderScreenState extends ConsumerState<OrderScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _entryController;

  @override
  void initState() {
    super.initState();
    _entryController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 800),
    )..forward();
  }

  @override
  void dispose() {
    _entryController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final cart = ref.watch(cartProvider);
    final cartNotifier = ref.read(cartProvider.notifier);

    return Scaffold(
      bottomNavigationBar: const BottomNav(currentIndex: 2),
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 16),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'Your Order',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 28,
                      fontWeight: FontWeight.w700,
                      fontFamily: 'serif',
                    ),
                  ),
                  if (cart.items.isNotEmpty)
                    AnimatedSwitcher(
                      duration: const Duration(milliseconds: 300),
                      child: Text(
                        '${cart.items.length} item${cart.items.length == 1 ? '' : 's'}',
                        key: ValueKey(cart.items.length),
                        style: TextStyle(
                          color: _accent.withValues(alpha: 0.7),
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                ],
              ),
            ),
            const SizedBox(height: 16),

            // Cart items
            Expanded(
              child: cart.items.isEmpty
                  ? _EmptyCart()
                  : ListView.builder(
                      padding: const EdgeInsets.symmetric(horizontal: 20),
                      itemCount: cart.items.length,
                      itemBuilder: (context, index) {
                        final item = cart.items[index];
                        return SlideTransition(
                          position:
                              Tween<Offset>(
                                begin: const Offset(1, 0),
                                end: Offset.zero,
                              ).animate(
                                CurvedAnimation(
                                  parent: _entryController,
                                  curve: Interval(
                                    (index * 0.1).clamp(0.0, 0.6),
                                    (0.4 + index * 0.1).clamp(0.0, 1.0),
                                    curve: Curves.easeOutCubic,
                                  ),
                                ),
                              ),
                          child: FadeTransition(
                            opacity: CurvedAnimation(
                              parent: _entryController,
                              curve: Interval(
                                (index * 0.1).clamp(0.0, 0.6),
                                (0.5 + index * 0.1).clamp(0.0, 1.0),
                              ),
                            ),
                            child: Dismissible(
                              key: ValueKey(
                                '${item.drinkId}_${item.size}_$index',
                              ),
                              direction: DismissDirection.endToStart,
                              background: Container(
                                margin: const EdgeInsets.only(bottom: 12),
                                decoration: BoxDecoration(
                                  color: Colors.redAccent.withValues(
                                    alpha: 0.15,
                                  ),
                                  borderRadius: BorderRadius.circular(16),
                                ),
                                alignment: Alignment.centerRight,
                                padding: const EdgeInsets.only(right: 24),
                                child: const Icon(
                                  Icons.delete_outline_rounded,
                                  color: Colors.redAccent,
                                  size: 24,
                                ),
                              ),
                              onDismissed: (_) => cartNotifier.removeItem(
                                item.drinkId,
                                item.size,
                              ),
                              child: _CartItemCard(item: item),
                            ),
                          ),
                        );
                      },
                    ),
            ),

            if (cart.items.isNotEmpty) ...[
              // Delivery type
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: Row(
                  children: [
                    Expanded(
                      child: _PremiumToggleChip(
                        label: 'Pickup',
                        icon: Icons.store_outlined,
                        isSelected: cart.deliveryType == 'pickup',
                        onTap: () => cartNotifier.setDeliveryType('pickup'),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: _PremiumToggleChip(
                        label: 'Delivery',
                        icon: Icons.delivery_dining_outlined,
                        isSelected: cart.deliveryType == 'delivery',
                        onTap: () => cartNotifier.setDeliveryType('delivery'),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 12),

              // Payment method
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: Row(
                  children: [
                    Expanded(
                      child: _PremiumToggleChip(
                        label: 'GCash',
                        icon: Icons.account_balance_wallet_outlined,
                        isSelected: cart.paymentMethod == 'gcash',
                        onTap: () => cartNotifier.setPaymentMethod('gcash'),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: _PremiumToggleChip(
                        label: 'Card',
                        icon: Icons.credit_card_outlined,
                        isSelected: cart.paymentMethod == 'card',
                        onTap: () => cartNotifier.setPaymentMethod('card'),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: _PremiumToggleChip(
                        label: 'Cash',
                        icon: Icons.payments_outlined,
                        isSelected: cart.paymentMethod == 'cash',
                        onTap: () => cartNotifier.setPaymentMethod('cash'),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),

              // Points preview
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 14,
                  ),
                  decoration: BoxDecoration(
                    color: _accent.withValues(alpha: 0.06),
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: _accent.withValues(alpha: 0.12)),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Row(
                        children: [
                          Icon(
                            Icons.stars_rounded,
                            color: _accent.withValues(alpha: 0.6),
                            size: 18,
                          ),
                          const SizedBox(width: 8),
                          Text(
                            'Points you\'ll earn',
                            style: TextStyle(
                              color: Colors.white.withValues(alpha: 0.5),
                              fontSize: 13,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ],
                      ),
                      AnimatedSwitcher(
                        duration: const Duration(milliseconds: 400),
                        transitionBuilder: (child, anim) =>
                            ScaleTransition(scale: anim, child: child),
                        child: Text(
                          '+${cart.pointsEarned} pts',
                          key: ValueKey(cart.pointsEarned),
                          style: const TextStyle(
                            color: _accent,
                            fontSize: 15,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),

              // Animated total + button
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 400),
                  curve: Curves.easeOutCubic,
                  width: double.infinity,
                  height: 56,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(16),
                    gradient: const LinearGradient(
                      colors: [_accent, Color(0xFFE09A10)],
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: _accent.withValues(alpha: 0.35),
                        blurRadius: 20,
                        offset: const Offset(0, 6),
                      ),
                    ],
                  ),
                  child: Material(
                    color: Colors.transparent,
                    child: InkWell(
                      borderRadius: BorderRadius.circular(16),
                      onTap: () => _placeOrder(context, ref),
                      child: Center(
                        child: AnimatedSwitcher(
                          duration: const Duration(milliseconds: 350),
                          transitionBuilder: (child, anim) =>
                              FadeTransition(opacity: anim, child: child),
                          child: Text(
                            'Place Order  •  ₱${cart.total.toStringAsFixed(0)}',
                            key: ValueKey(cart.total),
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 16,
                              fontWeight: FontWeight.w700,
                              letterSpacing: 0.5,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Future<void> _placeOrder(BuildContext context, WidgetRef ref) async {
    final cart = ref.read(cartProvider);
    final uid = ref.read(authStateProvider).value?.id;
    if (uid == null || cart.items.isEmpty) return;

    final orderId = const Uuid().v4();
    final order = OrderModel(
      orderId: orderId,
      userId: uid,
      items: cart.items
          .map(
            (item) => OrderItem(
              drinkId: item.drinkId,
              name: item.name,
              size: item.size,
              quantity: item.quantity,
              price: item.price,
            ),
          )
          .toList(),
      totalAmount: cart.total,
      pointsEarned: cart.pointsEarned,
      deliveryType: cart.deliveryType,
      paymentMethod: cart.paymentMethod,
      barista: 'Alex',
      estimatedMinutes: 10,
    );

    try {
      await ref.read(ordersRepositoryProvider).createOrder(order);

      final user = ref.read(userDocProvider).value;
      if (user != null) {
        await UserRepository().addPoints(
          uid,
          user.brewPoints,
          cart.pointsEarned,
        );
      }

      ref.read(cartProvider.notifier).clearCart();
      ref.read(selectedOrderIdProvider.notifier).state = orderId;

      if (context.mounted) {
        context.go('/tracking');
      }
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Failed to place order: $e'),
            backgroundColor: Colors.redAccent,
          ),
        );
      }
    }
  }
}

// ─── Empty cart ──────────────────────────────────────────────────────────

class _EmptyCart extends StatefulWidget {
  @override
  State<_EmptyCart> createState() => _EmptyCartState();
}

class _EmptyCartState extends State<_EmptyCart>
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
                  Icons.local_cafe_outlined,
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
              'Your cart is empty',
              style: TextStyle(
                color: Colors.white,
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
              'Browse our menu and add your favorites',
              style: TextStyle(
                color: Colors.white.withValues(alpha: 0.35),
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
            child: GestureDetector(
              onTap: () => context.go('/menu'),
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 28,
                  vertical: 12,
                ),
                decoration: BoxDecoration(
                  color: _accent.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: _accent.withValues(alpha: 0.25)),
                ),
                child: const Text(
                  'Browse Menu',
                  style: TextStyle(
                    color: _accent,
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ─── Cart item card ──────────────────────────────────────────────────────

class _CartItemCard extends ConsumerWidget {
  final dynamic item;
  const _CartItemCard({required this.item});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final cartNotifier = ref.read(cartProvider.notifier);
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: item.flavorColors.accent.withValues(alpha: 0.05),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: item.flavorColors.accent.withValues(alpha: 0.1),
        ),
      ),
      child: Row(
        children: [
          // Cup gradient
          Container(
            width: 44,
            height: 56,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(10),
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  item.flavorColors.liquidTop,
                  item.flavorColors.liquidBot,
                ],
              ),
            ),
          ),
          const SizedBox(width: 14),
          // Info
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  item.name,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  '${item.size}  •  ₱${item.price.toStringAsFixed(0)}',
                  style: TextStyle(
                    color: Colors.white.withValues(alpha: 0.4),
                    fontSize: 12,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),
          // Quantity
          Row(
            children: [
              GestureDetector(
                onTap: () => cartNotifier.updateQuantity(
                  item.drinkId,
                  item.size,
                  item.quantity - 1,
                ),
                child: Container(
                  width: 32,
                  height: 32,
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.05),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: const Icon(
                    Icons.remove,
                    size: 16,
                    color: Colors.white70,
                  ),
                ),
              ),
              AnimatedSwitcher(
                duration: const Duration(milliseconds: 250),
                transitionBuilder: (child, anim) =>
                    ScaleTransition(scale: anim, child: child),
                child: SizedBox(
                  width: 36,
                  child: Text(
                    '${item.quantity}',
                    key: ValueKey(item.quantity),
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ),
              GestureDetector(
                onTap: () => cartNotifier.updateQuantity(
                  item.drinkId,
                  item.size,
                  item.quantity + 1,
                ),
                child: Container(
                  width: 32,
                  height: 32,
                  decoration: BoxDecoration(
                    color: item.flavorColors.accent.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Icon(
                    Icons.add,
                    size: 16,
                    color: item.flavorColors.accent,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

// ─── Premium toggle chip ─────────────────────────────────────────────────

class _PremiumToggleChip extends StatelessWidget {
  final String label;
  final IconData icon;
  final bool isSelected;
  final VoidCallback onTap;

  const _PremiumToggleChip({
    required this.label,
    required this.icon,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 250),
        curve: Curves.easeOutCubic,
        padding: const EdgeInsets.symmetric(vertical: 10),
        decoration: BoxDecoration(
          color: isSelected
              ? _accent.withValues(alpha: 0.12)
              : Colors.white.withValues(alpha: 0.03),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: isSelected
                ? _accent.withValues(alpha: 0.35)
                : Colors.white.withValues(alpha: 0.06),
            width: isSelected ? 1.2 : 0.8,
          ),
          boxShadow: isSelected
              ? [
                  BoxShadow(
                    color: _accent.withValues(alpha: 0.08),
                    blurRadius: 12,
                    offset: const Offset(0, 2),
                  ),
                ]
              : [],
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            AnimatedContainer(
              duration: const Duration(milliseconds: 250),
              child: Icon(
                icon,
                size: 16,
                color: isSelected
                    ? _accent
                    : Colors.white.withValues(alpha: 0.35),
              ),
            ),
            const SizedBox(width: 6),
            Text(
              label,
              style: TextStyle(
                color: isSelected
                    ? _accent
                    : Colors.white.withValues(alpha: 0.35),
                fontSize: 12,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
