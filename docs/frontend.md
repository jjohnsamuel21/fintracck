# FinTrack Flutter App — Technical Design Document
> Phase 0 — Foundation, Design System & Auth
> Last updated: 2026-03-30

---

## Overview

Flutter 3.41.6 (via FVM) + Dart 3.11.4 mobile app.
Architecture: Feature-first with Riverpod state management + GoRouter navigation.

**Key decisions:**
- Riverpod `StateNotifier` for auth state (4 sealed states: Loading, Authenticated, Unauthenticated, Error)
- GoRouter `redirect` handles auth guards — screens never need to check auth themselves
- Firebase handles identity (Google SSO + Phone OTP); backend issues FinTrack JWT
- Tokens stored in `flutter_secure_storage` (encrypted SharedPrefs on Android)
- No Material 3 defaults used — all components use FinTrack Design System tokens

---

## Directory Structure

```
fintrack_app/lib/
├── main.dart                         # Entry point: Firebase init, orientation lock, ProviderScope
├── app.dart                          # MaterialApp.router with FinTrack theme + GoRouter
│
├── core/
│   ├── constants/
│   │   ├── app_colors.dart           # All colour tokens (brand, semantic, neutral, dark)
│   │   ├── app_typography.dart       # Text style definitions (display, headline, body, label, kpi)
│   │   ├── app_spacing.dart          # 4-pt grid constants + border radii + screen padding
│   │   └── api_endpoints.dart        # All API URL path constants
│   ├── network/
│   │   ├── dio_client.dart           # Configured Dio instance (base URL, timeouts, interceptors)
│   │   ├── auth_interceptor.dart     # Attaches JWT to requests; handles 401 → token refresh → retry
│   │   └── api_response.dart         # ApiResult<T> sealed class (ApiSuccess / ApiError) + Dio error mapper
│   ├── storage/
│   │   └── secure_storage.dart       # flutter_secure_storage wrapper (access token, refresh token, PIN)
│   └── theme/
│       └── app_theme.dart            # ThemeData.light + ThemeData.dark using FinTrack design tokens
│
├── features/
│   └── auth/
│       ├── data/
│       │   ├── auth_api.dart         # Raw Dio calls: signInWithFirebaseToken, getMe, logout
│       │   └── auth_repository.dart  # Orchestrates: Firebase auth → token exchange → storage → user fetch
│       ├── domain/
│       │   ├── user_model.dart       # UserModel: fromJson, displayName computed property
│       │   └── auth_state.dart       # Sealed AuthState: Loading | Authenticated(user) | Unauthenticated | Error(msg)
│       └── presentation/
│           ├── providers/
│           │   └── auth_provider.dart  # secureStorageProvider, dioProvider, authRepositoryProvider, AuthNotifier, authProvider
│           ├── screens/
│           │   ├── splash_screen.dart       # SCREEN 01: animated logo, routes on auth state
│           │   ├── onboarding_screen.dart   # SCREEN 02: 3-slide PageView with dot indicators
│           │   ├── login_screen.dart        # SCREEN 03: Google SSO + phone number input + OTP button
│           │   ├── otp_screen.dart          # SCREEN 04: Pinput 6-digit OTP + countdown resend timer
│           │   └── pin_setup_screen.dart    # SCREEN 05: custom 6-digit numpad PIN + biometric option
│           └── widgets/
│               (Phase 1+)
│
├── shared/
│   └── widgets/
│       ├── ft_button.dart            # FTButton with 3 variants: primary, secondary, ghost; loading state
│       └── ft_text_field.dart        # FTTextField: labelled, error state, prefix icon, formatter support
│
└── navigation/
    └── app_router.dart               # GoRouter: 6 routes, redirect logic based on AuthState
```

---

## File Dependency Map

```
main.dart
  └── app.dart
        ├── core/theme/app_theme.dart
        └── navigation/app_router.dart
              ├── features/auth/presentation/providers/auth_provider.dart
              │     ├── core/storage/secure_storage.dart
              │     ├── core/network/dio_client.dart
              │     │     └── core/network/auth_interceptor.dart
              │     ├── features/auth/data/auth_api.dart
              │     │     └── core/network/api_response.dart
              │     │     └── core/constants/api_endpoints.dart
              │     └── features/auth/data/auth_repository.dart
              │           ├── features/auth/domain/user_model.dart
              │           └── features/auth/domain/auth_state.dart
              └── [screen files]
                    ├── shared/widgets/ft_button.dart
                    └── shared/widgets/ft_text_field.dart
                          └── core/constants/app_colors.dart
                          └── core/constants/app_typography.dart
                          └── core/constants/app_spacing.dart
```

