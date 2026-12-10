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
    (path: '/instructors', icon: Icons.badge, label: 'Инструкторы', role: UserRole.librarian),
    (path: '/venues', icon: Icons.place, label: 'Площадки', role: UserRole.reader),
    (path: '/groups', icon: Icons.school, label: 'Группы', role: UserRole.reader),
    (path: '/competitions', icon: Icons.emoji_events, label: 'Соревнования', role: UserRole.reader),
    (path: '/admin/users', icon: Icons.admin_panel_settings, label: 'Пользователи', role: UserRole.admin),
  ];

  int get _index {
    final i = _destinations.indexWhere((d) =>
        d.path == '/' ? location == '/' : location.startsWith(d.path));
    return i == -1 ? 0 : i;
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthNotifier>();
    final size = screenSizeOf(context);
    final visible = _destinations.where((d) => auth.has(d.role)).toList();

    final content = DiagonalBackdrop(
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 1400),
          child: child,
        ),
      ),
    );

    final logoutButton = IconButton(
      tooltip: 'Выйти',
      icon: const Icon(Icons.logout),
      onPressed: () async {
        final router = GoRouter.of(context);
        await context.read<AuthNotifier>().logout();
        if (context.mounted) router.go('/login');
      },
    );

    if (size == ScreenSize.compact) {
      return Scaffold(
        backgroundColor: AppTheme.bg,
        appBar: AppBar(
          title: Text(auth.user?.fullName ?? 'Клуб'),
          actions: [logoutButton],
        ),
        body: SafeArea(child: content),
        bottomNavigationBar: NavigationBar(
          selectedIndex: visible.isEmpty ? 0 : visible.indexWhere((d) =>
              d.path == '/' ? location == '/' : location.startsWith(d.path)).clamp(0, visible.length - 1),
          onDestinationSelected: (i) => context.go(visible[i].path),
          backgroundColor: AppTheme.surface.withValues(alpha: 0.95),
          indicatorColor: AppTheme.accent.withValues(alpha: 0.25),
          destinations: [
            for (final d in visible)
              NavigationDestination(icon: Icon(d.icon), label: d.label),
          ],
        ),
      );
    }

    return Scaffold(
      backgroundColor: AppTheme.bg,
      appBar: AppBar(
        title: Text(auth.user?.fullName ?? 'Клуб'),
        actions: [logoutButton],
      ),
      body: Row(
        children: [
          NavigationRail(
            selectedIndex: visible.isEmpty ? 0 : visible.indexWhere((d) =>
                d.path == '/' ? location == '/' : location.startsWith(d.path)).clamp(0, visible.length - 1),
            onDestinationSelected: (i) => context.go(visible[i].path),
            extended: size == ScreenSize.expanded,
            labelType: size == ScreenSize.expanded
                ? NavigationRailLabelType.none
                : NavigationRailLabelType.all,
            backgroundColor: AppTheme.surface.withValues(alpha: 0.95),
            indicatorColor: AppTheme.accent.withValues(alpha: 0.25),
            destinations: [
              for (final d in visible)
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