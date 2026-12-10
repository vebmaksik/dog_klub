import 'package:flutter/material.dart';
import 'package:flutter_web_plugins/url_strategy.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'core/theme.dart';
import 'repositories/dog_repository.dart';
import 'repositories/persistent_repositories.dart';
import 'router.dart';
import 'state/competition_list_notifier.dart';
import 'state/dog_list_notifier.dart';
import 'state/training_list_notifier.dart';

Future<void> main() async {
  usePathUrlStrategy();
  WidgetsFlutterBinding.ensureInitialized();
  final prefs = await SharedPreferences.getInstance();
  final storageInfo = await checkStorageVersion(prefs);
  runApp(KennelApp(prefs: prefs, storageInfo: storageInfo));
}

class KennelApp extends StatelessWidget {
  final SharedPreferences prefs;
  final StorageInfo storageInfo;
  const KennelApp({super.key, required this.prefs, required this.storageInfo});

  @override
  Widget build(BuildContext context) {
    final dogRepo = PersistentDogRepository(prefs);
    final breedRepo = PersistentBreedRepository(prefs);
    final ownerRepo = PersistentOwnerRepository(prefs);
    final venueRepo = PersistentVenueRepository(prefs);
    final groupRepo = PersistentGroupRepository(prefs);
    final instructorRepo = PersistentInstructorRepository(prefs);
    final competitionRepo = PersistentCompetitionRepository(prefs);

    return MultiProvider(
      providers: [
        // Интерфейс — для DogListNotifier, который принимает DogRepository
        Provider<DogRepository>.value(value: dogRepo),
        // Конкретный класс — для форм и экранов, которые читают PersistentDogRepository
        Provider<PersistentDogRepository>.value(value: dogRepo),
        Provider<PersistentBreedRepository>.value(value: breedRepo),
        Provider<PersistentOwnerRepository>.value(value: ownerRepo),
        Provider<PersistentVenueRepository>.value(value: venueRepo),
        Provider<PersistentGroupRepository>.value(value: groupRepo),
        Provider<PersistentInstructorRepository>.value(value: instructorRepo),
        Provider<PersistentCompetitionRepository>.value(value: competitionRepo),
        ChangeNotifierProvider(
          create: (_) => DogListNotifier(dogRepo)..load(),
        ),
        ChangeNotifierProvider(
          create: (_) => TrainingListNotifier(groupRepo, venueRepo)..load(),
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
        builder: (context, child) {
          if (storageInfo.migrated) {
            WidgetsBinding.instance.addPostFrameCallback((_) {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(storageInfo.message),
                  behavior: SnackBarBehavior.floating,
                ),
              );
            });
          }
          return child ?? const SizedBox.shrink();
        },
      ),
    );
  }
}