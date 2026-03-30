import 'package:flutter/material.dart';
import '../../../data/services/auth_service.dart';
import '../../../data/services/secure_storage_service.dart';

enum AuthState { unknown, needsSetup, locked, unlocked }

class AuthProvider extends ChangeNotifier {
  final AuthService _authService;

  AuthState _state = AuthState.unknown;
  bool _biometricsEnabled = false;
  String _error = '';

  AuthProvider(this._authService, SecureStorageService storage);

  AuthState get state => _state;
  bool get biometricsEnabled => _biometricsEnabled;
  String get error => _error;

  Future<void> initialize() async {
    final hasPin = await _authService.hasSetupPin();
    _biometricsEnabled = await _authService.isBiometricsEnabled();
    _state = hasPin ? AuthState.locked : AuthState.needsSetup;
    notifyListeners();
  }

  Future<bool> setupPin(String pin) async {
    await _authService.setupPin(pin);
    _state = AuthState.unlocked;
    notifyListeners();
    return true;
  }

  Future<bool> unlock(String pin) async {
    final valid = await _authService.verifyPin(pin);
    if (valid) {
      _state = AuthState.unlocked;
      _error = '';
    } else {
      _error = 'Incorrect PIN. Try again.';
    }
    notifyListeners();
    return valid;
  }

  void lock() {
    _state = AuthState.locked;
    _error = '';
    notifyListeners();
  }

  Future<void> setBiometrics(bool enabled) async {
    await _authService.setBiometrics(enabled);
    _biometricsEnabled = enabled;
    notifyListeners();
  }

  Future<void> changePin(String newPin) async {
    await _authService.changePin(newPin);
    notifyListeners();
  }

  Future<void> resetVault() async {
    await _authService.resetVault();
    _state = AuthState.needsSetup;
    _error = '';
    notifyListeners();
  }

  void unlockWithBiometrics() {
    _state = AuthState.unlocked;
    _error = '';
    notifyListeners();
  }
}
