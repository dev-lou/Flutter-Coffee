import 'package:flutter/material.dart';

class FloatingArrows extends StatefulWidget {
  final VoidCallback? onLeftTap;
  final VoidCallback? onRightTap;
  final Color color;
  final bool showLeft;
  final bool showRight;
  final bool visible;

  const FloatingArrows({
    super.key,
    this.onLeftTap,
    this.onRightTap,
    this.color = const Color(0xFFC8860A),
    this.showLeft = true,
    this.showRight = true,
    this.visible = true,
  });

  @override
  State<FloatingArrows> createState() => _FloatingArrowsState();
}

class _FloatingArrowsState extends State<FloatingArrows>
    with TickerProviderStateMixin {
  late AnimationController _floatController;
  late Animation<double> _floatAnim;
  late AnimationController _fadeController;
  late Animation<double> _fadeAnim;

  @override
  void initState() {
    super.initState();

    _floatController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1800),
    )..repeat(reverse: true);

    _floatAnim = Tween<double>(begin: -4, end: 4).animate(
      CurvedAnimation(parent: _floatController, curve: Curves.easeInOut),
    );

    _fadeController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 400),
      value: 1.0,
    );

    _fadeAnim = CurvedAnimation(parent: _fadeController, curve: Curves.easeOut);
  }

  @override
  void didUpdateWidget(FloatingArrows oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.visible != oldWidget.visible) {
      if (widget.visible) {
        _fadeController.forward();
      } else {
        _fadeController.reverse();
      }
    }
  }

  @override
  void dispose() {
    _floatController.dispose();
    _fadeController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return FadeTransition(
      opacity: _fadeAnim,
      child: AnimatedBuilder(
        animation: _floatAnim,
        builder: (context, _) {
          return Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              if (widget.showLeft && widget.onLeftTap != null)
                _ArrowButton(
                  icon: Icons.keyboard_arrow_left_rounded,
                  onTap: widget.onLeftTap!,
                  color: widget.color,
                  offset: _floatAnim.value,
                )
              else
                const SizedBox(width: 48),
              if (widget.showRight && widget.onRightTap != null)
                _ArrowButton(
                  icon: Icons.keyboard_arrow_right_rounded,
                  onTap: widget.onRightTap!,
                  color: widget.color,
                  offset: -_floatAnim.value,
                )
              else
                const SizedBox(width: 48),
            ],
          );
        },
      ),
    );
  }
}

class _ArrowButton extends StatelessWidget {
  final IconData icon;
  final VoidCallback onTap;
  final Color color;
  final double offset;

  const _ArrowButton({
    required this.icon,
    required this.onTap,
    required this.color,
    required this.offset,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Transform.translate(
        offset: Offset(0, offset),
        child: Container(
          width: 44,
          height: 44,
          decoration: BoxDecoration(
            color: color.withValues(alpha: 0.1),
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: color.withValues(alpha: 0.2)),
          ),
          child: Icon(icon, color: color.withValues(alpha: 0.7), size: 24),
        ),
      ),
    );
  }
}
