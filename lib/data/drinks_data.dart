import 'dart:ui' show Color;
import '../core/theme/color_lerp.dart';
import '../models/drink_model.dart';

enum FlavorDecorationType {
  bean,
  leaf,
  strawberry,
  cocoa,
  lavenderBud,
  mango,
  caramelDrip,
  sugarCrystal,
}

class FlavorDecoration {
  final FlavorDecorationType type;
  final Color color;
  final double size;
  final double speed;
  final double xOffset;
  final double yStart;

  const FlavorDecoration({
    required this.type,
    required this.color,
    this.size = 8.0,
    this.speed = 1.0,
    this.xOffset = 0.0,
    this.yStart = 0.0,
  });
}

class DrinkData {
  static final List<DrinkModel> drinks = [
    _goldenCaramelNoir,
    _jadeMatchaSerenity,
    _rubyBerryLuxe,
    _obsidianMochaReserve,
    _amethystCloudDream,
    _solarMangoElixir,
  ];

  static List<DrinkModel> get featured =>
      drinks.where((d) => d.isFeatured && d.isAvailable).toList();

  static List<DrinkModel> byCategory(String category) {
    if (category == 'all') return drinks;
    return drinks.where((d) => d.category == category).toList();
  }

  static DrinkModel? byId(String id) {
    try {
      return drinks.firstWhere((d) => d.id == id);
    } catch (_) {
      return null;
    }
  }

  static List<FlavorDecoration> getDecorations(String drinkId) {
    return _decorationMap[drinkId] ?? _defaultDecorations;
  }

  static const List<FlavorDecoration> _defaultDecorations = [
    FlavorDecoration(
      type: FlavorDecorationType.bean,
      color: Color(0xFF8B4513),
      size: 25,
      speed: 0.4,
    ),
  ];

