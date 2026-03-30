import 'user_model.dart';

/// Auth state managed by [AuthNotifier].
sealed class AuthState {
  const AuthState();
}

/// Initial state — checking stored tokens / Firebase session.
final class AuthLoading extends AuthState {
  const AuthLoading();
}

/// User is fully authenticated with a valid JWT.
final class AuthAuthenticated extends AuthState {
  final UserModel user;
  const AuthAuthenticated(this.user);
}

/// User is not logged in.
final class AuthUnauthenticated extends AuthState {
  const AuthUnauthenticated();
}

/// An error occurred during sign-in or token refresh.
final class AuthError extends AuthState {
  final String message;
  const AuthError(this.message);
}
