import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_web_plugins/url_strategy.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'core/api_client.dart';
import 'core/auth_api.dart';
import 'core/theme.dart';
import 'repositories/api_dog_repository.dart';
import 'repositories/api_repositories.dart';
import 'repositories/dog_repository.dart';
import 'router.dart';
import 'state/auth_notifier.dart';
import 'state/competition_list_notifier.dart';
import 'state/dog_list_notifier.dart';
import 'state/training_list_notifier.dart';
import 'core/inactivity_watcher.dart';

Future<void> main() async {
  usePathUrlStrategy();
  WidgetsFlutterBinding.ensureInitialized();
  final prefs = await SharedPreferences.getInstance();

  late final AuthNotifier auth;
  final dio = buildDio(
    tokenProvider: () => auth.accessToken,
    tokenRefresher: TokenRefresher(
      refresh: () => auth.refreshTokens(),
      onFail: () => auth.logout(),
    ),
  );
  auth = AuthNotifier(prefs, AuthApi(dio));
  await auth.restore();

  runApp(KennelApp(prefs: prefs, auth: auth, dio: dio));
}

class KennelApp extends StatelessWidget {
  final SharedPreferences prefs;
  final AuthNotifier auth;
  final Dio dio;
  const KennelApp({
    super.key,
    required this.prefs,
    required this.auth,
    required this.dio,
  });

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        Provider<Dio>.value(value: dio),
        Provider<AuthApi>.value(value: AuthApi(dio)),
        ChangeNotifierProvider<AuthNotifier>.value(value: auth),

        ProxyProvider<Dio, DogRepository>(
          update: (_, dio, __) => ApiDogRepository(dio),
        ),
        ProxyProvider<Dio, ApiDogRepository>(
          update: (_, dio, __) => ApiDogRepository(dio),
        ),
        ProxyProvider<Dio, ApiBreedRepository>(
          update: (_, dio, __) => ApiBreedRepository(dio),
        ),
        ProxyProvider<Dio, ApiOwnerRepository>(
          update: (_, dio, __) => ApiOwnerRepository(dio),
        ),
        ProxyProvider<Dio, ApiVenueRepository>(
          update: (_, dio, __) => ApiVenueRepository(dio),
        ),
        ProxyProvider<Dio, ApiGroupRepository>(
          update: (_, dio, __) => ApiGroupRepository(dio),
        ),
        ProxyProvider<Dio, ApiInstructorRepository>(
          update: (_, dio, __) => ApiInstructorRepository(dio),
        ),
        ProxyProvider<Dio, ApiCompetitionRepository>(
          update: (_, dio, __) => ApiCompetitionRepository(dio),
        ),

        ChangeNotifierProvider(
          create: (context) =>
              DogListNotifier(context.read<DogRepository>())..load(),
        ),
        ChangeNotifierProvider(
          create: (context) => TrainingListNotifier(
            context.read<ApiGroupRepository>(),
            context.read<ApiVenueRepository>(),
          )..load(),
        ),
        ChangeNotifierProvider(
          create: (context) => CompetitionListNotifier(
            context.read<ApiCompetitionRepository>(),
          )..load(),
        ),
      ],
      child: MaterialApp.router(
        title: 'Кинологический клуб',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.dark,
        routerConfig: buildRouter(auth),
        builder: (context, child) {
          return InactivityWatcher(
            timeout: AuthNotifier.inactivityTimeout,
            onTimeout: () {},
            child: Stack(
              children: [
                child ?? const SizedBox.shrink(),
                ValueListenableBuilder<Duration?>(
                  valueListenable: auth.sessionWarning,
                  builder: (context, warning, _) {
                    if (warning == null) return const SizedBox.shrink();
                    return Positioned(
                      top: 0,
                      left: 0,
                      right: 0,
                      child: Material(
                        color: AppTheme.danger,
                        child: SafeArea(
                          bottom: false,
                          child: Padding(
                            padding: const EdgeInsets.all(12),
                            child: Text(
                              'Сессия завершится через ${warning.inSeconds} с',
                              textAlign: TextAlign.center,
                              style: const TextStyle(color: Colors.white),
                            ),
                          ),
                        ),
                      ),
                    );
                  },
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}