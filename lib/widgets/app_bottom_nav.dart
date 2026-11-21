import 'package:flutter/material.dart';
import '../screens/home_screen.dart';
import '../screens/profile_screen.dart';
import '../screens/search_screen.dart';
import '../screens/trails_screen.dart';
import '../styles.dart';
import 'asset_icon.dart';

void navigateToTab(BuildContext context, int index) {
  final Widget? destination = switch (index) {
    0 => const HomeScreen(),
    1 => const SearchScreen(),
    2 => const TrailsScreen(),
    3 => const ProfileScreen(),
    _ => null,
  };

  if (destination == null) return;

  Navigator.pushAndRemoveUntil(
    context,
    PageRouteBuilder(
      pageBuilder: (context, animation, secondaryAnimation) => destination,
      transitionDuration: Duration.zero,
      reverseTransitionDuration: Duration.zero,
    ),
    (route) => false,
  );
}

class _NavItem {
  final IconData active;
  final IconData inactive;
  final String? asset;

  const _NavItem({required this.active, required this.inactive, this.asset});
}

class AppBottomNav extends StatelessWidget {
  final int currentIndex;

  const AppBottomNav({super.key, required this.currentIndex});

  static const List<_NavItem> _items = [
    _NavItem(active: Icons.home, inactive: Icons.home_outlined),
    _NavItem(active: Icons.search, inactive: Icons.search),
    _NavItem(active: Icons.video_library_outlined, inactive: Icons.video_library_outlined),
    _NavItem(
      active: Icons.person_outline,
      inactive: Icons.person_outline,
      asset: 'assets/img/user-icon.png',
    ),
  ];

  Widget _buildIcon(_NavItem item, bool isActive) {
    final color = isActive ? Styles.whitePrimary : Styles.grayDark;
    final asset = item.asset;

    if (asset != null) {
      return AssetIcon(
        asset: asset,
        size: 20,
        boxSize: 24,
        color: color,
        fallback: Icon(item.inactive, color: color, size: 24),
      );
    }

    return Icon(
      isActive ? item.active : item.inactive,
      color: color,
      size: 24,
    );
  }

  @override
  Widget build(BuildContext context) {
    final inset = MediaQuery.viewPaddingOf(context).bottom;
    final bottom = inset > 0 ? inset + 8 : 20.0;

    return Padding(
      padding: EdgeInsets.fromLTRB(20, 0, 20, bottom),
      child: Material(
        color: Styles.bgGray,
        borderRadius: BorderRadius.circular(32),
        clipBehavior: Clip.antiAlias,
        child: SizedBox(
          height: 64,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: List.generate(_items.length, (index) {
              final item = _items[index];
              final isActive = index == currentIndex;

              return InkResponse(
                onTap: isActive ? null : () => navigateToTab(context, index),
                radius: 28,
                child: Padding(
                  padding: const EdgeInsets.all(12),
                  child: _buildIcon(item, isActive),
                ),
              );
            }),
          ),
        ),
      ),
    );
  }
}