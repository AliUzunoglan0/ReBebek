import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'api.dart';
import 'models.dart';

enum AuthStatus { unknown, signedOut, signedIn }

class AuthState {
  const AuthState(this.status, [this.me]);
  final AuthStatus status;
  final Me? me;
  bool get signedIn => status == AuthStatus.signedIn;
}

final authProvider = NotifierProvider<AuthController, AuthState>(AuthController.new);

class AuthController extends Notifier<AuthState> {
  ApiClient get _api => ref.read(apiProvider);

  @override
  AuthState build() {
    Future.microtask(_restore);
    return const AuthState(AuthStatus.unknown);
  }

  Future<void> _restore() async {
    await _api.tokens.load();
    if (_api.tokens.access == null) {
      state = const AuthState(AuthStatus.signedOut);
      return;
    }
    try {
      await refreshMe();
    } catch (_) {
      await _api.tokens.clear();
      state = const AuthState(AuthStatus.signedOut);
    }
  }

  Future<void> refreshMe() async {
    final me = Me.fromJson(await _api.get<Json>('/me'));
    state = AuthState(AuthStatus.signedIn, me);
  }

  Future<void> login(String email, String password) =>
      _signIn(_api.post<Json>('/auth/login', {'email': email, 'password': password}));

  Future<void> register(String name, String email, String password) =>
      _signIn(_api.post<Json>('/auth/register', {'name': name, 'email': email, 'password': password}));

  Future<void> _signIn(Future<Json> call) async {
    final res = await call;
    await _api.tokens.save(res['accessToken'] as String, res['refreshToken'] as String);
    await refreshMe();
  }

  Future<void> logout() async {
    final refresh = _api.tokens.refresh;
    if (refresh != null) {
      try {
        await _api.post<void>('/auth/logout', {'refreshToken': refresh});
      } catch (_) {}
    }
    await _api.tokens.clear();
    state = const AuthState(AuthStatus.signedOut);
  }

  Future<void> deleteAccount() async {
    await _api.delete<void>('/me');
    await _api.tokens.clear();
    state = const AuthState(AuthStatus.signedOut);
  }

  /// Geliştirme ortamında sunucu kodu yanıtta döner (`devCode`); üretimde null.
  Future<String?> sendPhoneCode(String phone) async {
    final res = await _api.post<Json>('/auth/phone/send-code', {'phone': phone});
    return res['devCode'] as String?;
  }

  Future<void> verifyPhone(String phone, String code) async {
    await _api.post<Json>('/auth/phone/verify', {'phone': phone, 'code': code});
    await refreshMe();
  }
}