  static final Map<String, List<FlavorDecoration>> _decorationMap = {
    // Golden Caramel Noir — Coffee beans + caramel drips (LUXURY SIZES)
    'golden-caramel-noir': [
      const FlavorDecoration(
        type: FlavorDecorationType.bean,
        color: Color(0xFF6B3410),
        size: 42,
        speed: 0.25,
        xOffset: -0.30,
        yStart: 0.10,
      ),
      const FlavorDecoration(
        type: FlavorDecorationType.bean,
        color: Color(0xFF8B5A2B),
        size: 38,
        speed: 0.35,
        xOffset: 0.28,
        yStart: 0.35,
      ),
      const FlavorDecoration(
        type: FlavorDecorationType.caramelDrip,
        color: Color(0xFFD4941A),
        size: 35,
        speed: 0.20,
        xOffset: -0.15,
        yStart: 0.55,
      ),
      const FlavorDecoration(
        type: FlavorDecorationType.bean,
        color: Color(0xFF5C2E0A),
        size: 32,
        speed: 0.40,
        xOffset: 0.35,
        yStart: 0.70,
      ),
      const FlavorDecoration(
        type: FlavorDecorationType.caramelDrip,
        color: Color(0xFFB8860B),
        size: 36,
        speed: 0.18,
        xOffset: 0.10,
        yStart: 0.20,
      ),
      const FlavorDecoration(
        type: FlavorDecorationType.bean,
        color: Color(0xFF4A2008),
        size: 28,
        speed: 0.30,
        xOffset: -0.35,
        yStart: 0.65,
      ),
    ],

    // Jade Matcha Serenity — Green tea leaves (LUXURY SIZES)
    'jade-matcha-serenity': [
      const FlavorDecoration(
        type: FlavorDecorationType.leaf,
        color: Color(0xFF4A8C2A),
        size: 40,
        speed: 0.20,
        xOffset: -0.28,
        yStart: 0.08,
      ),
      const FlavorDecoration(
        type: FlavorDecorationType.leaf,
        color: Color(0xFF5DA03A),
        size: 36,
        speed: 0.30,
        xOffset: 0.30,
        yStart: 0.30,
      ),
      const FlavorDecoration(
        type: FlavorDecorationType.leaf,
        color: Color(0xFF3D7520),
        size: 32,
        speed: 0.35,
        xOffset: -0.12,
        yStart: 0.60,
      ),
      const FlavorDecoration(
        type: FlavorDecorationType.sugarCrystal,
        color: Color(0xFFC8E6C0),
        size: 28,
        speed: 0.45,
        xOffset: 0.20,
        yStart: 0.50,
      ),
      const FlavorDecoration(
        type: FlavorDecorationType.sugarCrystal,
        color: Color(0xFFA5D6A7),
        size: 24,
        speed: 0.50,
        xOffset: -0.32,
        yStart: 0.40,
      ),
      const FlavorDecoration(
        type: FlavorDecorationType.leaf,
        color: Color(0xFF2E6B15),
        size: 26,
        speed: 0.40,
        xOffset: 0.38,
        yStart: 0.75,
      ),
    ],

    // Ruby Berry Luxe — Strawberries (LUXURY SIZES)
    'ruby-berry-luxe': [
      const FlavorDecoration(
        type: FlavorDecorationType.strawberry,
        color: Color(0xFFE91E63),
        size: 45,
        speed: 0.20,
        xOffset: -0.25,
        yStart: 0.05,
      ),
      const FlavorDecoration(
        type: FlavorDecorationType.strawberry,
        color: Color(0xFFFF6B9D),
        size: 38,
        speed: 0.28,
        xOffset: 0.28,
        yStart: 0.30,
      ),
      const FlavorDecoration(
        type: FlavorDecorationType.sugarCrystal,
        color: Color(0xFFFFB3D1),
        size: 30,
        speed: 0.40,
        xOffset: 0.0,
        yStart: 0.50,
      ),
      const FlavorDecoration(
        type: FlavorDecorationType.sugarCrystal,
        color: Color(0xFFFF80AB),
        size: 26,
        speed: 0.45,
        xOffset: -0.32,
        yStart: 0.65,
      ),
      const FlavorDecoration(
        type: FlavorDecorationType.strawberry,
        color: Color(0xFFC2185B),
        size: 35,
        speed: 0.32,
        xOffset: 0.35,
        yStart: 0.80,
      ),
      const FlavorDecoration(
        type: FlavorDecorationType.strawberry,
        color: Color(0xFFAD1457),
        size: 28,
        speed: 0.38,
        xOffset: -0.38,
        yStart: 0.45,
      ),
    ],

    // Obsidian Mocha Reserve — Cocoa + beans (LUXURY SIZES)
    'obsidian-mocha-reserve': [
      const FlavorDecoration(
        type: FlavorDecorationType.cocoa,
        color: Color(0xFF3E2010),
        size: 38,
        speed: 0.22,
        xOffset: -0.28,
        yStart: 0.10,
      ),
      const FlavorDecoration(
        type: FlavorDecorationType.cocoa,
        color: Color(0xFF5C3518),
        size: 34,
        speed: 0.30,
        xOffset: 0.25,
        yStart: 0.40,
      ),
      const FlavorDecoration(
        type: FlavorDecorationType.bean,
        color: Color(0xFF2D1800),
        size: 40,
        speed: 0.18,
        xOffset: 0.0,
        yStart: 0.60,
      ),
      const FlavorDecoration(
        type: FlavorDecorationType.cocoa,
        color: Color(0xFF4A2800),
        size: 30,
        speed: 0.35,
        xOffset: 0.32,
        yStart: 0.75,
      ),
      const FlavorDecoration(
        type: FlavorDecorationType.sugarCrystal,
        color: Color(0xFFD4A574),
        size: 26,
        speed: 0.42,
        xOffset: -0.35,
        yStart: 0.55,
      ),
      const FlavorDecoration(
        type: FlavorDecorationType.bean,
        color: Color(0xFF6B3E20),
        size: 28,
        speed: 0.38,
        xOffset: -0.20,
        yStart: 0.80,
      ),
    ],

    // Amethyst Cloud Dream — Lavender (LUXURY SIZES)
    'amethyst-cloud-dream': [
      const FlavorDecoration(
        type: FlavorDecorationType.lavenderBud,
        color: Color(0xFF9B59B6),
        size: 38,
        speed: 0.22,
        xOffset: -0.25,
        yStart: 0.08,
      ),
      const FlavorDecoration(
        type: FlavorDecorationType.lavenderBud,
        color: Color(0xFFBB8FCE),
        size: 32,
        speed: 0.30,
        xOffset: 0.28,
        yStart: 0.35,
      ),
      const FlavorDecoration(
        type: FlavorDecorationType.lavenderBud,
        color: Color(0xFF8E44AD),
        size: 34,
        speed: 0.25,
        xOffset: -0.32,
        yStart: 0.60,
      ),
      const FlavorDecoration(
        type: FlavorDecorationType.sugarCrystal,
        color: Color(0xFFE8D5F5),
        size: 28,
        speed: 0.40,
        xOffset: 0.15,
        yStart: 0.50,
      ),
      const FlavorDecoration(
        type: FlavorDecorationType.sugarCrystal,
        color: Color(0xFFD4B8E8),
        size: 24,
        speed: 0.45,
        xOffset: 0.35,
        yStart: 0.78,
      ),
      const FlavorDecoration(
        type: FlavorDecorationType.lavenderBud,
        color: Color(0xFF7D3C98),
        size: 30,
        speed: 0.28,
        xOffset: -0.38,
        yStart: 0.40,
      ),
    ],

    // Solar Mango Elixir — Mango (LUXURY SIZES)
    'solar-mango-elixir': [
      const FlavorDecoration(
        type: FlavorDecorationType.mango,
        color: Color(0xFFFF9500),
        size: 48,
        speed: 0.20,
        xOffset: -0.28,
        yStart: 0.10,
      ),
      const FlavorDecoration(
        type: FlavorDecorationType.mango,
        color: Color(0xFFFFAB00),
        size: 40,
        speed: 0.28,
        xOffset: 0.25,
        yStart: 0.35,
      ),
      const FlavorDecoration(
        type: FlavorDecorationType.mango,
        color: Color(0xFFE67E00),
        size: 34,
        speed: 0.32,
        xOffset: -0.12,
        yStart: 0.60,
      ),
      const FlavorDecoration(
        type: FlavorDecorationType.sugarCrystal,
        color: Color(0xFFFFE0B2),
        size: 28,
        speed: 0.40,
        xOffset: 0.32,
        yStart: 0.55,
      ),
      const FlavorDecoration(
        type: FlavorDecorationType.sugarCrystal,
        color: Color(0xFFFFCC80),
        size: 24,
        speed: 0.45,
        xOffset: -0.35,
        yStart: 0.45,
      ),
      const FlavorDecoration(
        type: FlavorDecorationType.mango,
        color: Color(0xFFFFB74D),
        size: 36,
        speed: 0.25,
        xOffset: 0.38,
        yStart: 0.78,
      ),
    ],
  };

