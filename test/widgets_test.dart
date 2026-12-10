import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'package:kennel_club/core/api_exceptions.dart';
import 'package:kennel_club/core/theme.dart';
import 'package:kennel_club/models/dog.dart';
import 'package:kennel_club/models/page_result.dart';
import 'package:kennel_club/models/queries.dart';
import 'package:kennel_club/models/user.dart';
import 'package:kennel_club/repositories/dog_repository.dart';
import 'package:kennel_club/screens/dogs_screen.dart';
import 'package:kennel_club/state/auth_notifier.dart';
import 'package:kennel_club/state/dog_list_notifier.dart';

class FakeDogRepository implements DogRepository {
  final PageResult<Dog> result;
  final Exception? error;
  final Duration delay;

  FakeDogRepository({
    this.result = const PageResult(items: [], page: 1, size: 10, total: 0),
    this.error,
    this.delay = Duration.zero,
  });

  @override
  Future<PageResult<Dog>> find(DogQuery q, {dynamic cancelToken}) async {
    if (delay > Duration.zero) await Future.delayed(delay);
    if (error != null) throw error!;
    return result;
  }

  @override
  Future<Dog?> findById(int id) async => null;
  @override
  Future<Dog> create(Dog dog) async => dog;
  @override
  Future<Dog> update(Dog dog) async => dog;
  @override
  Future<void> softDelete(int id) async {}
  @override
  Future<void> restore(int id) async {}
}

Widget buildTestApp({
  required Widget child,
  required DogRepository repo,
  UserRole role = UserRole.admin,
}) {
  final fakeAuth = _FakeAuth(role);
  final router = GoRouter(
    initialLocation: '/',
    routes: [GoRoute(path: '/', builder: (_, __) => child)],
  );
  return MultiProvider(
    providers: [
      ChangeNotifierProvider<AuthNotifier>.value(value: fakeAuth),
      ChangeNotifierProvider<DogListNotifier>(
        create: (_) => DogListNotifier(repo)..load(),
      ),
    ],
    child: MaterialApp.router(theme: AppTheme.dark, routerConfig: router),
  );
}

class _FakeAuth extends AuthNotifier {
  final UserRole role;
  _FakeAuth(this.role)
      : super(_FakePrefs(), _FakeAuthApi());

  @override
  User? get user => User(
        id: 1,
        fullName: 'Тест',
        email: 't@t.ru',
        role: role,
      );

  @override
  bool get isAuthenticated => true;

  @override
  bool has(UserRole r) => role.level >= r.level;
}

class _FakePrefs implements dynamic {
  @override
  dynamic noSuchMethod(Invocation i) => null;
}

class _FakeAuthApi implements dynamic {
  @override
  dynamic noSuchMethod(Invocation i) => null;
}

void main() {
  testWidgets('Показывает индикатор загрузки', (tester) async {
    final repo = FakeDogRepository(delay: const Duration(seconds: 1));
    await tester.pumpWidget(
      buildTestApp(child: const DogsScreen(initialQuery: DogQuery()), repo: repo),
    );
    await tester.pump();
    expect(find.byType(CircularProgressIndicator), findsOneWidget);
  });

  testWidgets('Показывает пустой результат', (tester) async {
    final repo = FakeDogRepository();
    await tester.pumpWidget(
      buildTestApp(child: const DogsScreen(initialQuery: DogQuery()), repo: repo),
    );
    await tester.pumpAndSettle();
    expect(find.text('Собаки не найдены'), findsOneWidget);
    expect(find.byType(CircularProgressIndicator), findsNothing);
  });

  testWidgets('Показывает ошибку и кнопку повтора', (tester) async {
    final repo = FakeDogRepository(error: const NetworkException('Сервер недоступен'));
    await tester.pumpWidget(
      buildTestApp(child: const DogsScreen(initialQuery: DogQuery()), repo: repo),
    );
    await tester.pumpAndSettle();
    expect(find.text('Сервер недоступен'), findsOneWidget);
    expect(find.text('Повторить'), findsOneWidget);
  });

  testWidgets('Скрывает кнопку добавления для reader', (tester) async {
    final repo = FakeDogRepository();
    await tester.pumpWidget(
      buildTestApp(
        child: const DogsScreen(initialQuery: DogQuery()),
        repo: repo,
        role: UserRole.reader,
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Добавить'), findsNothing);
  });

  testWidgets('Показывает кнопку добавления для admin', (tester) async {
    final repo = FakeDogRepository();
    await tester.pumpWidget(
      buildTestApp(
        child: const DogsScreen(initialQuery: DogQuery()),
        repo: repo,
        role: UserRole.admin,
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Добавить'), findsOneWidget);
  });
}