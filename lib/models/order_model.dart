

class OrderItem {
  final String drinkId;
  final String name;
  final String size;
  final int quantity;
  final double price;

  OrderItem({
    required this.drinkId,
    required this.name,
    required this.size,
    required this.quantity,
    required this.price,
  });

  factory OrderItem.fromMap(Map<String, dynamic> map) {
    return OrderItem(
      drinkId: map['drinkId'] ?? '',
      name: map['name'] ?? '',
      size: map['size'] ?? 'M',
      quantity: map['quantity'] ?? 1,
      price: (map['price'] ?? 0).toDouble(),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'drinkId': drinkId,
      'name': name,
      'size': size,
      'quantity': quantity,
      'price': price,
    };
  }
}

class OrderModel {
  final String orderId;
  final String userId;
  final List<OrderItem> items;
  final double totalAmount;
  final int pointsEarned;
  final String status;
  final String deliveryType;
  final String paymentMethod;
  final String barista;
  final int estimatedMinutes;
  final DateTime createdAt;
  final DateTime? updatedAt;

  OrderModel({
    required this.orderId,
    required this.userId,
    required this.items,
    required this.totalAmount,
    required this.pointsEarned,
    this.status = 'pending',
    this.deliveryType = 'pickup',
    this.paymentMethod = 'cash',
    this.barista = 'Alex',
    this.estimatedMinutes = 10,
    DateTime? createdAt,
    this.updatedAt,
  }) : createdAt = createdAt ?? DateTime.now();

  factory OrderModel.fromMap(Map<String, dynamic> map) {
    return OrderModel(
      orderId: map['orderId'] ?? '',
      userId: map['userId'] ?? '',
      items:
          (map['items'] as List<dynamic>?)
              ?.map((e) => OrderItem.fromMap(e as Map<String, dynamic>))
              .toList() ??
          [],
      totalAmount: (map['totalAmount'] ?? 0).toDouble(),
      pointsEarned: map['pointsEarned'] ?? 0,
      status: map['status'] ?? 'pending',
      deliveryType: map['deliveryType'] ?? 'pickup',
      paymentMethod: map['paymentMethod'] ?? 'cash',
      barista: map['barista'] ?? 'Alex',
      estimatedMinutes: map['estimatedMinutes'] ?? 10,
      createdAt: map['createdAt'] != null
          ? DateTime.parse(map['createdAt'] as String)
          : DateTime.now(),
      updatedAt:
          map['updatedAt'] != null ? DateTime.parse(map['updatedAt'] as String) : null,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'orderId': orderId,
      'userId': userId,
      'items': items.map((e) => e.toMap()).toList(),
      'totalAmount': totalAmount,
      'pointsEarned': pointsEarned,
      'status': status,
      'deliveryType': deliveryType,
      'paymentMethod': paymentMethod,
      'barista': barista,
      'estimatedMinutes': estimatedMinutes,
      'createdAt': createdAt.toIso8601String(),
      'updatedAt': updatedAt?.toIso8601String() ?? DateTime.now().toIso8601String(),
    };
  }

  OrderModel copyWith({
    String? orderId,
    String? userId,
    List<OrderItem>? items,
    double? totalAmount,
    int? pointsEarned,
    String? status,
    String? deliveryType,
    String? paymentMethod,
    String? barista,
    int? estimatedMinutes,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return OrderModel(
      orderId: orderId ?? this.orderId,
      userId: userId ?? this.userId,
      items: items ?? this.items,
      totalAmount: totalAmount ?? this.totalAmount,
      pointsEarned: pointsEarned ?? this.pointsEarned,
      status: status ?? this.status,
      deliveryType: deliveryType ?? this.deliveryType,
      paymentMethod: paymentMethod ?? this.paymentMethod,
      barista: barista ?? this.barista,
      estimatedMinutes: estimatedMinutes ?? this.estimatedMinutes,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}
