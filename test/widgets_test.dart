import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:kennel_club/core/api_exceptions.dart';
import 'package:kennel_club/core/auth_api.dart';
import 'package:kennel_club/core/theme.dart';
import 'package:kennel_club/models/dog.dart';
import 'package:kennel_club/models/page_result.dart';
import 'package:kennel_club/models/queries.dart';
import 'package:kennel_club/models/user.dart';
import 'package:kennel_club/repositories/dog_repository.dart';
import 'package:kennel_club/screens/dogs_screen.dart';
import 'package:kennel_club/state/auth_notifier.dart';
import 'package:kennel_club/state/dog_list_notifier.dart';

// ── Фейковый репозиторий собак ──
class FakeDogRepository implements DogRepository {
  final PageResult<Dog> result;
  final Exception? error;

  FakeDogRepository({
    this.result = const PageResult(items: [], page: 1, size: 10, total: 0),
    this.error,
  });

  @override
  Future<PageResult<Dog>> find(DogQuery q, {dynamic cancelToken}) async {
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

// ── Фейковый AuthNotifier для тестов ──
class FakeAuthNotifier extends AuthNotifier {
  final UserRole role;

  FakeAuthNotifier(this.role) : super(_prefsInstance!, _DummyAuthApi());

  @override
  User? get user => User(
        id: 1,
        fullName: 'Тестовый Пользователь',
        email: 'test@test.ru',
        role: role,
      );

  @override
  bool get isAuthenticated => true;

  @override
  bool has(UserRole r) => role.level >= r.level;
}

SharedPreferences? _prefsInstance;

class _DummyAuthApi implements AuthApi {
  @override
  dynamic noSuchMethod(Invocation invocation) => null;
}

Widget buildTestApp({
  required Widget child,
  required DogRepository repo,
  UserRole role = UserRole.admin,
}) {
  final fakeAuth = FakeAuthNotifier(role);
  final router = GoRouter(
    initialLocation: '/',
    routes: [GoRoute(path: '/', builder: (_, __) => Scaffold(body: child))],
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

void main() {
  setUpAll(() async {
    SharedPreferences.setMockInitialValues({});
    _prefsInstance = await SharedPreferences.getInstance();
  });

  // Устанавливаем размер окна для тестов, чтобы фильтры помещались
  setUp(() {
    TestWidgetsFlutterBinding.ensureInitialized();
    // Изменяем размер окна по умолчанию на 1200x800
    final view = TestWidgetsFlutterBinding.instance.platformDispatcher.views.first;
    view.physicalSize = const Size(1200, 800);
    view.devicePixelRatio = 1.0;
  });

  tearDown(() {
    final view = TestWidgetsFlutterBinding.instance.platformDispatcher.views.first;
    view.resetPhysicalSize();
    view.resetDevicePixelRatio();
  });

  testWidgets('Показывает индикатор загрузки', (tester) async {
    final repo = FakeDogRepository();
    await tester.pumpWidget(
      buildTestApp(child: const DogsScreen(initialQuery: DogQuery()), repo: repo),
    );
    // Первый кадр — загрузка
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