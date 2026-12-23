import 'package:flutter/material.dart';
import '../core/theme/app_theme.dart';

enum AppButtonVariant { primary, secondary }

/// Editorial Sky action button, light mode.
///
/// Primary: navy ink pill, paper label, light round arrow chip on the right.
/// Secondary: white action link with a hairline border.
class AppButton extends StatefulWidget {
  final String label;
  final VoidCallback? onTap;
  final AppButtonVariant variant;
  final bool expand;

  const AppButton({
    super.key,
    required this.label,
    this.onTap,
    this.variant = AppButtonVariant.primary,
    this.expand = false,
  });

  @override
  State<AppButton> createState() => _AppButtonState();
}

class _AppButtonState extends State<AppButton> {
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    final enabled = widget.onTap != null;
    final isPrimary = widget.variant == AppButtonVariant.primary;

    final Color bg;
    final Color fg;
    if (isPrimary) {
      bg = enabled ? AppTheme.foreground : AppTheme.border;
      fg = enabled ? AppTheme.paper : AppTheme.mutedFg;
    } else {
      bg = enabled ? AppTheme.card : AppTheme.muted;
      fg = enabled ? AppTheme.foreground : AppTheme.mutedFg;
    }

    return Semantics(
      button: true,
      enabled: enabled,
      label: widget.label,
      excludeSemantics: true,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTapDown: enabled ? (_) => setState(() => _pressed = true) : null,
        onTapUp: enabled
            ? (_) {
                setState(() => _pressed = false);
                widget.onTap?.call();
              }
            : null,
        onTapCancel: enabled ? () => setState(() => _pressed = false) : null,
        child: AnimatedScale(
          scale: _pressed ? 0.97 : 1.0,
          duration: const Duration(milliseconds: 140),
          curve: AppCurve.easeOut,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            curve: AppCurve.easeOut,
            height: isPrimary ? 56 : 48,
            width: widget.expand ? double.infinity : null,
            padding: EdgeInsets.only(
              left: isPrimary ? 28 : 22,
              right: isPrimary ? 8 : 22,
            ),
            decoration: BoxDecoration(
              color: bg,
              borderRadius: BorderRadius.circular(isPrimary ? 999 : 12),
              border: isPrimary
                  ? null
                  : Border.all(color: enabled ? AppTheme.border : AppTheme.muted),
              boxShadow: isPrimary && enabled ? AppShadows.button(AppTheme.foreground) : null,
            ),
            child: Row(
              mainAxisSize: widget.expand
                  ? MainAxisSize.max
                  : MainAxisSize.min,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Flexible(
                  child: Text(
                    widget.label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppFonts.button(
                      fontSize: isPrimary ? 15 : 14,
                      color: fg,
                    ),
                  ),
                ),
                if (isPrimary) ...[
                  const SizedBox(width: 12),
                  Container(
                    width: 40,
                    height: 40,
                    decoration: BoxDecoration(
                      color: enabled ? AppTheme.paper : AppTheme.border,
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      Icons.arrow_forward_rounded,
                      color: enabled ? AppTheme.foreground : AppTheme.mutedFg,
                      size: 18,
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}
