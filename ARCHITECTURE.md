# Architecture Guide

> Technical reference for the Vault app's layered architecture, design decisions, and internal contracts.

---

## Layered Architecture

The codebase follows a **3-layer feature-sliced architecture**. Each layer enforces a strict dependency rule: layers may only depend on layers beneath them.

```
┌─────────────────────────────────────────────────┐
│              FEATURES (Presentation)            │
│  auth / home / passwords / notes / cards / settings │
│  ┌──────────┐ ┌──────────┐                      │
│  │ Screens  │ │ Providers│  (ChangeNotifier)     │
│  └──────────┘ └────┬─────┘                      │
│                    │                             │
├────────────────────┼────────────────────────────┤
│              DATA (Domain + Persistence)        │
│  ┌──────────┐ ┌────▼─────┐ ┌──────────────┐    │
│  │  Models  │ │Repository│ │   Services   │    │
│  └──────────┘ └────┬─────┘ └──────┬───────┘    │
│                    │              │             │
├────────────────────┼──────────────┼─────────────┤
│              CORE (Shared Infrastructure)       │
│  ┌──────────┐ ┌────▼─────┐ ┌──────▼───────┐    │
│  │  Theme   │ │Constants │ │   Widgets    │    │
│  └──────────┘ └──────────┘ └──────────────┘    │
└─────────────────────────────────────────────────┘
```

### Layer Responsibilities

| Layer | Path | Purpose | May Import |
|-------|------|---------|-----------|
| **Core** | `lib/core/` | Theme, constants, reusable widgets | Flutter SDK only |
| **Data** | `lib/data/` | Models, services, repositories | Core |
| **Features** | `lib/features/` | Screens, providers, feature-specific widgets | Core, Data |

---

## Dependency Injection

All services and providers are constructed in `main.dart` and distributed via the `MultiProvider` widget tree. No service locator or code generation is used — DI is constructor-based and explicit.

```dart
main()
├── SecureStorageService()              // Created first — no deps
├── AuthService(storage)               // Depends on storage
├── VaultRepository(storage)           // Depends on storage
│
└── MultiProvider
    ├── AuthProvider(authService, storage)
    ├── Provider<VaultRepository>.value(repository)
    ├── PasswordsProvider(repository)
    ├── NotesProvider(repository)
    ├── CardsProvider(repository)
    └── SettingsProvider(storage)
```

**Design rationale:** Constructor DI keeps the dependency graph explicit and testable. Any service can be replaced with a mock by providing a different instance at the root.

---

## Data Model

### VaultItem — Universal Domain Object

All vault entries (passwords, notes, cards) share a single model: `VaultItem`. Type-specific data is stored in `Map<String, String> fields` and accessed via typed getters.

```dart
class VaultItem {
  final String id;              // UUID v4
  final VaultItemType type;     // password | note | card
  final String title;
  final Map<String, String> fields;
  final DateTime createdAt;
  final DateTime updatedAt;
  final bool isFavorite;
}
```

**Why a single model?** This allows `VaultRepository` to handle all item types with one codepath. The type-specific providers (`PasswordsProvider`, `NotesProvider`, `CardsProvider`) filter by `VaultItemType` and expose typed APIs.

### Field Maps by Type

| Type | Field Keys |
|------|-----------|
| `password` | `website`, `username`, `password`, `notes` |
| `note` | `content` |
| `card` | `cardNumber`, `holderName`, `expiryDate`, `cvv`, `notes` |

---

## Repository Pattern

`VaultRepository` provides an **in-memory cache** over `SecureStorageService`. All reads hit the cache; all writes update the cache then persist.

```
                    loadAll()
SecureStorage ──────────────▶ In-Memory Cache
                                  │
                    addItem()     │
                    updateItem()  │ Cache updated first,
                    deleteItem()  │ then persisted
                                  │
                    _persist()    │
In-Memory Cache ──────────────▶ SecureStorage
```

### Persistence Format

Items are serialized as a JSON array string via `VaultItem.encodeList()` and stored under a single key (`vault_items`). This keeps the storage API simple and atomic — there are no partial writes.

---

## State Management Contracts

Each feature provider follows this contract:

```dart
class XxxProvider extends ChangeNotifier {
  final VaultRepository _repo;

  List<VaultItem> get items;          // Read — filtered by type

  Future<void> add({...});            // Create
  Future<void> update(item, {...});   // Update
  Future<void> delete(String id);     // Delete
  Future<void> toggleFavorite(id);    // Toggle

  // All write methods call notifyListeners() after repo operation
}
```

**Invariants:**
- Every write method is `async` and `await`s the repository call before notifying listeners.
- `items` getter always returns a fresh filtered view from the repository cache.
- Providers never hold their own item cache — they delegate entirely to `VaultRepository`.

---

## Authentication Flow

The `AuthProvider` implements a finite state machine:

```
┌───────────┐    hasPin?     ┌──────────┐  correct PIN  ┌────────────┐
│  unknown  │───────yes────▶│  locked  │──────────────▶│  unlocked  │
│           │               │          │               │            │
│           │               │          │◀──────────────│            │
│           │               │          │  app paused   │            │
└─────┬─────┘               └──────────┘               └────────────┘
      │
      │ no PIN
      ▼
┌───────────┐  PIN created  ┌────────────┐
│needsSetup │──────────────▶│  unlocked  │
└───────────┘               └────────────┘
```

