import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_web_plugins/url_strategy.dart';
import 'package:provider/provider.dart';
import 'core/api_client.dart';
import 'core/theme.dart';
import 'repositories/api_dog_repository.dart';
import 'repositories/api_repositories.dart';
import 'repositories/dog_repository.dart';
import 'router.dart';
import 'state/competition_list_notifier.dart';
import 'state/dog_list_notifier.dart';
import 'state/training_list_notifier.dart';

void main() {
  usePathUrlStrategy();
  runApp(const KennelApp());
}

class KennelApp extends StatelessWidget {
  const KennelApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        Provider<Dio>(create: (_) => buildDio()),

        // Интерфейс DogRepository — для DogListNotifier
        ProxyProvider<Dio, DogRepository>(
          update: (_, dio, __) => ApiDogRepository(dio),
        ),

        // Конкретный ApiDogRepository — для форм, которые читают его напрямую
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
        routerConfig: appRouter,
      ),
    );
  }
}