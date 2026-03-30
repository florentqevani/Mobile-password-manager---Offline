# Security Model

> Threat model, encryption guarantees, and security audit checklist for the Vault app.

---

## Threat Model

### Assets Under Protection

| Asset | Sensitivity | Storage Location |
|-------|------------|-----------------|
| User PIN | High | Secure storage (OS-encrypted) |
| Passwords | Critical | Secure storage, JSON-serialized |
| Payment card data | Critical | Secure storage, JSON-serialized |
| Private notes | High | Secure storage, JSON-serialized |
| Biometric preference flag | Low | Secure storage |
| Settings (auto-lock, etc.) | Low | Secure storage |

### Threat Actors

| Threat | Risk Level | Mitigation |
|--------|-----------|-----------|
| **Physical device access** | High | PIN lock, auto-lock on background, biometric option |
| **Malware with storage access** | Medium | OS-level encryption via Keystore/Keychain |
| **Root/jailbreak** | Medium | EncryptedSharedPreferences / Keychain remain encrypted but root access increases attack surface |
| **Shoulder surfing** | Low | PIN dots (no digit display), password fields obscured by default |
| **Memory dump** | Low | Items held in memory only while app is in foreground; lock clears UI |

---

## Encryption Architecture

### Platform Encryption Backends

The app delegates all encryption to `flutter_secure_storage`, which uses platform-native secure storage:

#### Android
```
┌──────────────────────────────────┐
│       Android Keystore           │
│   (AES-256 GCM Master Key)      │
├──────────────────────────────────┤
│  EncryptedSharedPreferences      │
│  ┌────────────────────────────┐  │
│  │ vault_pin = "****"         │  │
│  │ vault_items = "{...}"      │  │
│  │ biometrics_enabled = "0"   │  │
│  └────────────────────────────┘  │
└──────────────────────────────────┘
```

- Master key generated on first write, stored in Android Keystore
- AES-256 GCM encryption for each value
- `encryptedSharedPreferences: true` enforced in `SecureStorageService`
- Keys are hardware-backed on devices with StrongBox/TEE

#### iOS
```
┌──────────────────────────────────┐
│      iOS Keychain Services       │
│   (Hardware Secure Enclave)      │
├──────────────────────────────────┤
│  kSecClass: kSecClassGenericPwd  │
│  ┌────────────────────────────┐  │
│  │ vault_pin = "****"         │  │
│  │ vault_items = "{...}"      │  │
│  └────────────────────────────┘  │
└──────────────────────────────────┘
```

- Hardware-backed when Secure Enclave is available (iPhone 5s+)
- Data protected with `kSecAttrAccessibleWhenUnlocked` by default
- Keychain items survive app reinstall unless explicitly deleted

---

## Authentication Security

### PIN Storage

The user's PIN is stored directly in secure storage under the key `vault_pin`. The OS-level encryption provides the confidentiality guarantee — no application-level hashing is applied.

**Trade-off analysis:**
| Approach | Advantage | Disadvantage |
|----------|-----------|-------------|
| ✅ Direct storage + OS encryption | Simple, no timing attacks, PIN recoverable for verification | Requires trust in OS encryption |
| Hashing (SHA-256/bcrypt) | Defense in depth | 4-digit PIN has only 10,000 combinations — trivially brutable regardless of hash |

Given a 4-digit PIN, application-level hashing provides negligible additional security. The primary defense is the OS encryption layer and device-level protections.

### PIN Verification Flow

```
User enters PIN
       │
       ▼
AuthService.verifyPin(input)
       │
       ├── Read stored PIN from SecureStorage
       │
       ├── Compare input == stored
       │
       ├── Match → AuthState.unlocked
       │
       └── No match → Shake animation, clear input
```

### Biometric Authentication

When enabled, `local_auth` is used to verify the user's identity via platform biometrics (fingerprint, Face ID, etc.). The biometric check gates access to the same PIN-based unlock — it does not bypass PIN storage.

```
local_auth.authenticate()
       │
       ├── Success → AuthProvider.unlockWithBiometrics()
       │                  └── Sets state to AuthState.unlocked
       │
       └── Failure → No state change, user can enter PIN manually
```

---

## Runtime Protections

### Auto-Lock

