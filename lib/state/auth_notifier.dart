import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../core/api_exceptions.dart';
import '../core/auth_api.dart';
import '../models/user.dart';

class AuthNotifier extends ChangeNotifier {
  static const _kAccess = 'auth_access_token';
  static const _kRefresh = 'auth_refresh_token';
  static const _kSessionStart = 'auth_session_start';
  static const _kLastActivity = 'auth_last_activity';

  final SharedPreferences _prefs;
  final AuthApi _api;
  AuthNotifier(this._prefs, this._api);

  User? _user;
  String? _accessToken;
  String? _refreshToken;

  User? get user => _user;
  String? get accessToken => _accessToken;
  bool get isAuthenticated => _user != null;

  bool has(UserRole role) => _user != null && _user!.role.level >= role.level;

  Timer? _inactivityTimer;
  Timer? _warningTimer;
  Timer? _sessionTimer;

  final ValueNotifier<Duration?> sessionWarning = ValueNotifier(null);
  final ValueNotifier<bool> sessionExpired = ValueNotifier(false);

  static const sessionMaxDuration = Duration(hours: 8);
  static const inactivityTimeout = Duration(minutes: 3);
  static const warningBefore = Duration(seconds: 30);

  Future<void> restore() async {
    final access = _prefs.getString(_kAccess);
    final refresh = _prefs.getString(_kRefresh);
    if (access == null) return;
    _accessToken = access;
    _refreshToken = refresh;
    try {
      _user = await _api.me();
    } on UnauthorizedException {
      if (refresh != null) {
        try {
          await refreshTokens();
        } catch (_) {
          await logout();
        }
      } else {
        await logout();
      }
    } catch (_) {
      // Сервер недоступен: сессию не сбрасываем
    }
    _startSessionClock();
    notifyListeners();
  }

  Future<void> login(String username, String password) async {
    final result = await _api.login(username, password);
    _accessToken = result.accessToken;
    _refreshToken = result.refreshToken;
    _user = result.user;
    await _prefs.setString(_kAccess, result.accessToken);
    await _prefs.setString(_kRefresh, result.refreshToken);
    await _prefs.setString(_kSessionStart, DateTime.now().toIso8601String());
    _startSessionClock();
    notifyListeners();
  }

  Future<void> refreshTokens() async {
    if (_refreshToken == null) throw const UnauthorizedException();
    final result = await _api.refresh(_refreshToken!);
    _accessToken = result.accessToken;
    _refreshToken = result.refreshToken;
    _user = result.user;
    await _prefs.setString(_kAccess, result.accessToken);
    await _prefs.setString(_kRefresh, result.refreshToken);
    notifyListeners();
  }

  Future<void> logout() async {
    _inactivityTimer?.cancel();
    _warningTimer?.cancel();
    _sessionTimer?.cancel();
    sessionWarning.value = null;
    sessionExpired.value = false;
    _user = null;
    _accessToken = null;
    _refreshToken = null;
    await _prefs.remove(_kAccess);
    await _prefs.remove(_kRefresh);
    await _prefs.remove(_kSessionStart);
    await _prefs.remove(_kLastActivity);
    notifyListeners();
  }

  void registerActivity() {
    if (!isAuthenticated) return;
    _prefs.setString(_kLastActivity, DateTime.now().toIso8601String());
    _restartInactivityTimer();
  }

  void _restartInactivityTimer() {
    _inactivityTimer?.cancel();
    _warningTimer?.cancel();
    sessionWarning.value = null;

    _warningTimer = Timer(inactivityTimeout - warningBefore, () {
      var seconds = 30;
      sessionWarning.value = Duration(seconds: seconds);
      Timer.periodic(const Duration(seconds: 1), (t) {
        seconds--;
        if (seconds <= 0) {
          t.cancel();
          sessionWarning.value = null;
          logout();
        } else {
          sessionWarning.value = Duration(seconds: seconds);
        }
      });
    });

    _inactivityTimer = Timer(inactivityTimeout, () {});
  }

  void _startSessionClock() {
    _sessionTimer?.cancel();
    final startRaw = _prefs.getString(_kSessionStart);
    final start = DateTime.tryParse(startRaw ?? '') ?? DateTime.now();
    final elapsed = DateTime.now().difference(start);
    final remaining = sessionMaxDuration - elapsed;
    if (remaining.isNegative) {
      logout();
      return;
    }
    _sessionTimer = Timer(remaining, () {
      sessionExpired.value = true;
      logout();
    });
  }
}