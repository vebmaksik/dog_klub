import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../core/breakpoints.dart';
import '../core/theme.dart';

class AppShell extends StatelessWidget {
  final String location;
  final Widget child;
  const AppShell({super.key, required this.location, required this.child});

  static const _destinations = [
    (path: '/', icon: Icons.dashboard_outlined, label: 'Обзор'),
    (path: '/dogs', icon: Icons.pets, label: 'Собаки'),
    (path: '/breeds', icon: Icons.category, label: 'Породы'),
    (path: '/owners', icon: Icons.people, label: 'Владельцы'),
    (path: '/instructors', icon: Icons.badge, label: 'Инструкторы'),
    (path: '/venues', icon: Icons.place, label: 'Площадки'),
    (path: '/groups', icon: Icons.school, label: 'Группы'),
    (path: '/competitions', icon: Icons.emoji_events, label: 'Соревнования'),
  ];

  int get _index {
    final i = _destinations.indexWhere(
      (d) => d.path == '/' ? location == '/' : location.startsWith(d.path),
    );
    return i == -1 ? 0 : i;
  }

  void _onSelect(BuildContext context, int index) {
    context.go(_destinations[index].path);
  }

  @override
  Widget build(BuildContext context) {
    final size = screenSizeOf(context);
    final content = DiagonalBackdrop(
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 1400),
          child: child,
        ),
      ),
    );

    if (size == ScreenSize.compact) {
      return Scaffold(
        backgroundColor: AppTheme.bg,
        body: SafeArea(child: content),
        bottomNavigationBar: NavigationBar(
          selectedIndex: _index,
          onDestinationSelected: (i) => _onSelect(context, i),
          backgroundColor: AppTheme.surface.withValues(alpha: 0.95),
          indicatorColor: AppTheme.accent.withValues(alpha: 0.25),
          destinations: [
            for (final d in _destinations)
              NavigationDestination(icon: Icon(d.icon), label: d.label),
          ],
        ),
      );
    }

    return Scaffold(
      backgroundColor: AppTheme.bg,
      body: Row(
        children: [
          NavigationRail(
            selectedIndex: _index,
            onDestinationSelected: (i) => _onSelect(context, i),
            extended: size == ScreenSize.expanded,
            labelType: size == ScreenSize.expanded
                ? NavigationRailLabelType.none
                : NavigationRailLabelType.all,
            backgroundColor: AppTheme.surface.withValues(alpha: 0.95),
            indicatorColor: AppTheme.accent.withValues(alpha: 0.25),
            destinations: [
              for (final d in _destinations)
                NavigationRailDestination(
                  icon: Icon(d.icon),
                  label: Text(d.label),
                ),
            ],
          ),
          const VerticalDivider(width: 1, color: Colors.black26),
          Expanded(child: SafeArea(child: content)),
        ],
      ),
    );
  }
}
