import 'package:flutter/material.dart';
import 'package:flutter_web_plugins/url_strategy.dart';
import 'package:provider/provider.dart';
import 'core/theme.dart';
import 'data/in_memory_repositories.dart';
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
    final dogRepo = InMemoryDogRepository();
    final trainingRepo = InMemoryTrainingRepository();
    final competitionRepo = InMemoryCompetitionRepository();

    return MultiProvider(
      providers: [
        Provider<DogRepository>.value(value: dogRepo),
        Provider.value(value: trainingRepo),
        Provider.value(value: competitionRepo),
        ChangeNotifierProvider(create: (_) => DogListNotifier(dogRepo)..load()),
        ChangeNotifierProvider(
          create: (_) => TrainingListNotifier(trainingRepo)..load(),
        ),
        ChangeNotifierProvider(
          create: (_) => CompetitionListNotifier(competitionRepo)..load(),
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
