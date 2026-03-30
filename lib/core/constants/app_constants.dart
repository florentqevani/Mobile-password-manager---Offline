class AppConstants {
  AppConstants._();

  // ── App Info ──
  static const String appName = 'Vault';
  static const String appTagline = 'Your secrets, secured.';

  // ── Storage Keys ──
  static const String pinKey = 'vault_pin';
  static const String itemsKey = 'vault_items';
  static const String biometricsEnabledKey = 'biometrics_enabled';
  static const String autoLockKey = 'auto_lock_seconds';
  static const String hasSetupKey = 'vault_has_setup';

  // ── Defaults ──
  static const int defaultAutoLockSeconds = 60;
  static const int pinLength = 4;

  // ── Vault Item Types ──
  static const String typePassword = 'password';
  static const String typeNote = 'note';
  static const String typeCard = 'card';
}
