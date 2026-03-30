import 'package:flutter/material.dart';
import '../../../data/models/vault_item.dart';
import '../../../data/repositories/vault_repository.dart';
import 'package:uuid/uuid.dart';

class CardsProvider extends ChangeNotifier {
  final VaultRepository _repo;

  CardsProvider(this._repo);

  List<VaultItem> get items => _repo.getByType(VaultItemType.card);

  Future<void> add({
    required String title,
    required String cardNumber,
    required String holderName,
    required String expiryDate,
    required String cvv,
    String notes = '',
  }) async {
    final item = VaultItem(
      id: const Uuid().v4(),
      type: VaultItemType.card,
      title: title,
      fields: {
        'cardNumber': cardNumber,
        'holderName': holderName,
        'expiryDate': expiryDate,
        'cvv': cvv,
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
    required String cardNumber,
    required String holderName,
    required String expiryDate,
    required String cvv,
    String notes = '',
  }) async {
    final updated = item.copyWith(
      title: title,
      fields: {
        'cardNumber': cardNumber,
        'holderName': holderName,
        'expiryDate': expiryDate,
        'cvv': cvv,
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
