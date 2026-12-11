import 'package:flutter/foundation.dart';
import '../core/pb_client.dart';
import '../models/user.dart';

class AuthNotifier extends ChangeNotifier {
  User? _user;
  User? get user => _user;
  bool get isAuthenticated => _user != null;

  bool has(UserRole role) {
    if (_user == null) return false;
    return _user!.role.level >= role.level;
  }

  AuthNotifier() {
    pb.authStore.onChange.listen((_) => _updateUser());
    _updateUser();
  }

  void _updateUser() {
    final record = pb.authStore.record;
    _user = record == null ? null : User.fromRecord(record);
    notifyListeners();
  }

  Future<void> login(String email, String password) async {
    await pb.collection('users').authWithPassword(email, password);
    _updateUser();
  }

  Future<void> register({
    required String username,
    required String password,
    required String email,
    required String fullName,
  }) async {
    await pb.collection('users').create(body: {
      'username': username,
      'password': password,
      'passwordConfirm': password,
      'email': email,
      'emailVisibility': true,
      'fullName': fullName,
      'role': 'user',
    });
    await login(email, password);
  }

  Future<void> logout() async {
    pb.authStore.clear();
    _updateUser();
  }

  Future<void> restore() async {
    if (pb.authStore.isValid) {
      try {
        await pb.collection('users').authRefresh();
      } catch (_) {
        pb.authStore.clear();
      }
    }
    _updateUser();
  }
}