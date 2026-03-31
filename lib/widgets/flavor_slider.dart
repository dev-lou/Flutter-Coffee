import 'package:flutter/material.dart';
import '../core/theme/color_lerp.dart';

class FlavorSlider extends StatelessWidget {
  final int currentIndex;
  final int totalCount;
  final FlavorColor currentColor;
  final VoidCallback? onPrevious;
  final VoidCallback? onNext;

  const FlavorSlider({
    super.key,
    required this.currentIndex,
    required this.totalCount,
    required this.currentColor,
    this.onPrevious,
    this.onNext,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        _ArrowButton(
          icon: Icons.chevron_left,
          onTap: currentIndex > 0 ? onPrevious : null,
          color: currentColor.accent,
        ),
        const SizedBox(width: 20),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: List.generate(totalCount, (index) {
            final isActive = index == currentIndex;
            return AnimatedContainer(
              duration: const Duration(milliseconds: 300),
              curve: Curves.easeInOut,
              margin: const EdgeInsets.symmetric(horizontal: 4),
              width: isActive ? 32 : 10,
              height: 10,
              decoration: BoxDecoration(
                color: isActive
                    ? currentColor.accent
                    : currentColor.accent.withValues(alpha: 0.25),
                borderRadius: BorderRadius.circular(5),
              ),
            );
          }),
        ),
        const SizedBox(width: 20),
        _ArrowButton(
          icon: Icons.chevron_right,
          onTap: currentIndex < totalCount - 1 ? onNext : null,
          color: currentColor.accent,
        ),
      ],
    );
  }
}

class _ArrowButton extends StatelessWidget {
  final IconData icon;
  final VoidCallback? onTap;
  final Color color;

  const _ArrowButton({required this.icon, this.onTap, required this.color});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        width: 44,
        height: 44,
        decoration: BoxDecoration(
          color: onTap != null
              ? color.withValues(alpha: 0.15)
              : color.withValues(alpha: 0.05),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: onTap != null
                ? color.withValues(alpha: 0.3)
                : color.withValues(alpha: 0.1),
          ),
        ),
        child: Icon(
          icon,
          color: onTap != null ? color : color.withValues(alpha: 0.2),
          size: 24,
        ),
      ),
    );
  }
}
