import 'package:go_router/go_router.dart';
import 'models/queries.dart';
import 'screens/app_shell.dart';
import 'screens/competitions_screen.dart';
import 'screens/dashboard_screen.dart';
import 'screens/dog_form_screen.dart';
import 'screens/dogs_screen.dart';
import 'screens/not_found_screen.dart';
import 'screens/training_screen.dart';

final appRouter = GoRouter(
  initialLocation: '/',
  routes: [
    ShellRoute(
      builder: (context, state, child) =>
          AppShell(location: state.uri.toString(), child: child),
      routes: [
        GoRoute(path: '/', builder: (_, __) => const DashboardScreen()),
        GoRoute(
          path: '/dogs',
          builder: (context, state) {
            final query = DogQuery.fromQueryParameters(
              state.uri.queryParameters,
            );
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
        GoRoute(path: '/training', builder: (_, __) => const TrainingScreen()),
        GoRoute(
          path: '/competitions',
          builder: (_, __) => const CompetitionsScreen(),
        ),
      ],
    ),
  ],
  errorBuilder: (context, state) =>
      NotFoundScreen(location: state.uri.toString()),
);
