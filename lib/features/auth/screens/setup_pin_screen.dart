import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/constants/app_constants.dart';
import '../providers/auth_provider.dart';

class SetupPinScreen extends StatefulWidget {
  const SetupPinScreen({super.key});

  @override
  State<SetupPinScreen> createState() => _SetupPinScreenState();
}

class _SetupPinScreenState extends State<SetupPinScreen> {
  String _pin = '';
  String _confirmPin = '';
  bool _isConfirming = false;
  String _error = '';

  void _onDigitPressed(String digit) {
    HapticFeedback.lightImpact();
    if (_isConfirming) {
      if (_confirmPin.length >= AppConstants.pinLength) return;
      setState(() => _confirmPin += digit);
      if (_confirmPin.length == AppConstants.pinLength) {
        _confirmSetup();
      }
    } else {
      if (_pin.length >= AppConstants.pinLength) return;
      setState(() => _pin += digit);
      if (_pin.length == AppConstants.pinLength) {
        Future.delayed(const Duration(milliseconds: 300), () {
          if (mounted) setState(() => _isConfirming = true);
        });
      }
    }
  }

  void _onBackspace() {
    HapticFeedback.lightImpact();
    if (_isConfirming) {
      if (_confirmPin.isEmpty) return;
      setState(
        () => _confirmPin = _confirmPin.substring(0, _confirmPin.length - 1),
      );
    } else {
      if (_pin.isEmpty) return;
      setState(() => _pin = _pin.substring(0, _pin.length - 1));
    }
  }

  Future<void> _confirmSetup() async {
    if (_pin != _confirmPin) {
      setState(() {
        _error = 'PINs do not match. Try again.';
        _confirmPin = '';
        _isConfirming = false;
        _pin = '';
      });
      return;
    }

    final auth = context.read<AuthProvider>();
    await auth.setupPin(_pin);
  }

  @override
  Widget build(BuildContext context) {
    final currentPin = _isConfirming ? _confirmPin : _pin;

    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24),
          child: Column(
            children: [
              const Spacer(flex: 2),
              Container(
                width: 72,
                height: 72,
                decoration: BoxDecoration(
                  color: AppTheme.primary.withValues(alpha: 0.12),
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.shield_outlined,
                  size: 32,
                  color: Colors.white,
                ),
              ),
              const SizedBox(height: 24),
              Text(
                _isConfirming ? 'Confirm PIN' : 'Create a PIN',
                style: const TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.w700,
                  letterSpacing: -0.5,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                _isConfirming
                    ? 'Re-enter your PIN to confirm'
                    : 'This PIN will be used to unlock your vault',
                style: TextStyle(fontSize: 15, color: AppTheme.onSurface),
              ),
              const SizedBox(height: 36),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: List.generate(AppConstants.pinLength, (i) {
                  return AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    margin: const EdgeInsets.symmetric(horizontal: 10),
                    width: 16,
                    height: 16,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: i < currentPin.length
                          ? AppTheme.primary
                          : Colors.transparent,
                      border: Border.all(
                        color: i < currentPin.length
                            ? AppTheme.primary
                            : AppTheme.subtle,
                        width: 2,
                      ),
                    ),
                  );
                }),
              ),
              if (_error.isNotEmpty) ...[
                const SizedBox(height: 16),
                Text(
                  _error,
                  style: TextStyle(color: AppTheme.error, fontSize: 13),
                ),
              ],
              const Spacer(flex: 1),
              _buildNumPad(),
              const SizedBox(height: 32),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildNumPad() {
    return Column(
      children: [
        for (var row in [
          ['1', '2', '3'],
          ['4', '5', '6'],
          ['7', '8', '9'],
          ['', '0', 'back'],
        ])
          Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: row.map((key) {
                if (key.isEmpty) return const SizedBox(width: 72, height: 72);
                if (key == 'back') {
                  return _NumPadKey(
                    onTap: _onBackspace,
                    child: const Icon(Icons.backspace_outlined, size: 22),
                  );
                }
                return _NumPadKey(
                  onTap: () => _onDigitPressed(key),
                  child: Text(
                    key,
                    style: const TextStyle(
                      fontSize: 26,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                );
              }).toList(),
            ),
          ),
      ],
    );
  }
}

class _NumPadKey extends StatelessWidget {
  final VoidCallback onTap;
  final Widget child;

  const _NumPadKey({required this.onTap, required this.child});

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(36),
        child: SizedBox(width: 72, height: 72, child: Center(child: child)),
      ),
    );
  }
}
