import 'package:flutter/material.dart';
import '../../../data/models/vault_item.dart';
import '../../../data/repositories/vault_repository.dart';
import 'package:uuid/uuid.dart';

class PasswordsProvider extends ChangeNotifier {
  final VaultRepository _repo;

  PasswordsProvider(this._repo);

  List<VaultItem> get items => _repo.getByType(VaultItemType.password);

  Future<void> add({
    required String title,
    required String website,
    required String username,
    required String password,
    String notes = '',
  }) async {
    final item = VaultItem(
      id: const Uuid().v4(),
      type: VaultItemType.password,
      title: title,
      fields: {
        'website': website,
        'username': username,
        'password': password,
        'notes': notes,
      },
      createdAt: DateTime.now(),
      updatedAt: DateTime.now(),
    );
    await _repo.addItem(item);
    notifyListeners();
  }

  Future<void> update(
    VaultItem item, {
    required String title,
    required String website,
    required String username,
    required String password,
    String notes = '',
  }) async {
    final updated = item.copyWith(
      title: title,
      fields: {
        'website': website,
        'username': username,
        'password': password,
        'notes': notes,
      },
    );
    await _repo.updateItem(updated);
    notifyListeners();
  }

  Future<void> delete(String id) async {
    await _repo.deleteItem(id);
    notifyListeners();
  }

  Future<void> toggleFavorite(String id) async {
    await _repo.toggleFavorite(id);
    notifyListeners();
  }
}
