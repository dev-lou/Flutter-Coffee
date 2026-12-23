import 'package:flutter/material.dart';
import '../core/theme/app_theme.dart';

class OrderStatusStep extends StatelessWidget {
  final String title;
  final String subtitle;
  final IconData icon;
  final bool isActive;
  final bool isCompleted;
  final Color accentColor;

  const OrderStatusStep({
    super.key,
    required this.title,
    required this.subtitle,
    required this.icon,
    this.isActive = false,
    this.isCompleted = false,
    this.accentColor = AppTheme.accentDefault,
  });

  @override
  Widget build(BuildContext context) {
    final highlighted = isCompleted || isActive;
    final color = highlighted ? accentColor : AppTheme.mutedFg;

    return AnimatedContainer(
      duration: const Duration(milliseconds: 400),
      curve: Curves.easeInOut,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: isActive ? AppTheme.cardHover : AppTheme.card,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: isActive ? accentColor.withValues(alpha: 0.45) : AppTheme.border,
        ),
      ),
      child: Row(
        children: [
          AnimatedContainer(
            duration: const Duration(milliseconds: 400),
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              color: highlighted ? accentColor.withValues(alpha: 0.10) : AppTheme.muted,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(
              icon,
              color: highlighted ? color : AppTheme.mutedFg,
              size: 22,
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: AppFonts.heading(
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                    color: highlighted ? AppTheme.foreground : AppTheme.mutedFg,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  subtitle,
                  style: AppFonts.body(
                    fontSize: 12,
                    color: AppTheme.mutedFg,
                  ),
                ),
              ],
            ),
          ),
          if (isCompleted)
            Icon(Icons.check_circle_rounded, color: accentColor, size: 22),
        ],
      ),
    );
  }
}
