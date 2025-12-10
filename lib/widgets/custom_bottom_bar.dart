import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

/// Navigation item configuration for bottom bar
class CustomBottomBarItem {
  final String route;
  final IconData icon;
  final IconData activeIcon;
  final String label;
  final int? badgeCount;

  const CustomBottomBarItem({
    required this.route,
    required this.icon,
    required this.activeIcon,
    required this.label,
    this.badgeCount,
  });
}

/// Custom bottom navigation bar widget for financial group management app
/// Implements thumb-optimized positioning with badge support and haptic feedback
/// Follows Material 3 design with platform-adaptive styling
class CustomBottomBar extends StatelessWidget {
  /// Current active route
  final String currentRoute;

  /// Callback when navigation item is tapped
  final Function(String route)? onTap;

  /// Whether to show elevation shadow
  final bool showElevation;

  /// Custom background color (overrides theme)
  final Color? backgroundColor;

  /// Custom selected item color (overrides theme)
  final Color? selectedItemColor;

  /// Custom unselected item color (overrides theme)
  final Color? unselectedItemColor;

  const CustomBottomBar({
    super.key,
    required this.currentRoute,
    this.onTap,
    this.showElevation = true,
    this.backgroundColor,
    this.selectedItemColor,
    this.unselectedItemColor,
  });

  /// Navigation items hardcoded based on Mobile Navigation Hierarchy
  static final List<CustomBottomBarItem> _navigationItems = [
    CustomBottomBarItem(
      route: '/dashboard-home',
      icon: Icons.dashboard_outlined,
      activeIcon: Icons.dashboard,
      label: 'Dashboard',
    ),
    CustomBottomBarItem(
      route: '/groups',
      icon: Icons.groups_outlined,
      activeIcon: Icons.groups,
      label: 'Groups',
    ),
    CustomBottomBarItem(
      route: '/make-payment',
      icon: Icons.payment_outlined,
      activeIcon: Icons.payment,
      label: 'Payments',
    ),
    CustomBottomBarItem(
      route: '/user-profile',
      icon: Icons.person_outline,
      activeIcon: Icons.person,
      label: 'Profile',
    ),
  ];

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final bottomNavTheme = theme.bottomNavigationBarTheme;

    // Determine current index based on route
    final currentIndex = _navigationItems.indexWhere(
      (item) => item.route == currentRoute,
    );

    return Container(
      decoration: showElevation
          ? BoxDecoration(
              color: backgroundColor ?? bottomNavTheme.backgroundColor,
              boxShadow: [
                BoxShadow(
                  color: theme.shadowColor.withValues(alpha: 0.12),
                  offset: const Offset(0, -2),
                  blurRadius: 8,
                  spreadRadius: 0,
                ),
              ],
            )
          : BoxDecoration(
              color: backgroundColor ?? bottomNavTheme.backgroundColor,
            ),
      child: SafeArea(
        child: SizedBox(
          height: 64,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: List.generate(
              _navigationItems.length,
              (index) => _buildNavigationItem(
                context,
                _navigationItems[index],
                isSelected: index == currentIndex,
              ),
            ),
          ),
        ),
      ),
    );
  }

  /// Builds individual navigation item with badge support
  Widget _buildNavigationItem(
    BuildContext context,
    CustomBottomBarItem item, {
    required bool isSelected,
  }) {
    final theme = Theme.of(context);
    final bottomNavTheme = theme.bottomNavigationBarTheme;

    final itemColor = isSelected
        ? (selectedItemColor ?? bottomNavTheme.selectedItemColor)
        : (unselectedItemColor ?? bottomNavTheme.unselectedItemColor);

    return Expanded(
      child: InkWell(
        onTap: () => _handleTap(context, item.route),
        borderRadius: BorderRadius.circular(12),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 8),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              // Icon with badge
              Stack(
                clipBehavior: Clip.none,
                children: [
                  Icon(
                    isSelected ? item.activeIcon : item.icon,
                    color: itemColor,
                    size: 24,
                  ),
                  if (item.badgeCount != null && item.badgeCount! > 0)
                    Positioned(
                      right: -8,
                      top: -4,
                      child: _buildBadge(context, item.badgeCount!),
                    ),
                ],
              ),
              const SizedBox(height: 4),
              // Label
              Text(
                item.label,
                style: (isSelected
                        ? bottomNavTheme.selectedLabelStyle
                        : bottomNavTheme.unselectedLabelStyle)
                    ?.copyWith(color: itemColor),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ],
          ),
        ),
      ),
    );
  }

  /// Builds notification badge
  Widget _buildBadge(BuildContext context, int count) {
    final theme = Theme.of(context);
    final displayCount = count > 99 ? '99+' : count.toString();

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
      decoration: BoxDecoration(
        color: theme.colorScheme.error,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(
          color: theme.scaffoldBackgroundColor,
          width: 1.5,
        ),
      ),
      constraints: const BoxConstraints(
        minWidth: 18,
        minHeight: 18,
      ),
      child: Text(
        displayCount,
        style: TextStyle(
          color: theme.colorScheme.onError,
          fontSize: 10,
          fontWeight: FontWeight.w600,
        ),
        textAlign: TextAlign.center,
      ),
    );
  }

  /// Handles navigation tap with haptic feedback
  void _handleTap(BuildContext context, String route) {
    // Provide haptic feedback for better UX
    HapticFeedback.lightImpact();

    print('🔵 [CustomBottomBar] Button tapped - route: $route');
    print('📍 [CustomBottomBar] Current route: $currentRoute');
    print('❓ [CustomBottomBar] Routes equal? ${route == currentRoute}');

    // Call custom callback if provided
    if (onTap != null) {
      print('✅ [CustomBottomBar] Using custom onTap callback');
      onTap!(route);
    } else {
      // Default navigation behavior
      if (route != currentRoute) {
        print('🚀 [CustomBottomBar] Navigating to: $route');
        Navigator.pushReplacementNamed(context, route);
      } else {
        print(
            '⏸️ [CustomBottomBar] Already on this route, skipping navigation');
      }
    }
  }
}

/// Extension to add badge count to navigation items dynamically
extension CustomBottomBarItemExtension on CustomBottomBarItem {
  CustomBottomBarItem copyWithBadge(int? badgeCount) {
    return CustomBottomBarItem(
      route: route,
      icon: icon,
      activeIcon: activeIcon,
      label: label,
      badgeCount: badgeCount,
    );
  }
}
