import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/constants/app_constants.dart';
import '../../auth/providers/auth_provider.dart';
import '../providers/settings_provider.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final settings = context.watch<SettingsProvider>();
    final auth = context.read<AuthProvider>();

    return Scaffold(
      appBar: AppBar(title: const Text('Settings')),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          // Security section
          _SectionHeader(title: 'Security'),
          const SizedBox(height: 8),
          _SettingsCard(
            children: [
              _SettingsTile(
                icon: Icons.pin_rounded,
                title: 'Change PIN',
                subtitle: 'Update your vault PIN',
                onTap: () => _showChangePinDialog(context, auth),
              ),
              const Divider(height: 1),
              _ToggleTile(
                icon: Icons.fingerprint_rounded,
                title: 'Biometric Unlock',
                subtitle: 'Use fingerprint or face to unlock',
                value: settings.biometricsEnabled,
                onChanged: (v) => settings.setBiometrics(v),
              ),
              const Divider(height: 1),
              _SettingsTile(
                icon: Icons.timer_outlined,
                title: 'Auto-Lock',
                subtitle: _autoLockLabel(settings.autoLockSeconds),
                onTap: () => _showAutoLockPicker(context, settings),
              ),
            ],
          ),
          const SizedBox(height: 24),
          // About section
          _SectionHeader(title: 'About'),
          const SizedBox(height: 8),
          _SettingsCard(
            children: [
              _SettingsTile(
                icon: Icons.info_outline_rounded,
                title: 'Version',
                subtitle: '1.0.0',
              ),
              const Divider(height: 1),
              _SettingsTile(
                icon: Icons.shield_outlined,
                title: 'Security',
                subtitle: 'AES-256 encrypted storage',
              ),
            ],
          ),
          const SizedBox(height: 24),
          // Danger zone
          _SectionHeader(title: 'Danger Zone'),
          const SizedBox(height: 8),
          _SettingsCard(
            children: [
              _SettingsTile(
                icon: Icons.lock_outline_rounded,
                title: 'Lock Vault Now',
                subtitle: 'Lock and return to PIN screen',
                onTap: () {
                  auth.lock();
                  Navigator.of(context).popUntil((route) => route.isFirst);
                },
              ),
              const Divider(height: 1),
              _SettingsTile(
                icon: Icons.delete_forever_rounded,
                iconColor: AppTheme.error,
                title: 'Reset Vault',
                subtitle: 'Delete all data and start fresh',
                titleColor: AppTheme.error,
                onTap: () => _showResetDialog(context, auth),
              ),
            ],
          ),
        ],
      ),
    );
  }

  String _autoLockLabel(int seconds) {
    if (seconds <= 0) return 'Disabled';
    if (seconds < 60) return '${seconds}s';
    return '${seconds ~/ 60} min';
  }

  void _showAutoLockPicker(BuildContext context, SettingsProvider settings) {
    final options = [
      (label: 'Immediately', value: 0),
      (label: '30 seconds', value: 30),
      (label: '1 minute', value: 60),
      (label: '5 minutes', value: 300),
      (label: '15 minutes', value: 900),
    ];

    showModalBottomSheet(
      context: context,
      backgroundColor: AppTheme.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Padding(
                padding: EdgeInsets.symmetric(horizontal: 20, vertical: 8),
                child: Text(
                  'Auto-Lock Timer',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
                ),
              ),
              ...options.map(
                (o) => ListTile(
                  title: Text(o.label),
                  trailing: settings.autoLockSeconds == o.value
                      ? Icon(Icons.check_rounded, color: AppTheme.primary)
                      : null,
                  onTap: () {
                    settings.setAutoLock(o.value);
                    Navigator.pop(ctx);
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _showChangePinDialog(BuildContext context, AuthProvider auth) {
    final controller = TextEditingController();
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Change PIN'),
        content: TextField(
          controller: controller,
          keyboardType: TextInputType.number,
          maxLength: AppConstants.pinLength,
          obscureText: true,
          decoration: const InputDecoration(hintText: 'Enter new 4-digit PIN'),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              if (controller.text.length == AppConstants.pinLength) {
                auth.changePin(controller.text);
                Navigator.pop(ctx);
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('PIN changed successfully')),
                );
              }
            },
            child: const Text('Update'),
          ),
        ],
      ),
    );
  }

  void _showResetDialog(BuildContext context, AuthProvider auth) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Reset Vault?'),
        content: const Text(
          'This will permanently delete all your saved passwords, notes, and cards. This action cannot be undone.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              auth.resetVault();
              Navigator.pop(ctx);
              Navigator.of(context).popUntil((route) => route.isFirst);
            },
            child: Text('Reset', style: TextStyle(color: AppTheme.error)),
          ),
        ],
      ),
    );
  }
}

class _SectionHeader extends StatelessWidget {
  final String title;
  const _SectionHeader({required this.title});

  @override
  Widget build(BuildContext context) {
    return Text(
      title.toUpperCase(),
      style: TextStyle(
        fontSize: 12,
        fontWeight: FontWeight.w600,
        color: AppTheme.onSurface,
        letterSpacing: 1.2,
      ),
    );
  }
}

class _SettingsCard extends StatelessWidget {
  final List<Widget> children;
  const _SettingsCard({required this.children});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppTheme.card,
        borderRadius: BorderRadius.circular(14),
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(children: children),
    );
  }
}

class _SettingsTile extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback? onTap;
  final Color? iconColor;
  final Color? titleColor;

  const _SettingsTile({
    required this.icon,
    required this.title,
    required this.subtitle,
    this.onTap,
    this.iconColor,
    this.titleColor,
  });

  @override
  Widget build(BuildContext context) {
    return ListTile(
      leading: Icon(icon, color: iconColor ?? AppTheme.onSurface, size: 22),
      title: Text(
        title,
        style: TextStyle(
          fontSize: 15,
          fontWeight: FontWeight.w500,
          color: titleColor,
        ),
      ),
      subtitle: Text(
        subtitle,
        style: TextStyle(fontSize: 12, color: AppTheme.subtle),
      ),
      trailing: onTap != null
          ? Icon(Icons.chevron_right_rounded, color: AppTheme.subtle, size: 20)
          : null,
      onTap: onTap,
    );
  }
}

class _ToggleTile extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final bool value;
  final ValueChanged<bool> onChanged;

  const _ToggleTile({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.value,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return SwitchListTile(
      secondary: Icon(icon, color: AppTheme.onSurface, size: 22),
      title: Text(
        title,
        style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w500),
      ),
      subtitle: Text(
        subtitle,
        style: TextStyle(fontSize: 12, color: AppTheme.subtle),
      ),
      value: value,
      onChanged: onChanged,
      activeTrackColor: AppTheme.primary,
    );
  }
}
