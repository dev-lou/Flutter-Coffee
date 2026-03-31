import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

const _accent = Color(0xFFC8860A);
const _bg = Color(0xFF13131A);

class BottomNav extends StatelessWidget {
  final int currentIndex;
  const BottomNav({super.key, required this.currentIndex});

  static const _items = [
    _NavItem(Icons.home_outlined, Icons.home_rounded, 'Home'),
    _NavItem(Icons.restaurant_menu_outlined, Icons.restaurant_menu_rounded, 'Menu'),
    _NavItem(Icons.shopping_bag_outlined, Icons.shopping_bag_rounded, 'Order'),
    _NavItem(Icons.track_changes_outlined, Icons.track_changes_rounded, 'Track'),
    _NavItem(Icons.card_giftcard_outlined, Icons.card_giftcard_rounded, 'Rewards'),
  ];

  static const _routes = ['/', '/menu', '/order', '/tracking', '/loyalty'];

  @override
  Widget build(BuildContext context) {
    // The margin ensures it floats and SafeArea handles iPhones
    return SafeArea(
      bottom: true,
      child: Padding(
        padding: const EdgeInsets.only(left: 16, right: 16, bottom: 20, top: 4),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(40), // Super curved pill
          child: BackdropFilter(
            filter: ImageFilter.blur(sigmaX: 16, sigmaY: 16),
            child: Container(
              height: 64, // Sufficient height for expanding pills
              decoration: BoxDecoration(
                color: _bg.withValues(alpha: 0.85),
                border: Border.all(
                  color: Colors.white.withValues(alpha: 0.08),
                  width: 1,
                ),
              ),
              padding: const EdgeInsets.symmetric(horizontal: 12),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: List.generate(_items.length, (i) {
                  return _NavButton(
                    item: _items[i],
                    route: _routes[i],
                    isActive: currentIndex == i,
                  );
                }),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _NavItem {
  final IconData icon;
  final IconData activeIcon;
  final String label;
  const _NavItem(this.icon, this.activeIcon, this.label);
}

class _NavButton extends StatelessWidget {
  final _NavItem item;
  final String route;
  final bool isActive;

  const _NavButton({
    required this.item,
    required this.route,
    required this.isActive,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => context.go(route),
      behavior: HitTestBehavior.opaque,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 350),
        curve: Curves.easeOutCubic,
        padding: EdgeInsets.symmetric(
          horizontal: isActive ? 16 : 10,
          vertical: 12,
        ),
        decoration: BoxDecoration(
          color: isActive ? _accent : Colors.transparent,
          borderRadius: BorderRadius.circular(40),
          boxShadow: isActive
              ? [
                  BoxShadow(
                    color: _accent.withValues(alpha: 0.35),
                    blurRadius: 12,
                    offset: const Offset(0, 4),
                  )
                ]
              : [],
        ),
        // Use Row wrapped in AnimatedSize or flexible configuration
        child: Row(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            AnimatedSwitcher(
              duration: const Duration(milliseconds: 200),
              transitionBuilder: (child, anim) => ScaleTransition(scale: anim, child: child),
              child: Icon(
                isActive ? item.activeIcon : item.icon,
                key: ValueKey(isActive),
                color: isActive ? const Color(0xFF13131A) : Colors.white.withValues(alpha: 0.35),
                size: 24,
              ),
            ),
            // The expanding inner label logic
            AnimatedSize(
              duration: const Duration(milliseconds: 350),
              curve: Curves.easeOutCubic,
              alignment: Alignment.centerLeft,
              child: SizedBox(
                // When inactive, width=0, when active, natural width
                width: isActive ? null : 0,
                child: Padding(
                  padding: EdgeInsets.only(left: isActive ? 6.0 : 0.0),
                  child: AnimatedOpacity(
                    duration: const Duration(milliseconds: 250),
                    opacity: isActive ? 1.0 : 0.0,
                    child: Text(
                      item.label,
                      style: const TextStyle(
                        color: Color(0xFF13131A),
                        fontWeight: FontWeight.bold,
                        fontSize: 13,
                        letterSpacing: -0.2,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.clip,
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
