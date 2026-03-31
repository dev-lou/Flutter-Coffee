import 'dart:ui' show Color;
import '../core/theme/color_lerp.dart';

enum VesselType { glass, mug, espresso, tumbler }

class DrinkModel {
  final String id;
  final String name;
  final String subTitle;
  final String description;
  final String category;
  final List<String> tags;
  final Map<String, double> price;
  final FlavorColor flavorColors;
  final String label;
  final bool isAvailable;
  final bool isFeatured;
  final double rating;
  final int totalOrders;
  final String imageUrl;
  final VesselType vesselType;

  DrinkModel({
    required this.id,
    required this.name,
    required this.subTitle,
    required this.description,
    required this.category,
    required this.tags,
    required this.price,
    required this.flavorColors,
    required this.label,
    this.isAvailable = true,
    this.isFeatured = false,
    this.rating = 0.0,
    this.totalOrders = 0,
    this.imageUrl = '',
    this.vesselType = VesselType.glass,
  });

  /// Maps drink id to its base asset slug
  String get _assetSlug {
    const map = {
      'golden-caramel-noir': 'golden_caramel',
      'jade-matcha-serenity': 'jade_matcha',
      'ruby-berry-luxe': 'ruby_berry',
      'obsidian-mocha-reserve': 'obsidian_mocha',
      'amethyst-cloud-dream': 'amethyst_cloud',
      'solar-mango-elixir': 'solar_mango',
    };
    return map[id] ?? id.replaceAll('-', '_');
  }

  /// Legacy full-image path (kept for fallback in Menu screen)
  String get imagePath => 'drinks/${_assetSlug}_cup.png';

  /// Isolated transparent cup PNG
  String get cupPath => 'drinks/${_assetSlug}_cup.png';

  /// Isolated transparent liquid splash PNG
  String get splashPath => 'drinks/${_assetSlug}_splash.png';

  /// Per-drink floating ingredient paths
  List<String> get ingredientPaths {
    const shared = {
      'golden-caramel-noir': ['drinks/caramel_cube.png', 'drinks/coffee_bean.png'],
      'jade-matcha-serenity': ['drinks/japanese_bambo.png', 'drinks/mint_leaf.png'],
      'ruby-berry-luxe': ['drinks/raspberry.png', 'drinks/strawberry.png'],
      'obsidian-mocha-reserve': ['drinks/dark_chocolate.png', 'drinks/coffee_bean.png'],
      'amethyst-cloud-dream': ['drinks/lavander_sprig.png', 'drinks/vanilla_flower.png'],
      'solar-mango-elixir': ['drinks/mango_slice.png', 'drinks/mint_leaf.png'],
    };
    return shared[id] ?? ['drinks/coffee_bean.png'];
  }

  factory DrinkModel.fromMap(Map<String, dynamic> map) {
    final priceMap = map['price'] as Map<String, dynamic>? ?? {};
    return DrinkModel(
      id: map['id'] ?? '',
      name: map['name'] ?? '',
      subTitle: map['subTitle'] ?? '',
      description: map['description'] ?? '',
      category: map['category'] ?? 'hot',
      tags: List<String>.from(map['tags'] ?? []),
      price: {
        'S': (priceMap['S'] ?? 0).toDouble(),
        'M': (priceMap['M'] ?? 0).toDouble(),
        'L': (priceMap['L'] ?? 0).toDouble(),
      },
      flavorColors: FlavorColor.fromMap(map['flavorColors'] ?? {}),
      label: map['label'] ?? '',
      isAvailable: map['isAvailable'] ?? true,
      isFeatured: map['isFeatured'] ?? false,
      rating: (map['rating'] ?? 0).toDouble(),
      totalOrders: map['totalOrders'] ?? 0,
      imageUrl: map['imageUrl'] ?? '',
      vesselType: VesselType.values.firstWhere(
        (v) => v.name == (map['vesselType'] ?? 'glass'),
        orElse: () => VesselType.glass,
      ),
    );
  }

  String _colorToHex(Color c) =>
      c.toARGB32().toRadixString(16).padLeft(8, '0').substring(2);

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'subTitle': subTitle,
      'description': description,
      'category': category,
      'tags': tags,
      'price': price,
      'flavorColors': {
        'liquidTop': '#${_colorToHex(flavorColors.liquidTop)}',
        'liquidMid': '#${_colorToHex(flavorColors.liquidMid)}',
        'liquidBot': '#${_colorToHex(flavorColors.liquidBot)}',
        'foam': '#${_colorToHex(flavorColors.foam)}',
        'bgFrom': '#${_colorToHex(flavorColors.bgFrom)}',
        'bgTo': '#${_colorToHex(flavorColors.bgTo)}',
        'accent': '#${_colorToHex(flavorColors.accent)}',
      },
      'label': label,
      'isAvailable': isAvailable,
      'isFeatured': isFeatured,
      'rating': rating,
      'totalOrders': totalOrders,
      'imageUrl': imageUrl,
      'vesselType': vesselType.name,
    };
  }
}
