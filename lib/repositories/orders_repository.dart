import 'dart:convert';

import '../data/app_database.dart';
import '../models/order_model.dart';

class OrdersRepository {
  final AppDatabase _db = AppDatabase.instance;

  static const _activeStatuses = [
    'pending',
    'confirmed',
    'brewing',
    'on_the_way',
  ];

  Future<String> createOrder(OrderModel order) async {
    final db = await _db.database;
    await db.insert('orders', {
      'orderId': order.orderId,
      'userId': order.userId,
      'items': jsonEncode(order.items.map((e) => e.toMap()).toList()),
      'totalAmount': order.totalAmount,
      'pointsEarned': order.pointsEarned,
      'status': order.status,
      'deliveryType': order.deliveryType,
      'paymentMethod': order.paymentMethod,
      'barista': order.barista,
      'estimatedMinutes': order.estimatedMinutes,
      'createdAt': order.createdAt.toIso8601String(),
      'updatedAt': order.updatedAt?.toIso8601String(),
    });
    _db.notify('orders');
    return order.orderId;
  }

  Stream<OrderModel?> getActiveOrder(String userId) {
    return _db.watch('orders', () async {
      final orders = await _ordersForUser(userId);
      for (final order in orders) {
        if (_activeStatuses.contains(order.status)) return order;
      }
      return null;
    });
  }

  Stream<List<OrderModel>> getOrderHistory(String userId) {
    return _db.watch('orders', () => _ordersForUser(userId));
  }

  Future<void> updateOrderStatus(String orderId, String status) async {
    final db = await _db.database;
    await db.update(
      'orders',
      {'status': status, 'updatedAt': DateTime.now().toIso8601String()},
      where: 'orderId = ?',
      whereArgs: [orderId],
    );
    _db.notify('orders');
  }

  Future<OrderModel?> getOrderById(String orderId) async {
    final db = await _db.database;
    final rows = await db.query(
      'orders',
      where: 'orderId = ?',
      whereArgs: [orderId],
      limit: 1,
    );
    if (rows.isEmpty) return null;
    return _orderFromRow(rows.first);
  }

  Future<List<OrderModel>> _ordersForUser(String userId) async {
    final db = await _db.database;
    final rows = await db.query(
      'orders',
      where: 'userId = ?',
      whereArgs: [userId],
      orderBy: 'createdAt DESC',
    );
    return rows.map(_orderFromRow).toList();
  }

  OrderModel _orderFromRow(Map<String, Object?> row) {
    final map = Map<String, dynamic>.from(row);
    map['items'] = jsonDecode(row['items'] as String? ?? '[]');
    return OrderModel.fromMap(map);
  }
}
