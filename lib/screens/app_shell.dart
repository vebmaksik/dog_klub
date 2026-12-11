import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import '../core/breakpoints.dart';
import '../core/theme.dart';
import '../models/user.dart';
import '../state/auth_notifier.dart';

class AppShell extends StatelessWidget {
  final String location;
  final Widget child;
  const AppShell({super.key, required this.location, required this.child});

  static const _destinations = [
    (path: '/', icon: Icons.dashboard_outlined, label: 'Обзор', role: UserRole.reader),
    (path: '/dogs', icon: Icons.pets, label: 'Собаки', role: UserRole.reader),
    (path: '/breeds', icon: Icons.category, label: 'Породы', role: UserRole.reader),
    (path: '/owners', icon: Icons.people, label: 'Владельцы', role: UserRole.librarian),
    (path: '/venues', icon: Icons.place, label: 'Площадки', role: UserRole.librarian),
    (path: '/instructors', icon: Icons.badge, label: 'Инструкторы', role: UserRole.admin),
    (path: '/admin', icon: Icons.admin_panel_settings, label: 'Статистика', role: UserRole.admin),
  ];

  int get _index {
    final i = _destinations.indexWhere((d) => d.path == '/' ? location == '/' : location.startsWith(d.path));
    return i == -1 ? 0 : i;
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthNotifier>();
    final size = screenSizeOf(context);
    final visible = _destinations.where((d) => auth.has(d.role)).toList();

    final logoutButton = IconButton(
      tooltip: 'Выйти',
      icon: const Icon(Icons.logout),
      onPressed: () async {
        await context.read<AuthNotifier>().logout();
        if (context.mounted) context.go('/login');
      },
    );

    if (size == ScreenSize.compact) {
      return Scaffold(
        backgroundColor: AppTheme.bg,
        appBar: AppBar(title: Text(auth.user?.fullName ?? 'Клуб'), actions: [logoutButton]),
        body: SafeArea(child: child),
        bottomNavigationBar: NavigationBar(
          selectedIndex: _index.clamp(0, visible.length - 1),
          onDestinationSelected: (i) => context.go(visible[i].path),
          destinations: [for (final d in visible) NavigationDestination(icon: Icon(d.icon), label: d.label)],
        ),
      );
    }

    return Scaffold(
      backgroundColor: AppTheme.bg,
      appBar: AppBar(title: Text(auth.user?.fullName ?? 'Клуб'), actions: [logoutButton]),
      body: Row(
        children: [
          NavigationRail(
            selectedIndex: _index.clamp(0, visible.length - 1),
            onDestinationSelected: (i) => context.go(visible[i].path),
            extended: size == ScreenSize.expanded,
            destinations: [for (final d in visible) NavigationRailDestination(icon: Icon(d.icon), label: Text(d.label))],
          ),
          const VerticalDivider(width: 1, color: Colors.black26),
          Expanded(child: SafeArea(child: child)),
        ],
      ),
    );
  }
}