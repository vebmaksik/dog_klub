import 'package:flutter/material.dart';
import 'package:flutter_web_plugins/url_strategy.dart';
import 'package:provider/provider.dart';
import 'core/pb_client.dart';
import 'core/theme.dart';
import 'repositories/dog_repository.dart';
import 'repositories/pb_dog_repository.dart';
import 'router.dart';
import 'state/auth_notifier.dart';
import 'state/dog_list_notifier.dart';

void main() async {
  usePathUrlStrategy();
  WidgetsFlutterBinding.ensureInitialized();

  await initPbAuth();
  final auth = AuthNotifier();
  await auth.restore();

  runApp(KennelApp(auth: auth));
}

class KennelApp extends StatelessWidget {
  final AuthNotifier auth;
  const KennelApp({super.key, required this.auth});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider<AuthNotifier>.value(value: auth),
        Provider<DogRepository>(create: (_) => PbDogRepository()),
        ChangeNotifierProvider(
          create: (c) => DogListNotifier(c.read<DogRepository>())..load(),
        ),
      ],
      child: MaterialApp.router(
        title: 'Кинологический клуб',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.dark,
        routerConfig: buildRouter(auth),
      ),
    );
  }
}