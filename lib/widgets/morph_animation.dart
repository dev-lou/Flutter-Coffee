import 'package:flutter/material.dart';
import '../core/theme/color_lerp.dart';

class MorphAnimationController extends ChangeNotifier {
  late final AnimationController _controller;
  late final Animation<double> _curve;
  FlavorColor _fromColor;
  FlavorColor _toColor;
  FlavorColor _currentColor;
  double _slideOffset;
  double _squish;
  double _breathe;
  int _direction;

  MorphAnimationController({
    required TickerProvider vsync,
    required FlavorColor initialColor,
  }) : _fromColor = initialColor,
       _toColor = initialColor,
       _currentColor = initialColor,
       _slideOffset = 0.0,
       _squish = 1.0,
       _breathe = 0.0,
       _direction = 0 {
    _controller = AnimationController(
      duration: const Duration(milliseconds: 700),
      vsync: vsync,
      value: 1.0,
    );
    _curve = CurvedAnimation(parent: _controller, curve: Curves.easeInOutCubic);

    _controller.addListener(() {
      final t = _curve.value;
      _currentColor = FlavorColor.lerp(_fromColor, _toColor, t);
      _slideOffset = (1.0 - t) * 60 * _direction;
      _squish = 0.88 + 0.12 * t;
      notifyListeners();
    });

    _controller.addStatusListener((status) {
      if (status == AnimationStatus.completed) {
        _slideOffset = 0.0;
        _squish = 1.0;
        notifyListeners();
      }
    });

    notifyListeners();
  }

  FlavorColor get currentColor => _currentColor;
  double get slideOffset => _slideOffset;
  double get squish => _squish;
  double get breathe => _breathe;
  double get morphT => _curve.value;
  AnimationController get controller => _controller;

  void morphTo(FlavorColor newColor, int direction) {
    _fromColor = _currentColor;
    _toColor = newColor;
    _direction = direction;
    _controller.forward(from: 0.0);
  }

  void updateBreathe(double value) {
    _breathe = value;
    notifyListeners();
  }

  @override
  void dispose() {
    super.dispose();
    _controller.dispose();
  }
}
