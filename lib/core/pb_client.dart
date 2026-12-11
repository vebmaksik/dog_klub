import 'package:pocketbase/pocketbase.dart';
import 'package:shared_preferences/shared_preferences.dart';

final pb = PocketBase(
  'http://172.17.198.31:8090',
  authStore: AsyncAuthStore(
    save: (String data) async {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('pb_auth', data);
    },
    clear: () async {
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove('pb_auth');
    },
    initial: null,
  ),
);
Future<void> initPbAuth() async {
  final prefs = await SharedPreferences.getInstance();
  final raw = prefs.getString('pb_auth');
  if (raw != null && raw.isNotEmpty) {
    pb.authStore.save(raw, null);
  }
}