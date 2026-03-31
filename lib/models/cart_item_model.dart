import '../core/theme/color_lerp.dart';

class CartItemModel {
  final String drinkId;
  final String name;
  final String size;
  int quantity;
  final double price;
  final FlavorColor flavorColors;

  CartItemModel({
    required this.drinkId,
    required this.name,
    required this.size,
    this.quantity = 1,
    required this.price,
    required this.flavorColors,
  });

  double get totalPrice => price * quantity;

  CartItemModel copyWith({
    String? drinkId,
    String? name,
    String? size,
    int? quantity,
    double? price,
    FlavorColor? flavorColors,
  }) {
    return CartItemModel(
      drinkId: drinkId ?? this.drinkId,
      name: name ?? this.name,
      size: size ?? this.size,
      quantity: quantity ?? this.quantity,
      price: price ?? this.price,
      flavorColors: flavorColors ?? this.flavorColors,
    );
  }
}
