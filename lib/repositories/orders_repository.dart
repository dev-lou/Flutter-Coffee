import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/order_model.dart';

class OrdersRepository {
  final SupabaseClient _supabase = Supabase.instance.client;

  Future<String> createOrder(OrderModel order) async {
    await _supabase.from('orders').insert(order.toMap());
    return order.orderId;
  }

  Stream<OrderModel?> getActiveOrder(String userId) {
    return _supabase
        .from('orders')
        .stream(primaryKey: ['orderId'])
        .eq('userId', userId)
        .order('createdAt', ascending: false)
        .map((data) {
          if (data.isEmpty) return null;
          // Filter manually since .stream() has limited operators
          final activeOrders = data.where((item) {
            final status = item['status'] as String?;
            return ['pending', 'confirmed', 'brewing', 'on_the_way'].contains(status);
          }).toList();

          if (activeOrders.isEmpty) return null;
          return OrderModel.fromMap(activeOrders.first);
        });
  }

  Stream<List<OrderModel>> getOrderHistory(String userId) {
    return _supabase
        .from('orders')
        .stream(primaryKey: ['orderId'])
        .eq('userId', userId)
        .order('createdAt', ascending: false)
        .map((data) {
          return data.map((item) => OrderModel.fromMap(item)).toList();
        });
  }

  Future<void> updateOrderStatus(String orderId, String status) async {
    await _supabase.from('orders').update({
      'status': status,
      'updatedAt': DateTime.now().toIso8601String(),
    }).eq('orderId', orderId);
  }

  Future<OrderModel?> getOrderById(String orderId) async {
    final data = await _supabase
        .from('orders')
        .select()
        .eq('orderId', orderId)
        .maybeSingle();
    if (data == null) return null;
    return OrderModel.fromMap(data);
  }
}
