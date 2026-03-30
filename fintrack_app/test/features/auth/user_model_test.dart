import 'package:flutter_test/flutter_test.dart';
import 'package:fintrack_app/features/auth/domain/user_model.dart';

void main() {
  group('UserModel', () {
    final validJson = {
      'id': 'uuid-123',
      'email': 'sam@fintrack.app',
      'phone': null,
      'full_name': 'Sam',
      'avatar_url': null,
      'auth_provider': 'google',
      'preferred_currency': 'INR',
      'timezone': 'Asia/Kolkata',
      'onboarding_complete': false,
      'biometric_enabled': false,
      'sms_parsing_enabled': true,
    };

    test('fromJson parses all fields correctly', () {
      final user = UserModel.fromJson(validJson);

      expect(user.id, 'uuid-123');
      expect(user.email, 'sam@fintrack.app');
      expect(user.phone, isNull);
      expect(user.fullName, 'Sam');
      expect(user.authProvider, 'google');
      expect(user.preferredCurrency, 'INR');
      expect(user.onboardingComplete, false);
    });

    test('displayName returns fullName when available', () {
      final user = UserModel.fromJson(validJson);
      expect(user.displayName, 'Sam');
    });

    test('displayName falls back to email when fullName is null', () {
      final user = UserModel.fromJson({...validJson, 'full_name': null});
      expect(user.displayName, 'sam@fintrack.app');
    });

    test('displayName falls back to phone when email and name are null', () {
      final user = UserModel.fromJson({
        ...validJson,
        'full_name': null,
        'email': null,
        'phone': '+919876543210',
      });
      expect(user.displayName, '+919876543210');
    });

    test('displayName returns "User" when all name fields are null', () {
      final user = UserModel.fromJson({
        ...validJson,
        'full_name': null,
        'email': null,
        'phone': null,
      });
      expect(user.displayName, 'User');
    });

    test('fromJson uses defaults for missing optional fields', () {
      final minimal = {
        'id': 'uuid-456',
        'auth_provider': 'phone',
      };
      final user = UserModel.fromJson(minimal);
      expect(user.preferredCurrency, 'INR');
      expect(user.timezone, 'Asia/Kolkata');
      expect(user.onboardingComplete, false);
    });
  });
}
