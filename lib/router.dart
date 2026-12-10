import 'package:go_router/go_router.dart';
import 'models/queries.dart';
import 'models/user.dart';
import 'screens/admin_users_screen.dart';
import 'screens/app_shell.dart';
import 'screens/breed_form_screen.dart';
import 'screens/breeds_screen.dart';
import 'screens/competition_form_screen.dart';
import 'screens/competitions_screen.dart';
import 'screens/dashboard_screen.dart';
import 'screens/dog_form_screen.dart';
import 'screens/dogs_screen.dart';
import 'screens/forbidden_screen.dart';
import 'screens/group_form_screen.dart';
import 'screens/groups_screen.dart';
import 'screens/instructor_form_screen.dart';
import 'screens/instructors_screen.dart';
import 'screens/login_screen.dart';
import 'screens/not_found_screen.dart';
import 'screens/owner_form_screen.dart';
import 'screens/owners_screen.dart';
import 'screens/register_screen.dart';
import 'screens/venue_form_screen.dart';
import 'screens/venues_screen.dart';
import 'state/auth_notifier.dart';

GoRouter buildRouter(AuthNotifier auth) {
  return GoRouter(
    refreshListenable: auth,
    initialLocation: '/',
    redirect: (context, state) {
      final loggedIn = auth.isAuthenticated;
      final target = state.matchedLocation;
      final isPublic = target == '/login' || target == '/register';

      if (!loggedIn && !isPublic) {
        return '/login?from=${Uri.encodeComponent(state.uri.toString())}';
      }
      if (loggedIn && isPublic) return '/';
      return null;
    },
    routes: [
      GoRoute(path: '/login', builder: (_, __) => const LoginScreen()),
      GoRoute(path: '/register', builder: (_, __) => const RegisterScreen()),
      GoRoute(path: '/forbidden', builder: (_, __) => const ForbiddenScreen()),
      ShellRoute(
        builder: (context, state, child) => AppShell(
          location: state.uri.toString(),
          child: child,
        ),
        routes: [
          GoRoute(path: '/', builder: (_, __) => const DashboardScreen()),
          GoRoute(
            path: '/dogs',
            builder: (context, state) {
              final query =
                  DogQuery.fromQueryParameters(state.uri.queryParameters);
              return DogsScreen(initialQuery: query);
            },
            routes: [
              GoRoute(path: 'new', builder: (_, __) => const DogFormScreen()),
              GoRoute(
                path: ':id/edit',
                builder: (_, state) => DogFormScreen(
                  dogId: int.tryParse(state.pathParameters['id'] ?? ''),
                ),
              ),
            ],
          ),
          GoRoute(
            path: '/breeds',
            builder: (_, __) => const BreedsScreen(),
            routes: [
              GoRoute(path: 'new', builder: (_, __) => const BreedFormScreen()),
              GoRoute(
                path: ':id/edit',
                builder: (_, state) => BreedFormScreen(
                  id: int.tryParse(state.pathParameters['id'] ?? ''),
                ),
              ),
            ],
          ),
          GoRoute(
            path: '/owners',
            builder: (_, __) => const OwnersScreen(),
            redirect: (context, state) =>
                auth.has(UserRole.librarian) ? null : '/forbidden',
            routes: [
              GoRoute(path: 'new', builder: (_, __) => const OwnerFormScreen()),
              GoRoute(
                path: ':id/edit',
                builder: (_, state) => OwnerFormScreen(
                  id: int.tryParse(state.pathParameters['id'] ?? ''),
                ),
              ),
            ],
          ),
          GoRoute(
            path: '/venues',
            builder: (_, __) => const VenuesScreen(),
            routes: [
              GoRoute(path: 'new', builder: (_, __) => const VenueFormScreen()),
              GoRoute(
                path: ':id/edit',
                builder: (_, state) => VenueFormScreen(
                  id: int.tryParse(state.pathParameters['id'] ?? ''),
                ),
              ),
            ],
          ),
          GoRoute(
            path: '/groups',
            builder: (_, __) => const GroupsScreen(),
            routes: [
              GoRoute(path: 'new', builder: (_, __) => const GroupFormScreen()),
              GoRoute(
                path: ':id/edit',
                builder: (_, state) => GroupFormScreen(
                  id: int.tryParse(state.pathParameters['id'] ?? ''),
                ),
              ),
            ],
          ),
          GoRoute(
            path: '/instructors',
            builder: (_, __) => const InstructorsScreen(),
            redirect: (context, state) =>
                auth.has(UserRole.librarian) ? null : '/forbidden',
            routes: [
              GoRoute(
                  path: 'new',
                  builder: (_, __) => const InstructorFormScreen()),
              GoRoute(
                path: ':id/edit',
                builder: (_, state) => InstructorFormScreen(
                  id: int.tryParse(state.pathParameters['id'] ?? ''),
                ),
              ),
            ],
          ),
          GoRoute(
            path: '/competitions',
            builder: (_, __) => const CompetitionsScreen(),
            routes: [
              GoRoute(
                  path: 'new',
                  builder: (_, __) => const CompetitionFormScreen()),
              GoRoute(
                path: ':id/edit',
                builder: (_, state) => CompetitionFormScreen(
                  id: int.tryParse(state.pathParameters['id'] ?? ''),
                ),
              ),
            ],
          ),
          GoRoute(
            path: '/admin/users',
            builder: (_, __) => const AdminUsersScreen(),
            redirect: (context, state) =>
                auth.has(UserRole.admin) ? null : '/forbidden',
          ),
        ],
      ),
    ],
    errorBuilder: (context, state) =>
        NotFoundScreen(location: state.uri.toString()),
  );
}