---

## Auth Flow (Flutter side)

```
SplashScreen
  → reads authProvider (triggers _restoreSession)
  → if token in secure storage → GET /users/me → AuthAuthenticated → /home
  → if no token → AuthUnauthenticated → /onboarding → /login

LoginScreen (Google)
  → GoogleSignIn.signIn() → Firebase credential
  → FirebaseAuth.signInWithCredential()
  → user.getIdToken() → firebase_token
  → POST /api/v1/auth/google { firebase_token }
  → save access_token + refresh_token to SecureStorage
  → GET /users/me → UserModel
  → AuthAuthenticated → GoRouter redirects to /home

LoginScreen (Phone)
  → user enters +91 XXXXXXXXXX → navigates to /otp
  → OtpScreen: FirebaseAuth.verifyPhoneNumber (scaffolded, wired in Phase 1)
  → On OTP success: firebase_token → POST /api/v1/auth/phone/verify
  → Same flow as Google from there

AuthInterceptor (automatic token refresh)
  → On 401: reads refresh_token from SecureStorage
  → POST /api/v1/auth/refresh → new tokens
  → Saves new tokens, retries original request
  → On refresh failure: clears storage → triggers unauthenticated state
```

---

## Design System

### Colours (`app_colors.dart`)
| Token | Hex | Usage |
|---|---|---|
| `primary` | `#1A3C5E` | Buttons, nav active, header |
| `accent` | `#00D4AA` | Highlights, charts, loading ring |
| `income` | `#2ECC71` | Credit transactions, positive KPIs |
| `expense` | `#E74C3C` | Debit transactions, negative KPIs |
| `loan` | `#F39C12` | Loan-related UI |
| `investment` | `#9B59B6` | Investment-related UI |
| `background` | `#F8FAFC` | Screen scaffold background |
| `textPrimary` | `#1E293B` | Main text |
| `textSecondary` | `#64748B` | Subtitles, hints |

### Typography (`app_typography.dart`)
`displayLarge` (32/700) → `displayMedium` (26/700) → `headlineLarge/Medium/Small` → `bodyLarge/Medium/Small` → `labelLarge/Medium/Small` → `kpiLarge/Medium`

### Spacing (`app_spacing.dart`)
4pt base grid: `xs=4` `sm=8` `md=12` `lg=16` `xl=20` `xxl=24` `xxxl=32` `huge=48`

---

## Navigation Routes

| Path | Screen | Guard |
|---|---|---|
| `/` | SplashScreen | None |
| `/onboarding` | OnboardingScreen | Unauthenticated only |
| `/login` | LoginScreen | Unauthenticated only |
| `/otp` | OtpScreen | Unauthenticated only |
| `/pin-setup` | PinSetupScreen | Unauthenticated only |
| `/home` | HomeStub (Phase 1) | Authenticated only |

---

## Running Tests

```bash
cd fintrack_app
fvm flutter test --reporter expanded
# Expected: 23 passed
```

Tests cover:
- `UserModel.fromJson` — all fields, displayName fallbacks, defaults
- `AuthState` sealed variants — pattern matching, type checks
- `AppColors` — design token values
- `LoginScreen` widget — renders, validation error, no false positives

---

## Phase 0 Sign-off Checklist

- [x] Flutter scaffold (`fintrack_app`) with FVM 3.41.6
- [x] GoRouter with auth guards
- [x] Riverpod StateNotifier for auth state
- [x] FinTrack Design System (colours, typography, spacing)
- [x] Shared widgets: FTButton (3 variants), FTTextField
- [x] Firebase SDK integration (Auth + FCM ready)
- [x] Dio HTTP client with auth interceptor + token refresh
- [x] SecureStorage service (tokens + PIN)
- [x] Splash Screen (SCREEN 01) — animated logo, routes on auth state
- [x] Onboarding (SCREEN 02) — 3-slide PageView + dot indicators
- [x] Login Screen (SCREEN 03) — Google SSO + phone input
- [x] OTP Screen (SCREEN 04) — Pinput + countdown timer
- [x] PIN Setup Screen (SCREEN 05) — numpad + biometric option
- [x] 23 tests passing (unit + widget)