  // ===== LUXURY DRINK DEFINITIONS =====

  static final DrinkModel _goldenCaramelNoir = DrinkModel(
    id: 'golden-caramel-noir',
    name: 'Golden Caramel Noir',
    subTitle: 'Rich & Buttery',
    description:
        'A masterful blend of aged espresso, handcrafted caramel, and velvety steamed milk. Golden drizzle cascades through every layer. Timeless indulgence.',
    category: 'hot',
    tags: ['Espresso', 'Caramel', 'Gold'],
    price: {'S': 180, 'M': 200, 'L': 220},
    flavorColors: const FlavorColor(
      liquidTop: Color(0xFFC8860A),
      liquidMid: Color(0xFF8B4513),
      liquidBot: Color(0xFF3D1800),
      foam: Color(0xFFF5DEB3),
      bgFrom: Color(0xFF1A0A00),
      bgTo: Color(0xFF3D1800),
      accent: Color(0xFFC8860A),
    ),
    label: 'GOLDEN CARAMEL',
    isAvailable: true,
    isFeatured: true,
    rating: 4.8,
    totalOrders: 1240,
    vesselType: VesselType.mug,
  );

  static final DrinkModel _jadeMatchaSerenity = DrinkModel(
    id: 'jade-matcha-serenity',
    name: 'Jade Matcha Serenity',
    subTitle: 'Earthy & Smooth',
    description:
        'Ceremonial grade Japanese matcha, stone-ground to perfection. Blended with oat milk for a silky, earthy elixir. Pure zen in every sip.',
    category: 'hot',
    tags: ['Matcha', 'Oat Milk', 'Zen'],
    price: {'S': 170, 'M': 190, 'L': 210},
    flavorColors: const FlavorColor(
      liquidTop: Color(0xFF5A9E3A),
      liquidMid: Color(0xFF2D6E1A),
      liquidBot: Color(0xFF0F3D08),
      foam: Color(0xFFC8E6C0),
      bgFrom: Color(0xFF021A08),
      bgTo: Color(0xFF063D15),
      accent: Color(0xFF2D7A3A),
    ),
    label: 'JADE MATCHA',
    isAvailable: true,
    isFeatured: true,
    rating: 4.7,
    totalOrders: 980,
    vesselType: VesselType.glass,
  );

