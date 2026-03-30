import 'package:flutter/material.dart';
import '../../../data/services/secure_storage_service.dart';
import '../../../core/constants/app_constants.dart';

class SettingsProvider extends ChangeNotifier {
  final SecureStorageService _storage;
  bool _biometricsEnabled = false;
  int _autoLockSeconds = AppConstants.defaultAutoLockSeconds;

  SettingsProvider(this._storage);

  bool get biometricsEnabled => _biometricsEnabled;
  int get autoLockSeconds => _autoLockSeconds;

  Future<void> load() async {
    final bio = await _storage.read(AppConstants.biometricsEnabledKey);
    _biometricsEnabled = bio == 'true';

    final lock = await _storage.read(AppConstants.autoLockKey);
    if (lock != null) {
      _autoLockSeconds =
          int.tryParse(lock) ?? AppConstants.defaultAutoLockSeconds;
    }
    notifyListeners();
  }

  Future<void> setBiometrics(bool enabled) async {
    _biometricsEnabled = enabled;
    await _storage.write(AppConstants.biometricsEnabledKey, enabled.toString());
    notifyListeners();
  }

  Future<void> setAutoLock(int seconds) async {
    _autoLockSeconds = seconds;
    await _storage.write(AppConstants.autoLockKey, seconds.toString());
    notifyListeners();
  }
}
