import 'package:flutter_test/flutter_test.dart';
import 'package:fintrack_app/features/auth/domain/auth_state.dart';
import 'package:fintrack_app/features/auth/domain/user_model.dart';

void main() {
  final mockUser = UserModel(
    id: 'uuid-001',
    authProvider: 'google',
    email: 'test@fintrack.app',
  );

  group('AuthState sealed classes', () {
    test('AuthLoading is correct type', () {
      const state = AuthLoading();
      expect(state, isA<AuthLoading>());
      expect(state, isA<AuthState>());
    });

    test('AuthAuthenticated holds user', () {
      final state = AuthAuthenticated(mockUser);
      expect(state.user.id, 'uuid-001');
      expect(state.user.email, 'test@fintrack.app');
    });

    test('AuthUnauthenticated is correct type', () {
      const state = AuthUnauthenticated();
      expect(state, isA<AuthUnauthenticated>());
    });

    test('AuthError holds message', () {
      const state = AuthError('Token expired');
      expect(state.message, 'Token expired');
    });

    test('pattern match covers all variants', () {
      final states = <AuthState>[
        const AuthLoading(),
        AuthAuthenticated(mockUser),
        const AuthUnauthenticated(),
        const AuthError('err'),
      ];

      for (final s in states) {
        final label = switch (s) {
          AuthLoading() => 'loading',
          AuthAuthenticated() => 'authenticated',
          AuthUnauthenticated() => 'unauthenticated',
          AuthError() => 'error',
        };
        expect(label, isNotEmpty);
      }
    });
  });
}
