import 'package:go_router/go_router.dart';
import 'models/queries.dart';
import 'models/user.dart';
import 'screens/admin_dashboard_screen.dart';
import 'screens/app_shell.dart';
import 'screens/dashboard_screen.dart';
import 'screens/dog_form_screen.dart';
import 'screens/dogs_screen.dart';
import 'screens/entities_screen.dart';
import 'screens/forbidden_screen.dart';
import 'screens/login_screen.dart';
import 'screens/not_found_screen.dart';
import 'state/auth_notifier.dart';

GoRouter buildRouter(AuthNotifier auth) {
  return GoRouter(
    refreshListenable: auth,
    initialLocation: '/',
    redirect: (context, state) {
      final loggedIn = auth.isAuthenticated;
      final target = state.matchedLocation;
      final isPublic = target == '/login';

      if (!loggedIn && !isPublic) return '/login';
      if (loggedIn && isPublic) return '/';

      if (target.startsWith('/admin') && !auth.has(UserRole.admin)) {
        return '/forbidden';
      }
      return null;
    },
    routes: [
      GoRoute(path: '/login', builder: (context, state) => const LoginScreen()),
      GoRoute(path: '/forbidden', builder: (context, state) => const ForbiddenScreen()),
      ShellRoute(
        builder: (context, state, child) => AppShell(location: state.uri.toString(), child: child),
        routes: [
          GoRoute(path: '/', builder: (context, state) => const DashboardScreen()),
          GoRoute(
            path: '/dogs',
            builder: (context, state) => DogsScreen(
              initialQuery: DogQuery.fromQueryParameters(state.uri.queryParameters),
            ),
            routes: [
              GoRoute(path: 'new', builder: (context, state) => const DogFormScreen()),
              GoRoute(
                path: ':id/edit',
                builder: (context, state) => DogFormScreen(dogId: state.pathParameters['id']),
              ),
            ],
          ),
          // --- Справочники через универсальный экран ---
          GoRoute(
            path: '/breeds',
            builder: (context, state) => const EntitiesScreen(
              title: 'Породы',
              collection: 'breeds',
              fieldKeys: ['name', 'group'],
              fieldLabels: ['Название', 'Группа'],
            ),
          ),
          GoRoute(
            path: '/owners',
            builder: (context, state) => const EntitiesScreen(
              title: 'Владельцы',
              collection: 'owners',
              fieldKeys: ['fullName', 'email', 'phone'],
              fieldLabels: ['ФИО', 'Email', 'Телефон'],
            ),
          ),
          GoRoute(
            path: '/venues',
            builder: (context, state) => const EntitiesScreen(
              title: 'Площадки',
              collection: 'venues',
              fieldKeys: ['name', 'address', 'surface', 'capacity'],
              fieldLabels: ['Название', 'Адрес', 'Покрытие', 'Вместимость'],
            ),
          ),
          GoRoute(
            path: '/instructors',
            builder: (context, state) => const EntitiesScreen(
              title: 'Инструкторы',
              collection: 'instructors',
              fieldKeys: ['userId', 'specialization', 'experienceYears'],
              fieldLabels: ['ID Пользователя', 'Специализация', 'Стаж'],
            ),
          ),
          // --- Админка ---
          GoRoute(
            path: '/admin',
            builder: (context, state) => const AdminDashboardScreen(),
          ),
        ],
      ),
    ],
    errorBuilder: (context, state) => NotFoundScreen(location: state.uri.toString()),
  );
}