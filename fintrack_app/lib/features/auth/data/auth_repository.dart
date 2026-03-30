import 'package:firebase_auth/firebase_auth.dart';
import 'package:google_sign_in/google_sign_in.dart';
import '../../../core/network/api_response.dart';
import '../../../core/storage/secure_storage.dart';
import '../domain/user_model.dart';
import 'auth_api.dart';

/// Orchestrates Firebase auth + FinTrack JWT exchange + token storage.
class AuthRepository {
  final AuthApi _api;
  final SecureStorageService _storage;
  final FirebaseAuth _firebaseAuth;
  final GoogleSignIn _googleSignIn;

  AuthRepository({
    required AuthApi api,
    required SecureStorageService storage,
    FirebaseAuth? firebaseAuth,
    GoogleSignIn? googleSignIn,
  })  : _api = api,
        _storage = storage,
        _firebaseAuth = firebaseAuth ?? FirebaseAuth.instance,
        _googleSignIn = googleSignIn ?? GoogleSignIn();

  /// Sign in via Google → get Firebase token → exchange for FinTrack JWT.
  Future<ApiResult<UserModel>> signInWithGoogle() async {
    try {
      final googleUser = await _googleSignIn.signIn();
      if (googleUser == null) {
        return const ApiError('Sign-in cancelled');
      }

      final googleAuth = await googleUser.authentication;
      final credential = GoogleAuthProvider.credential(
        accessToken: googleAuth.accessToken,
        idToken: googleAuth.idToken,
      );

      final userCredential =
          await _firebaseAuth.signInWithCredential(credential);
      final firebaseToken =
          await userCredential.user?.getIdToken();

      if (firebaseToken == null) {
        return const ApiError('Failed to get Firebase token');
      }

      return _exchangeAndStore(
          firebaseToken: firebaseToken, isPhone: false);
    } on FirebaseAuthException catch (e) {
      return ApiError(e.message ?? 'Firebase sign-in failed');
    } catch (e) {
      return ApiError(e.toString());
    }
  }

  /// Called after Firebase phone OTP verification succeeds on the client.
  Future<ApiResult<UserModel>> signInWithPhoneToken(
      String firebaseToken) async {
    return _exchangeAndStore(firebaseToken: firebaseToken, isPhone: true);
  }

  /// Fetch current user profile (requires stored access token).
  Future<ApiResult<UserModel>> getCurrentUser() => _api.getMe();

  /// Restore session from stored tokens. Returns null if no tokens exist.
  Future<UserModel?> restoreSession() async {
    final accessToken = await _storage.getAccessToken();
    if (accessToken == null) return null;

    final result = await _api.getMe();
    return switch (result) {
      ApiSuccess(:final data) => data,
      ApiError() => null,
    };
  }

  Future<void> signOut() async {
    final refreshToken = await _storage.getRefreshToken();
    if (refreshToken != null) {
      await _api.logout(refreshToken: refreshToken);
    }
    await _googleSignIn.signOut();
    await _firebaseAuth.signOut();
    await _storage.clearAll();
  }

  // ── Internal ─────────────────────────────────────────────
  Future<ApiResult<UserModel>> _exchangeAndStore({
    required String firebaseToken,
    required bool isPhone,
  }) async {
    final tokenResult = await _api.signInWithFirebaseToken(
      firebaseToken: firebaseToken,
      isPhone: isPhone,
    );

    return switch (tokenResult) {
      ApiError(:final message, :final statusCode) =>
        ApiError(message, statusCode: statusCode),
      ApiSuccess(:final data) => _storeTokensAndFetchUser(data),
    };
  }

  Future<ApiResult<UserModel>> _storeTokensAndFetchUser(
      Map<String, String> tokens) async {
    await _storage.saveAccessToken(tokens['access_token']!);
    await _storage.saveRefreshToken(tokens['refresh_token']!);
    return _api.getMe();
  }
}