| Trigger | Mechanism |
|---------|-----------|
| App backgrounded | `WidgetsBindingObserver.didChangeAppLifecycleState(paused)` |
| Screen locked | Same lifecycle event |
| App switched | Same lifecycle event |

When `AppLifecycleState.paused` fires, `AuthProvider.lock()` is called immediately. On resume, the user must re-authenticate.

### UI Protections

| Area | Protection |
|------|-----------|
| PIN entry | Custom `NumPad` widget — dots only, no digit echo |
| Password fields | `obscureText: true` by default, toggle to reveal |
| Card numbers | Masked display (`•••• •••• •••• 1234`), tap to reveal |
| CVV | Always obscured in card list, visible only in edit form |

---

## Data Lifecycle

### Storage Keys

| Key | Content | Written By |
|-----|---------|-----------|
| `vault_pin` | 4-digit PIN string | `AuthService.setupPin()` |
| `vault_items` | JSON array of all items | `VaultRepository._persist()` |
| `biometrics_enabled` | `"true"` / `"false"` | `SettingsProvider` |
| `auto_lock_seconds` | Seconds string | `SettingsProvider` |
| `has_setup_pin` | `"true"` / `"false"` | `AuthService.setupPin()` |

### Vault Reset

`AuthProvider.resetVault()` calls:
1. `AuthService.resetVault()` → `SecureStorageService.deleteAll()`
2. Clears all storage keys
3. Transitions to `AuthState.needsSetup`

This is a destructive, irrecoverable operation confirmed via dialog.

---

## Known Limitations & Recommendations

### Current Limitations

| # | Limitation | Risk | Severity |
|---|-----------|------|---------|
| 1 | No clipboard auto-clear | Copied passwords persist in clipboard | Medium |
| 2 | No brute-force lockout | Unlimited PIN attempts | Medium |
| 3 | No PIN complexity enforcement | 4-digit PIN = 10,000 combinations | Low |
| 4 | Vault items in memory while unlocked | Accessible via memory dump on rooted device | Low |
| 5 | No screenshot prevention | Vault content visible in app switcher | Medium |
| 6 | No certificate pinning | N/A (offline app), but relevant if sync is added | N/A |

### Recommended Hardening (Future)

| # | Recommendation | Implementation |
|---|---------------|----------------|
| 1 | **Clipboard auto-clear** | Start a 30-second `Timer` after `Clipboard.setData()`, then call `Clipboard.setData(ClipboardData(text: ''))` |
| 2 | **Brute-force protection** | Track failed attempts in secure storage; wipe after 10 consecutive failures or enforce exponential backoff |
| 3 | **Screenshot prevention** | Android: `FLAG_SECURE` via `FlutterWindowInfoPlugin` or native channel. iOS: overlay a blur view in `applicationWillResignActive` |
| 4 | **Longer PIN / passphrase** | Allow 6–8 digit PIN or alphanumeric master password; increases keyspace significantly |
| 5 | **Secure memory** | Use `dart:ffi` to allocate and zero-fill sensitive buffers; avoid `String` for secrets (immutable, not clearable) |
| 6 | **Inactivity timer** | Lock after N seconds of no interaction (complement to background lock) |
| 7 | **Integrity check** | Hash the encrypted blob and verify on load to detect tampering |

---

## Security Audit Checklist

Use this checklist when reviewing the codebase for security compliance:

- [ ] All sensitive data stored via `SecureStorageService` (never `SharedPreferences`)
- [ ] No secrets logged to console (`debugPrint`, `print`)
- [ ] No secrets in error messages or exception details
- [ ] PIN comparison uses constant-time equality (currently uses `==` — acceptable for 4-digit PIN but consider `crypto.timingSafeEquals` for longer secrets)
- [ ] `WidgetsBindingObserver` registered and auto-lock verified
- [ ] Biometric authentication gated by user preference
- [ ] Reset vault clears all storage keys
- [ ] No hardcoded credentials or API keys in source
- [ ] Dependencies audited for known vulnerabilities (`flutter pub outdated`)
- [ ] Android `minSdkVersion` ≥ 23 (required for EncryptedSharedPreferences)
- [ ] iOS deployment target ≥ 12.0 (required for modern Keychain APIs)
