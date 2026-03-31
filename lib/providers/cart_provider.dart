import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/cart_item_model.dart';
import '../core/utils/points_calculator.dart';

class CartState {
  final List<CartItemModel> items;
  final String deliveryType;
  final String paymentMethod;

  const CartState({
    this.items = const [],
    this.deliveryType = 'pickup',
    this.paymentMethod = 'cash',
  });

  double get total => items.fold(0, (sum, item) => sum + item.totalPrice);
  int get itemCount => items.fold(0, (sum, item) => sum + item.quantity);
  int get pointsEarned => PointsCalculator.calculate(total);

  CartState copyWith({
    List<CartItemModel>? items,
    String? deliveryType,
    String? paymentMethod,
  }) {
    return CartState(
      items: items ?? this.items,
      deliveryType: deliveryType ?? this.deliveryType,
      paymentMethod: paymentMethod ?? this.paymentMethod,
    );
  }
}

class CartNotifier extends StateNotifier<CartState> {
  CartNotifier() : super(const CartState());

  void addItem(CartItemModel item) {
    final items = List<CartItemModel>.from(state.items);
    final existingIndex = items.indexWhere(
      (i) => i.drinkId == item.drinkId && i.size == item.size,
    );

    if (existingIndex >= 0) {
      items[existingIndex] = items[existingIndex].copyWith(
        quantity: items[existingIndex].quantity + item.quantity,
      );
    } else {
      items.add(item);
    }

    state = state.copyWith(items: items);
  }

  void removeItem(String drinkId, String size) {
    final items = state.items
        .where((i) => !(i.drinkId == drinkId && i.size == size))
        .toList();
    state = state.copyWith(items: items);
  }

  void updateQuantity(String drinkId, String size, int quantity) {
    if (quantity <= 0) {
      removeItem(drinkId, size);
      return;
    }

    final items = state.items.map((i) {
      if (i.drinkId == drinkId && i.size == size) {
        return i.copyWith(quantity: quantity);
      }
      return i;
    }).toList();

    state = state.copyWith(items: items);
  }

  void setDeliveryType(String type) {
    state = state.copyWith(deliveryType: type);
  }

  void setPaymentMethod(String method) {
    state = state.copyWith(paymentMethod: method);
  }

  void clearCart() {
    state = const CartState();
  }
}

final cartProvider = StateNotifierProvider<CartNotifier, CartState>((ref) {
  return CartNotifier();
});

final cartTotalProvider = Provider<double>((ref) {
  return ref.watch(cartProvider).total;
});

final cartCountProvider = Provider<int>((ref) {
  return ref.watch(cartProvider).itemCount;
});

final cartPointsProvider = Provider<int>((ref) {
  return ref.watch(cartProvider).pointsEarned;
});
