import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/empty_state.dart';
import '../../../data/models/vault_item.dart';
import '../providers/passwords_provider.dart';
import 'add_edit_password_screen.dart';

class PasswordsScreen extends StatefulWidget {
  const PasswordsScreen({super.key});

  @override
  State<PasswordsScreen> createState() => _PasswordsScreenState();
}

class _PasswordsScreenState extends State<PasswordsScreen> {
  String _searchQuery = '';

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<PasswordsProvider>();
    var items = provider.items;

    if (_searchQuery.isNotEmpty) {
      final q = _searchQuery.toLowerCase();
      items = items.where((e) {
        return e.title.toLowerCase().contains(q) ||
            e.username.toLowerCase().contains(q) ||
            e.website.toLowerCase().contains(q);
      }).toList();
    }

    items.sort((a, b) => b.updatedAt.compareTo(a.updatedAt));

    return Scaffold(
      appBar: AppBar(
        title: const Text('Passwords'),
        automaticallyImplyLeading: false,
      ),
      body: Column(
        children: [
          // Search bar
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
            child: TextField(
              onChanged: (v) => setState(() => _searchQuery = v),
              decoration: InputDecoration(
                hintText: 'Search passwords...',
                prefixIcon: const Icon(Icons.search_rounded, size: 20),
                suffixIcon: _searchQuery.isNotEmpty
                    ? IconButton(
                        icon: const Icon(Icons.clear_rounded, size: 18),
                        onPressed: () => setState(() => _searchQuery = ''),
                      )
                    : null,
                filled: true,
                fillColor: AppTheme.card,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide.none,
                ),
                contentPadding: const EdgeInsets.symmetric(vertical: 12),
              ),
            ),
          ),
          // List
          Expanded(
            child: items.isEmpty
                ? const EmptyState(
                    icon: Icons.key_off_rounded,
                    title: 'No passwords yet',
                    subtitle: 'Tap + to add your first password',
                  )
                : ListView.builder(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 20,
                      vertical: 8,
                    ),
                    itemCount: items.length,
                    itemBuilder: (context, i) => _PasswordTile(
                      item: items[i],
                      onTap: () => _openDetail(items[i]),
                    ),
                  ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        heroTag: 'add_password',
        onPressed: () => Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => const AddEditPasswordScreen()),
        ),
        child: const Icon(Icons.add_rounded),
      ),
    );
  }

  void _openDetail(VaultItem item) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppTheme.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (_) => _PasswordDetailSheet(item: item),
    );
  }
}

class _PasswordTile extends StatelessWidget {
  final VaultItem item;
  final VoidCallback onTap;

  const _PasswordTile({required this.item, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.only(bottom: 10),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: AppTheme.card,
          borderRadius: BorderRadius.circular(14),
        ),
        child: Row(
          children: [
            Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                color: const Color(0xFF4FC3F7).withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(12),
              ),
              child: const Icon(
                Icons.key_rounded,
                color: Color(0xFF4FC3F7),
                size: 20,
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    item.title,
                    style: const TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w600,
                    ),
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 2),
                  Text(
                    item.username.isNotEmpty ? item.username : item.website,
                    style: TextStyle(fontSize: 13, color: AppTheme.onSurface),
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
            if (item.isFavorite)
              Padding(
                padding: const EdgeInsets.only(right: 4),
                child: Icon(
                  Icons.star_rounded,
                  size: 18,
                  color: AppTheme.primary,
                ),
              ),
            Icon(Icons.chevron_right_rounded, color: AppTheme.subtle),
          ],
        ),
      ),
    );
  }
}

class _PasswordDetailSheet extends StatefulWidget {
  final VaultItem item;
  const _PasswordDetailSheet({required this.item});

  @override
  State<_PasswordDetailSheet> createState() => _PasswordDetailSheetState();
}

class _PasswordDetailSheetState extends State<_PasswordDetailSheet> {
  bool _showPassword = false;

