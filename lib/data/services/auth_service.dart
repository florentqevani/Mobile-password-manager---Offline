import '../services/secure_storage_service.dart';
import '../../core/constants/app_constants.dart';

class AuthService {
  final SecureStorageService _storage;

  AuthService(this._storage);

  Future<bool> hasSetupPin() async {
    return _storage.containsKey(AppConstants.pinKey);
  }

  Future<void> setupPin(String pin) async {
    await _storage.write(AppConstants.pinKey, pin);
    await _storage.write(AppConstants.hasSetupKey, 'true');
  }

  Future<bool> verifyPin(String pin) async {
    final stored = await _storage.read(AppConstants.pinKey);
    if (stored == null) return false;
    return stored == pin;
  }

  Future<void> changePin(String newPin) async {
    await setupPin(newPin);
  }

  Future<void> resetVault() async {
    await _storage.deleteAll();
  }

  Future<bool> isBiometricsEnabled() async {
    final value = await _storage.read(AppConstants.biometricsEnabledKey);
    return value == 'true';
  }

  Future<void> setBiometrics(bool enabled) async {
    await _storage.write(AppConstants.biometricsEnabledKey, enabled.toString());
  }
}
