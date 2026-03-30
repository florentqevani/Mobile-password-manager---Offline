import 'package:flutter/material.dart';
import '../../../data/models/vault_item.dart';
import '../../../data/repositories/vault_repository.dart';
import 'package:uuid/uuid.dart';

class NotesProvider extends ChangeNotifier {
  final VaultRepository _repo;

  NotesProvider(this._repo);

  List<VaultItem> get items => _repo.getByType(VaultItemType.note);

  Future<void> add({required String title, required String content}) async {
    final item = VaultItem(
      id: const Uuid().v4(),
      type: VaultItemType.note,
      title: title,
      fields: {'content': content},
      createdAt: DateTime.now(),
      updatedAt: DateTime.now(),
    );
    await _repo.addItem(item);
    notifyListeners();
  }

  Future<void> update(
    VaultItem item, {
    required String title,
    required String content,
  }) async {
    final updated = item.copyWith(title: title, fields: {'content': content});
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
