import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:dio/dio.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:google_sign_in/google_sign_in.dart';
import '../../../../core/network/api_response.dart';
import '../../../../core/network/auth_interceptor.dart';
import '../../../../core/network/dio_client.dart';
import '../../../../core/storage/secure_storage.dart';
import '../../data/auth_api.dart';
import '../../data/auth_repository.dart';
import '../../domain/auth_state.dart';
import '../../domain/user_model.dart';

// ── Providers ─────────────────────────────────────────────────────────────

final secureStorageProvider = Provider<SecureStorageService>(
  (_) => SecureStorageService(),
);

final dioProvider = Provider<Dio>((ref) {
  final storage = ref.read(secureStorageProvider);
  // Refresh-only Dio (no interceptor — prevents recursion)
  final refreshDio = Dio(BaseOptions(baseUrl: 'http://10.0.2.2:8000'));
  final interceptor = AuthInterceptor(storage, refreshDio);
  return createDioClient(interceptor);
});

final authApiProvider = Provider<AuthApi>(
  (ref) => AuthApi(ref.read(dioProvider)),
);

final authRepositoryProvider = Provider<AuthRepository>(
  (ref) => AuthRepository(
    api: ref.read(authApiProvider),
    storage: ref.read(secureStorageProvider),
    firebaseAuth: FirebaseAuth.instance,
    googleSignIn: GoogleSignIn(),
  ),
);

// ── Auth State Notifier ───────────────────────────────────────────────────

class AuthNotifier extends StateNotifier<AuthState> {
  late final AuthRepository _repo;

  AuthNotifier(AuthRepository repo) : super(const AuthLoading()) {
    _repo = repo;
    _restoreSession();
  }

  /// Testing-only constructor — does not trigger session restore.
  /// Subclass this in tests, then set [state] directly.
  @visibleForTesting
  AuthNotifier.forTesting() : super(const AuthUnauthenticated());


  Future<void> _restoreSession() async {
    final user = await _repo.restoreSession();
    state = user != null
        ? AuthAuthenticated(user)
        : const AuthUnauthenticated();
  }

  Future<void> signInWithGoogle() async {
    state = const AuthLoading();
    final result = await _repo.signInWithGoogle();
    _handleResult(result);
  }

  Future<void> signInWithPhoneToken(String firebaseToken) async {
    state = const AuthLoading();
    final result = await _repo.signInWithPhoneToken(firebaseToken);
    _handleResult(result);
  }

  Future<void> signOut() async {
    await _repo.signOut();
    state = const AuthUnauthenticated();
  }

  void _handleResult(ApiResult<UserModel> result) {
    state = switch (result) {
      ApiSuccess(:final data) => AuthAuthenticated(data),
      ApiError(:final message) => AuthError(message),
    };
  }
}

final authProvider =
    StateNotifierProvider<AuthNotifier, AuthState>(
  (ref) => AuthNotifier(ref.read(authRepositoryProvider)),
);