  @override
  Widget build(BuildContext context) {
    final provider = context.read<PasswordsProvider>();

    return DraggableScrollableSheet(
      initialChildSize: 0.65,
      minChildSize: 0.4,
      maxChildSize: 0.85,
      expand: false,
      builder: (context, scrollController) {
        return Padding(
          padding: const EdgeInsets.all(24),
          child: ListView(
            controller: scrollController,
            children: [
              // Handle bar
              Center(
                child: Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: AppTheme.subtle,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
              const SizedBox(height: 20),
              // Title
              Row(
                children: [
                  Expanded(
                    child: Text(
                      widget.item.title,
                      style: const TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  IconButton(
                    icon: Icon(
                      widget.item.isFavorite
                          ? Icons.star_rounded
                          : Icons.star_outline_rounded,
                      color: AppTheme.primary,
                    ),
                    onPressed: () {
                      provider.toggleFavorite(widget.item.id);
                      Navigator.pop(context);
                    },
                  ),
                ],
              ),
              const SizedBox(height: 20),
              if (widget.item.website.isNotEmpty) ...[
                _DetailField(
                  label: 'Website',
                  value: widget.item.website,
                  icon: Icons.language_rounded,
                ),
                const SizedBox(height: 14),
              ],
              _DetailField(
                label: 'Username',
                value: widget.item.username,
                icon: Icons.person_outline_rounded,
                copyable: true,
              ),
              const SizedBox(height: 14),
              _DetailField(
                label: 'Password',
                value: _showPassword ? widget.item.password : '••••••••••',
                icon: Icons.lock_outline_rounded,
                copyable: true,
                copyValue: widget.item.password,
                trailing: IconButton(
                  icon: Icon(
                    _showPassword
                        ? Icons.visibility_off_outlined
                        : Icons.visibility_outlined,
                    size: 20,
                    color: AppTheme.onSurface,
                  ),
                  onPressed: () =>
                      setState(() => _showPassword = !_showPassword),
                ),
              ),
              if (widget.item.notes.isNotEmpty) ...[
                const SizedBox(height: 14),
                _DetailField(
                  label: 'Notes',
                  value: widget.item.notes,
                  icon: Icons.notes_rounded,
                ),
              ],
              const SizedBox(height: 24),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: () {
                        Navigator.pop(context);
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) =>
                                AddEditPasswordScreen(item: widget.item),
                          ),
                        );
                      },
                      icon: const Icon(Icons.edit_rounded, size: 18),
                      label: const Text('Edit'),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: ElevatedButton.icon(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppTheme.error,
                      ),
                      onPressed: () {
                        provider.delete(widget.item.id);
                        Navigator.pop(context);
                      },
                      icon: const Icon(Icons.delete_outline_rounded, size: 18),
                      label: const Text('Delete'),
                    ),
                  ),
                ],
              ),
            ],
          ),
        );
      },
    );
  }
}

class _DetailField extends StatelessWidget {
  final String label;
  final String value;
  final IconData icon;
  final bool copyable;
  final String? copyValue;
  final Widget? trailing;

  const _DetailField({
    required this.label,
    required this.value,
    required this.icon,
    this.copyable = false,
    this.copyValue,
    this.trailing,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppTheme.card,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          Icon(icon, size: 20, color: AppTheme.onSurface),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: TextStyle(fontSize: 11, color: AppTheme.subtle),
                ),
                const SizedBox(height: 2),
                Text(value, style: const TextStyle(fontSize: 15)),
              ],
            ),
          ),
          ?trailing,
          if (copyable)
            IconButton(
              icon: const Icon(Icons.copy_rounded, size: 18),
              color: AppTheme.primary,
              onPressed: () {
                Clipboard.setData(ClipboardData(text: copyValue ?? value));
                if (context.mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text('$label copied'),
                      duration: const Duration(seconds: 1),
                    ),
                  );
                }
              },
            ),
        ],
      ),
    );
  }
}
