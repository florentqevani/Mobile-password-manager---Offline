# Vault — Secure Mobile Vault

> A production-grade Flutter application for securely storing passwords, notes, and credit cards on-device.  
> All data is encrypted at the OS level via Keychain (iOS) and EncryptedSharedPreferences (Android).

---

## Table of Contents

- [Overview](#overview)
- [Features](#features)
- [Tech Stack](#tech-stack)
- [Project Structure](#project-structure)
- [Getting Started](#getting-started)
- [Configuration](#configuration)
- [State Management](#state-management)
- [Data Flow](#data-flow)
- [Testing](#testing)
- [Build & Release](#build--release)
- [Contributing](#contributing)
- [License](#license)

---

## Overview

Vault is a mobile-first, offline-only password manager built with Flutter. It stores all sensitive data in OS-level encrypted storage and protects access with a 4-digit PIN lock screen. The app auto-locks when sent to the background, ensuring zero-exposure surface.

**Target platforms:** Android, iOS  
**Min SDK:** Flutter 3.11+ / Dart 3.11+

---

## Features

### Security
| Feature | Description |
|---------|-------------|
| **PIN Lock** | 4-digit PIN with animated dot indicators and shake-on-error |
| **PIN Setup** | Two-phase create-and-confirm flow |
| **Auto-Lock** | Locks immediately when the app enters the background (`AppLifecycleState.paused`) |
| **Configurable Timer** | Auto-lock delay: Immediate / 30s / 1 min / 5 min / 15 min |
| **Biometric Ready** | `local_auth` integrated — toggle via Settings |
| **Encrypted Storage** | `flutter_secure_storage` (AES-256 on Android, Keychain on iOS) |
| **Vault Reset** | Full wipe with confirmation dialog |

### Passwords
| Feature | Description |
|---------|-------------|
| **CRUD** | Add, edit, delete password entries |
| **Fields** | Title, website, username/email, password, notes |
| **Generator** | Cryptographically secure 20-character password generation (`Random.secure()`) |
| **Search** | Live filter by title, username, or website |
| **Reveal/Hide** | Toggle password visibility in detail view |
| **Copy** | One-tap copy of username or password to clipboard |
| **Favorites** | Star/unstar from detail bottom sheet |

### Secure Notes
| Feature | Description |
|---------|-------------|
| **CRUD** | Add, edit, delete encrypted notes |
| **Preview** | 80-character truncated preview in list tiles |
| **Search** | Filter by title or content |
| **Delete Confirmation** | Alert dialog before destructive action |

### Credit Cards
| Feature | Description |
|---------|-------------|
| **CRUD** | Add, edit, delete card entries |
| **Realistic Card UI** | Gradient cards with contactless icon, holder name, and expiry |
| **Masked Display** | Only last 4 digits visible by default — tap to reveal |
| **Input Formatters** | Auto-spacing for card numbers (`#### #### #### ####`) and expiry (`MM/YY`) |
| **Long-Press Options** | Copy number, favorite, edit, delete via bottom sheet |
| **Color Coding** | 4 deterministic gradient schemes based on card title |

### Dashboard
| Feature | Description |
|---------|-------------|
| **Stats Row** | Total items, passwords count, favorites count |
| **Category Grid** | Visual cards for Passwords, Notes, Cards, Favorites with live counts |
| **Recent Items** | Last 5 modified items across all types |

### Settings
| Feature | Description |
|---------|-------------|
| **Change PIN** | Dialog with 4-digit input |
| **Biometric Toggle** | Enable/disable fingerprint or face unlock |
| **Auto-Lock Timer** | Configurable lock delay |
| **Lock Now** | Immediate lock and return to PIN screen |
| **Reset Vault** | Permanent data wipe with confirmation |
| **Version Info** | App version and encryption info display |

---

## Tech Stack

| Layer | Technology |
|-------|-----------|
| **Framework** | Flutter 3.11+ (Material 3, Dart 3.11+) |
| **State Management** | [Provider](https://pub.dev/packages/provider) 6.x — ChangeNotifier-based |
| **Encrypted Storage** | [flutter_secure_storage](https://pub.dev/packages/flutter_secure_storage) 9.x |
| **Biometrics** | [local_auth](https://pub.dev/packages/local_auth) 2.x |
| **UUID Generation** | [uuid](https://pub.dev/packages/uuid) 4.x |
| **Internationalization** | [intl](https://pub.dev/packages/intl) 0.20.x |
| **Linting** | flutter_lints 6.x |

---

## Project Structure

```
lib/
├── main.dart                          # Entry point — Provider DI tree
├── app.dart                           # MaterialApp + AuthGate lifecycle observer
│
├── core/                              # Shared infrastructure
│   ├── constants/
│   │   └── app_constants.dart         # Storage keys, defaults, type strings
│   ├── theme/
│   │   └── app_theme.dart             # Dark theme, color palette, component styles
│   └── widgets/
│       ├── vault_text_field.dart       # Reusable form input
│       └── empty_state.dart           # Empty list placeholder
│
├── data/                              # Data layer
│   ├── models/
│   │   └── vault_item.dart            # Domain model + VaultItemType enum
│   ├── services/
│   │   ├── secure_storage_service.dart # Encrypted storage wrapper
│   │   └── auth_service.dart          # PIN + biometrics logic
│   └── repositories/
│       └── vault_repository.dart      # CRUD + search + caching
│
└── features/                          # Feature modules
    ├── auth/
    │   ├── providers/auth_provider.dart
    │   └── screens/
    │       ├── lock_screen.dart
    │       └── setup_pin_screen.dart
    ├── home/
    │   └── screens/home_screen.dart
    ├── passwords/
    │   ├── providers/passwords_provider.dart
    │   └── screens/
    │       ├── passwords_screen.dart
    │       └── add_edit_password_screen.dart
    ├── notes/
    │   ├── providers/notes_provider.dart
    │   └── screens/
    │       ├── notes_screen.dart
    │       └── add_edit_note_screen.dart
    ├── cards/
    │   ├── providers/cards_provider.dart
    │   └── screens/
    │       ├── cards_screen.dart
    │       └── add_edit_card_screen.dart
    └── settings/
        ├── providers/settings_provider.dart
        └── screens/settings_screen.dart
```

---

## Getting Started

### Prerequisites

- Flutter SDK `>=3.11.1`
- Dart SDK `>=3.11.1`
- Android Studio or Xcode (for device/emulator)

### Install & Run

```bash
# Clone the project
git clone <repository-url>
cd vault_fluter

# Install dependencies
flutter pub get

# Run on connected device or emulator
flutter run

# Run static analysis
flutter analyze

# Run tests
flutter test
```

### Android-Specific Setup

The app uses `EncryptedSharedPreferences` on Android. No additional configuration is required. The `AndroidOptions(encryptedSharedPreferences: true)` flag is set in `SecureStorageService`.

### iOS-Specific Setup

Keychain is used automatically on iOS. For biometric authentication, ensure the following key exists in `ios/Runner/Info.plist`:

```xml
<key>NSFaceIDUsageDescription</key>
<string>Authenticate to unlock your vault</string>
```

---

## Configuration

All configuration constants are centralized in `lib/core/constants/app_constants.dart`:

| Constant | Value | Description |
|----------|-------|-------------|
| `pinLength` | `4` | Number of digits in the PIN |
| `defaultAutoLockSeconds` | `60` | Default auto-lock timer (seconds) |
| `appName` | `'Vault'` | Display name |

Storage keys (`pinKey`, `itemsKey`, etc.) are also defined here to prevent key duplication across services.

---

## State Management

The app uses **Provider** with `ChangeNotifier` for reactive state management.

### Provider Tree (defined in `main.dart`)

```
MultiProvider
├── ChangeNotifierProvider<AuthProvider>      ← Auth state machine
├── Provider<VaultRepository>                 ← Shared data repository
├── ChangeNotifierProvider<PasswordsProvider> ← Passwords CRUD
├── ChangeNotifierProvider<NotesProvider>     ← Notes CRUD
├── ChangeNotifierProvider<CardsProvider>     ← Cards CRUD
└── ChangeNotifierProvider<SettingsProvider>  ← Settings persistence
```

### Auth State Machine

```
AuthState.unknown
    │
    ├──[has PIN]──→ AuthState.locked ──[correct PIN]──→ AuthState.unlocked
    │                   ↑                                     │
    │                   └──────[app backgrounded]─────────────┘
    │
    └──[no PIN]──→ AuthState.needsSetup ──[PIN created]──→ AuthState.unlocked
```

---

## Data Flow

```
┌──────────────┐     ┌──────────────┐     ┌─────────────────────┐
│   UI Layer   │────▶│   Provider   │────▶│   VaultRepository   │
│  (Screens)   │◀────│ (ChangeNotif)│◀────│  (In-Memory Cache)  │
└──────────────┘     └──────────────┘     └──────────┬──────────┘
                                                     │
                                          ┌──────────▼──────────┐
                                          │ SecureStorageService │
                                          │  (flutter_secure_   │
                                          │      storage)       │
                                          └──────────┬──────────┘
                                                     │
                                          ┌──────────▼──────────┐
                                          │   OS Encryption     │
                                          │  Keychain / AES-256 │
                                          └─────────────────────┘
```

1. **Screens** call Provider methods (add, update, delete)
2. **Provider** delegates to `VaultRepository`
3. **Repository** updates in-memory cache and persists via `SecureStorageService`
4. **SecureStorageService** writes to OS-level encrypted storage
5. **Provider** calls `notifyListeners()` → UI rebuilds

---

## Testing

```bash
# Run all tests
flutter test

# Run with coverage
flutter test --coverage

# Analyze code
flutter analyze
```

---

## Build & Release

```bash
# Android APK
flutter build apk --release

# Android App Bundle (Play Store)
flutter build appbundle --release

# iOS
flutter build ios --release
```

### Release Checklist

- [ ] Run `flutter analyze` — zero issues
- [ ] Run `flutter test` — all green
- [ ] Verify PIN lock/unlock flow on physical device
- [ ] Verify auto-lock on app background
- [ ] Test biometric authentication (requires physical device)
- [ ] Verify encrypted storage persists across app restarts
- [ ] Set proper signing keys for Android/iOS

---

## Contributing

1. Fork the repository
2. Create a feature branch (`git checkout -b feature/my-feature`)
3. Commit changes (`git commit -m 'Add my feature'`)
4. Push to the branch (`git push origin feature/my-feature`)
5. Open a Pull Request

### Code Style

- Follow `analysis_options.yaml` rules
- Run `flutter analyze` and `flutter format` before committing
- New features go under `lib/features/<name>/`
- Providers extend `ChangeNotifier`

---

## License

This project is private and not published to pub.dev.
