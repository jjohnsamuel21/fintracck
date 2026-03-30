/// FinTrack User — domain model.
/// Mirrors the UserResponse schema from the backend.
class UserModel {
  final String id;
  final String? email;
  final String? phone;
  final String? fullName;
  final String? avatarUrl;
  final String authProvider;
  final String preferredCurrency;
  final String timezone;
  final bool onboardingComplete;
  final bool biometricEnabled;
  final bool smsParsing;

  const UserModel({
    required this.id,
    this.email,
    this.phone,
    this.fullName,
    this.avatarUrl,
    required this.authProvider,
    this.preferredCurrency = 'INR',
    this.timezone = 'Asia/Kolkata',
    this.onboardingComplete = false,
    this.biometricEnabled = false,
    this.smsParsing = true,
  });

  factory UserModel.fromJson(Map<String, dynamic> json) => UserModel(
        id: json['id'] as String,
        email: json['email'] as String?,
        phone: json['phone'] as String?,
        fullName: json['full_name'] as String?,
        avatarUrl: json['avatar_url'] as String?,
        authProvider: json['auth_provider'] as String,
        preferredCurrency:
            json['preferred_currency'] as String? ?? 'INR',
        timezone: json['timezone'] as String? ?? 'Asia/Kolkata',
        onboardingComplete:
            json['onboarding_complete'] as bool? ?? false,
        biometricEnabled:
            json['biometric_enabled'] as bool? ?? false,
        smsParsing:
            json['sms_parsing_enabled'] as bool? ?? true,
      );

  String get displayName => fullName ?? email ?? phone ?? 'User';
}