The `_AuthGate` widget in `app.dart` observes `AuthProvider.state` and renders the appropriate screen via `AnimatedSwitcher`. It also implements `WidgetsBindingObserver` to call `lock()` when `AppLifecycleState.paused` is detected.

---

## Security Architecture

### Storage Encryption

| Platform | Backend | Encryption |
|----------|---------|-----------|
| Android | EncryptedSharedPreferences | AES-256 GCM with master key in Android Keystore |
| iOS | Keychain Services | Hardware-backed secure enclave when available |
| Linux | libsecret | Depends on system keyring |
| Windows | Windows Credential Manager | DPAPI |
| macOS | Keychain Services | Same as iOS |

### Sensitive Data Handling

- **PIN storage:** Stored directly in secure storage (OS-encrypted at rest)
- **Vault items:** Serialized as JSON, stored as a single encrypted string
- **Clipboard:** Copied values remain in system clipboard — a future iteration should implement auto-clear after 30 seconds
- **Memory:** Vault items are held in `_cache` in `VaultRepository`; no additional memory protection is applied

### Auto-Lock Behavior

The app registers a `WidgetsBindingObserver` on the `_AuthGate` widget. When `didChangeAppLifecycleState` receives `AppLifecycleState.paused`, it immediately transitions to `AuthState.locked`. This covers:
- Home button press
- App switcher
- Screen lock
- Incoming call overlay

---

## Navigation Architecture

The app uses **imperative navigation** (Navigator 1.0):

```
AuthGate (AnimatedSwitcher)
├── SetupPinScreen          (AuthState.needsSetup)
├── LockScreen              (AuthState.locked)
└── HomeScreen              (AuthState.unlocked)
    └── IndexedStack
        ├── [0] DashboardView
        ├── [1] PasswordsScreen
        │       ├── → AddEditPasswordScreen  (push)
        │       └── → PasswordDetailSheet    (showModalBottomSheet)
        ├── [2] NotesScreen
        │       └── → AddEditNoteScreen      (push)
        └── [3] CardsScreen
                └── → AddEditCardScreen      (push)

SettingsScreen ← pushed from Dashboard AppBar
```

`IndexedStack` is used for the bottom tab bar to preserve scroll position and state across tab switches.

---

## Theme System

`AppTheme` provides a complete Material 3 dark theme with a navy/cyan color palette. All colors are exposed as static getters for direct use in custom widgets.

### Color Palette

| Token | Hex | Usage |
|-------|-----|-------|
| `background` | `#0F1923` | Scaffold background |
| `surface` | `#1A2733` | AppBar, bottom nav, dialogs |
| `card` | `#1E2D3D` | Cards, list tiles, input fills |
| `primary` | `#00BCD4` | Primary actions, FAB, active states |
| `error` | `#EF5350` | Destructive actions, validation errors |
| `onBackground` | `#ECEFF1` | Primary text |
| `onSurface` | `#B0BEC5` | Secondary text |
| `subtle` | `#546E7A` | Hint text, inactive icons |
| `divider` | `#263238` | Separators, borders |

### Component Customization

The theme configures all Material components consistently:
- `CardTheme` — 16px radius, zero elevation
- `InputDecorationTheme` — filled with surface color, 12px radius
- `ElevatedButtonTheme` — full-width, 14px radius, 52px height
- `BottomNavigationBarTheme` — fixed type, no elevation
- `DialogTheme` — 20px radius, surface background

---

## Key Design Decisions

| Decision | Rationale |
|----------|-----------|
| Single `VaultItem` model for all types | Reduces model proliferation; repository and serialization stay simple |
| `Map<String, String>` for fields | Flexible schema without needing separate models per type |
| Provider over Riverpod/Bloc | Simpler API, sufficient for this scope, no code generation |
| No backend/API | Offline-only by design — all data on-device |
| Single storage key for all items | Atomic reads/writes; no partial corruption risk |
| Constructor DI over service locator | Explicit dependency graph, easier to test and reason about |
| `IndexedStack` for tabs | Preserves state across tab switches without rebuild |
| Imperative nav over GoRouter | Simpler for this navigation depth; no deep linking needed |

---

## Extension Points

For future development, the architecture supports:

| Extension | Where to Add |
|-----------|-------------|
| **New vault item type** | Add enum value to `VaultItemType`, create new feature folder, new provider |
| **Biometric unlock** | Wire `local_auth` in `LockScreen` using existing `AuthProvider.unlockWithBiometrics()` |
| **Cloud sync** | Add a `SyncService` in `data/services/`, call from `VaultRepository` after `_persist()` |
| **Export/Import** | Add methods to `VaultRepository` that serialize/deserialize the full cache |
| **Password strength meter** | Add a utility in `core/` and widget in the password form |
| **Clipboard auto-clear** | Add a `Timer` after clipboard write that clears after N seconds |
| **Dark/Light theme toggle** | Add a second theme in `AppTheme`, toggle via `SettingsProvider` |
