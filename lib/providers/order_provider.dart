import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/order_model.dart';
import '../repositories/orders_repository.dart';
import 'auth_provider.dart';

final ordersRepositoryProvider = Provider<OrdersRepository>((ref) {
  return OrdersRepository();
});

final activeOrderProvider = StreamProvider<OrderModel?>((ref) {
  final auth = ref.watch(authStateProvider);
  final uid = auth.value?.id;
  if (uid == null) return Stream.value(null);
  return ref.watch(ordersRepositoryProvider).getActiveOrder(uid);
});

final orderHistoryProvider = StreamProvider<List<OrderModel>>((ref) {
  final auth = ref.watch(authStateProvider);
  final uid = auth.value?.id;
  if (uid == null) return Stream.value([]);
  return ref.watch(ordersRepositoryProvider).getOrderHistory(uid);
});

final selectedOrderIdProvider = StateProvider<String?>((ref) => null);

final selectedOrderProvider = StreamProvider<OrderModel?>((ref) {
  final orderId = ref.watch(selectedOrderIdProvider);
  if (orderId == null) return Stream.value(null);
  return ref
      .watch(ordersRepositoryProvider)
      .getActiveOrder(ref.watch(authStateProvider).value?.id ?? '');
});
