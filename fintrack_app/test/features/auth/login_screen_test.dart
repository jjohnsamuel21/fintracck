import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:fintrack_app/features/auth/presentation/screens/login_screen.dart';
import 'package:fintrack_app/features/auth/domain/auth_state.dart';
import 'package:fintrack_app/features/auth/presentation/providers/auth_provider.dart';

// ── Minimal stub notifier ─────────────────────────────────────────────────────
// Extends AuthNotifier but bypasses all constructor setup
class _StubNotifier extends AuthNotifier {
  _StubNotifier(AuthState s) : super.forTesting() {
    state = s;
  }

  @override
  Future<void> signInWithGoogle() async {}
  @override
  Future<void> signInWithPhoneToken(String _) async {}
}

GoRouter get _testRouter => GoRouter(
      initialLocation: '/login',
      routes: [
        GoRoute(path: '/login', builder: (_, __) => const LoginScreen()),
        GoRoute(path: '/home', builder: (_, __) => const Scaffold(body: Text('Home'))),
        GoRoute(path: '/otp', builder: (ctx, s) => const Scaffold(body: Text('OTP'))),
        GoRoute(path: '/onboarding', builder: (_, __) => const Scaffold(body: Text('Onboarding'))),
        GoRoute(path: '/pin-setup', builder: (_, __) => const Scaffold(body: Text('PIN'))),
      ],
    );

Widget buildApp(AuthState s) => ProviderScope(
      overrides: [
        authProvider.overrideWith((_) => _StubNotifier(s)),
      ],
      child: MaterialApp.router(routerConfig: _testRouter),
    );

void main() {
  group('LoginScreen widget tests', () {
    testWidgets('renders FinTrack headline', (tester) async {
      await tester.pumpWidget(buildApp(const AuthUnauthenticated()));
      await tester.pumpAndSettle(const Duration(seconds: 2));
      expect(find.text('FinTrack'), findsOneWidget);
    });

    testWidgets('renders "Welcome to" subheading', (tester) async {
      await tester.pumpWidget(buildApp(const AuthUnauthenticated()));
      await tester.pumpAndSettle(const Duration(seconds: 2));
      expect(find.text('Welcome to'), findsOneWidget);
    });

    testWidgets('renders Google sign-in button', (tester) async {
      await tester.pumpWidget(buildApp(const AuthUnauthenticated()));
      await tester.pumpAndSettle(const Duration(seconds: 2));
      expect(find.text('Continue with Google'), findsOneWidget);
    });

    testWidgets('renders Send OTP button', (tester) async {
      await tester.pumpWidget(buildApp(const AuthUnauthenticated()));
      await tester.pumpAndSettle(const Duration(seconds: 2));
      expect(find.text('Send OTP'), findsOneWidget);
    });

    testWidgets('shows validation error on invalid phone', (tester) async {
      await tester.pumpWidget(buildApp(const AuthUnauthenticated()));
      await tester.pumpAndSettle(const Duration(seconds: 2));

      await tester.enterText(find.byType(TextField).first, '12345');
      await tester.tap(find.text('Send OTP'));
      await tester.pumpAndSettle(const Duration(seconds: 2));

      expect(
        find.text('Enter a valid 10-digit Indian mobile number'),
        findsOneWidget,
      );
    });

    testWidgets('no validation error shown initially', (tester) async {
      await tester.pumpWidget(buildApp(const AuthUnauthenticated()));
      await tester.pumpAndSettle(const Duration(seconds: 2));

      expect(
        find.text('Enter a valid 10-digit Indian mobile number'),
        findsNothing,
      );
    });
  });
}