  static final DrinkModel _rubyBerryLuxe = DrinkModel(
    id: 'ruby-berry-luxe',
    name: 'Ruby Berry Luxe',
    subTitle: 'Sweet & Fruity',
    description:
        'Hand-picked wild strawberries frozen at peak ripeness, blended with Madagascar vanilla cream. Crowned with berry reduction. A jewel of summer.',
    category: 'frappuccino',
    tags: ['Strawberry', 'Vanilla', 'Berry'],
    price: {'S': 190, 'M': 210, 'L': 235},
    flavorColors: const FlavorColor(
      liquidTop: Color(0xFFFF6B9D),
      liquidMid: Color(0xFFE91E8C),
      liquidBot: Color(0xFF8B0050),
      foam: Color(0xFFFFB3D1),
      bgFrom: Color(0xFF1A0010),
      bgTo: Color(0xFF3D0025),
      accent: Color(0xFFC2185B),
    ),
    label: 'RUBY BERRY',
    isAvailable: true,
    isFeatured: true,
    rating: 4.9,
    totalOrders: 1560,
    vesselType: VesselType.tumbler,
  );

  static final DrinkModel _obsidianMochaReserve = DrinkModel(
    id: 'obsidian-mocha-reserve',
    name: 'Obsidian Mocha Reserve',
    subTitle: 'Intense & Bold',
    description:
        'Rare single-origin dark chocolate melted into double espresso. Finished with cocoa dust and a whisper of smoked sea salt. For the connoisseur.',
    category: 'hot',
    tags: ['Chocolate', 'Espresso', 'Dark'],
    price: {'S': 185, 'M': 205, 'L': 225},
    flavorColors: const FlavorColor(
      liquidTop: Color(0xFF4A2800),
      liquidMid: Color(0xFF2D1800),
      liquidBot: Color(0xFF0F0800),
      foam: Color(0xFFD4A574),
      bgFrom: Color(0xFF080808),
      bgTo: Color(0xFF1A0F00),
      accent: Color(0xFF6B3E20),
    ),
    label: 'OBSIDIAN MOCHA',
    isAvailable: true,
    isFeatured: true,
    rating: 4.6,
    totalOrders: 870,
    vesselType: VesselType.espresso,
  );

  static final DrinkModel _amethystCloudDream = DrinkModel(
    id: 'amethyst-cloud-dream',
    name: 'Amethyst Cloud Dream',
    subTitle: 'Floral & Dreamy',
    description:
        'French lavender infused in warm oat milk, sweetened with wild honeycomb. Topped with cloud foam. A serene escape in every breath.',
    category: 'iced',
    tags: ['Lavender', 'Honey', 'Floral'],
    price: {'S': 195, 'M': 215, 'L': 240},
    flavorColors: const FlavorColor(
      liquidTop: Color(0xFF9B59B6),
      liquidMid: Color(0xFF6C3483),
      liquidBot: Color(0xFF2C1654),
      foam: Color(0xFFE8D5F5),
      bgFrom: Color(0xFF0D0019),
      bgTo: Color(0xFF2A0050),
      accent: Color(0xFF8E44AD),
    ),
    label: 'AMETHYST CLOUD',
    isAvailable: true,
    isFeatured: true,
    rating: 4.5,
    totalOrders: 650,
    vesselType: VesselType.mug,
  );

  static final DrinkModel _solarMangoElixir = DrinkModel(
    id: 'solar-mango-elixir',
    name: 'Solar Mango Elixir',
    subTitle: 'Tropical & Vibrant',
    description:
        'Alphonso mango puree meets passion fruit essence in a vibrant cold brew. Chilled with hand-cut ice. Pure bottled sunshine.',
    category: 'iced',
    tags: ['Mango', 'Passion Fruit', 'Tropical'],
    price: {'S': 175, 'M': 195, 'L': 215},
    flavorColors: const FlavorColor(
      liquidTop: Color(0xFFFF9500),
      liquidMid: Color(0xFFE67E00),
      liquidBot: Color(0xFF8B4500),
      foam: Color(0xFFFFE0B2),
      bgFrom: Color(0xFF1A0F00),
      bgTo: Color(0xFF3D2200),
      accent: Color(0xFFE65100),
    ),
    label: 'SOLAR MANGO',
    isAvailable: true,
    isFeatured: true,
    rating: 4.7,
    totalOrders: 780,
    vesselType: VesselType.tumbler,
  );
}
