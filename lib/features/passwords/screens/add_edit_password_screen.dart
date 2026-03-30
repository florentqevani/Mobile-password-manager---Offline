import 'dart:math';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../core/widgets/vault_text_field.dart';
import '../../../data/models/vault_item.dart';
import '../providers/passwords_provider.dart';

class AddEditPasswordScreen extends StatefulWidget {
  final VaultItem? item;
  const AddEditPasswordScreen({super.key, this.item});

  @override
  State<AddEditPasswordScreen> createState() => _AddEditPasswordScreenState();
}

class _AddEditPasswordScreenState extends State<AddEditPasswordScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _titleCtrl;
  late final TextEditingController _websiteCtrl;
  late final TextEditingController _usernameCtrl;
  late final TextEditingController _passwordCtrl;
  late final TextEditingController _notesCtrl;
  bool _obscurePassword = true;

  bool get _isEditing => widget.item != null;

  @override
  void initState() {
    super.initState();
    _titleCtrl = TextEditingController(text: widget.item?.title ?? '');
    _websiteCtrl = TextEditingController(text: widget.item?.website ?? '');
    _usernameCtrl = TextEditingController(text: widget.item?.username ?? '');
    _passwordCtrl = TextEditingController(text: widget.item?.password ?? '');
    _notesCtrl = TextEditingController(text: widget.item?.notes ?? '');
  }

  @override
  void dispose() {
    _titleCtrl.dispose();
    _websiteCtrl.dispose();
    _usernameCtrl.dispose();
    _passwordCtrl.dispose();
    _notesCtrl.dispose();
    super.dispose();
  }

  void _generatePassword() {
    const chars =
        'abcdefghijklmnopqrstuvwxyzABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789!@#\$%&*';
    final rng = Random.secure();
    final password = List.generate(
      20,
      (_) => chars[rng.nextInt(chars.length)],
    ).join();
    _passwordCtrl.text = password;
    setState(() {});
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;

    final provider = context.read<PasswordsProvider>();
    if (_isEditing) {
      await provider.update(
        widget.item!,
        title: _titleCtrl.text.trim(),
        website: _websiteCtrl.text.trim(),
        username: _usernameCtrl.text.trim(),
        password: _passwordCtrl.text,
        notes: _notesCtrl.text.trim(),
      );
    } else {
      await provider.add(
        title: _titleCtrl.text.trim(),
        website: _websiteCtrl.text.trim(),
        username: _usernameCtrl.text.trim(),
        password: _passwordCtrl.text,
        notes: _notesCtrl.text.trim(),
      );
    }

    if (mounted) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(_isEditing ? 'Edit Password' : 'Add Password'),
        actions: [
          TextButton(
            onPressed: _save,
            child: const Text(
              'Save',
              style: TextStyle(fontWeight: FontWeight.w600),
            ),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              VaultTextField(
                controller: _titleCtrl,
                label: 'Title',
                hint: 'e.g. Google Account',
                prefixIcon: Icons.title_rounded,
                autofocus: !_isEditing,
                validator: (v) =>
                    (v == null || v.trim().isEmpty) ? 'Required' : null,
              ),
              const SizedBox(height: 16),
              VaultTextField(
                controller: _websiteCtrl,
                label: 'Website',
                hint: 'e.g. google.com',
                prefixIcon: Icons.language_rounded,
                keyboardType: TextInputType.url,
              ),
              const SizedBox(height: 16),
              VaultTextField(
                controller: _usernameCtrl,
                label: 'Username / Email',
                hint: 'e.g. john@example.com',
                prefixIcon: Icons.person_outline_rounded,
                keyboardType: TextInputType.emailAddress,
              ),
              const SizedBox(height: 16),
              VaultTextField(
                controller: _passwordCtrl,
                label: 'Password',
                prefixIcon: Icons.lock_outline_rounded,
                obscureText: _obscurePassword,
                validator: (v) => (v == null || v.isEmpty) ? 'Required' : null,
                suffix: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    IconButton(
                      icon: Icon(
                        _obscurePassword
                            ? Icons.visibility_outlined
                            : Icons.visibility_off_outlined,
                        size: 20,
                      ),
                      onPressed: () =>
                          setState(() => _obscurePassword = !_obscurePassword),
                    ),
                    IconButton(
                      icon: const Icon(Icons.auto_awesome_rounded, size: 20),
                      tooltip: 'Generate password',
                      onPressed: _generatePassword,
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              VaultTextField(
                controller: _notesCtrl,
                label: 'Notes (optional)',
                hint: 'Any additional details...',
                prefixIcon: Icons.notes_rounded,
                maxLines: 3,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
