import 'dart:ui';

class FlavorColor {
  final Color liquidTop;
  final Color liquidMid;
  final Color liquidBot;
  final Color foam;
  final Color bgFrom;
  final Color bgTo;
  final Color accent;

  const FlavorColor({
    required this.liquidTop,
    required this.liquidMid,
    required this.liquidBot,
    required this.foam,
    required this.bgFrom,
    required this.bgTo,
    required this.accent,
  });

  static const FlavorColor caramel = FlavorColor(
    liquidTop: Color(0xFFC8860A),
    liquidMid: Color(0xFF8B4513),
    liquidBot: Color(0xFF3D1800),
    foam: Color(0xFFF5DEB3),
    bgFrom: Color(0xFF1A0A00),
    bgTo: Color(0xFF3D1800),
    accent: Color(0xFFC8860A),
  );

  factory FlavorColor.fromMap(Map<String, dynamic> map) {
    return FlavorColor(
      liquidTop: _hex(map['liquidTop'] ?? '#C8860A'),
      liquidMid: _hex(map['liquidMid'] ?? '#8B4513'),
      liquidBot: _hex(map['liquidBot'] ?? '#3D1800'),
      foam: _hex(map['foam'] ?? '#F5DEB3'),
      bgFrom: _hex(map['bgFrom'] ?? '#1A0A00'),
      bgTo: _hex(map['bgTo'] ?? '#3D1800'),
      accent: _hex(map['accent'] ?? '#C8860A'),
    );
  }

  static Color _hex(String hex) {
    hex = hex.replaceFirst('#', '');
    if (hex.length == 6) hex = 'FF$hex';
    return Color(int.parse(hex, radix: 16));
  }

  static FlavorColor lerp(FlavorColor a, FlavorColor b, double t) {
    return FlavorColor(
      liquidTop: Color.lerp(a.liquidTop, b.liquidTop, t)!,
      liquidMid: Color.lerp(a.liquidMid, b.liquidMid, t)!,
      liquidBot: Color.lerp(a.liquidBot, b.liquidBot, t)!,
      foam: Color.lerp(a.foam, b.foam, t)!,
      bgFrom: Color.lerp(a.bgFrom, b.bgFrom, t)!,
      bgTo: Color.lerp(a.bgTo, b.bgTo, t)!,
      accent: Color.lerp(a.accent, b.accent, t)!,
    );
  }
}
