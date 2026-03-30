import 'package:flutter/foundation.dart';
import '../../core/constants/app_constants.dart';
import '../models/vault_item.dart';
import '../services/secure_storage_service.dart';

class VaultRepository extends ChangeNotifier {
  final SecureStorageService _storage;
  List<VaultItem> _cache = [];

  VaultRepository(this._storage);

  Future<List<VaultItem>> loadAll() async {
    final data = await _storage.read(AppConstants.itemsKey);
    if (data == null || data.isEmpty) {
      _cache = [];
      return _cache;
    }
    _cache = VaultItem.decodeList(data);
    return List.unmodifiable(_cache);
  }

  Future<void> _persist() async {
    await _storage.write(AppConstants.itemsKey, VaultItem.encodeList(_cache));
  }

  Future<void> addItem(VaultItem item) async {
    _cache.add(item);
    await _persist();
    notifyListeners();
  }

  Future<void> updateItem(VaultItem item) async {
    final index = _cache.indexWhere((e) => e.id == item.id);
    if (index == -1) return;
    _cache[index] = item;
    await _persist();
    notifyListeners();
  }

  Future<void> deleteItem(String id) async {
    _cache.removeWhere((e) => e.id == id);
    await _persist();
    notifyListeners();
  }

  Future<void> toggleFavorite(String id) async {
    final index = _cache.indexWhere((e) => e.id == id);
    if (index == -1) return;
    _cache[index] = _cache[index].copyWith(
      isFavorite: !_cache[index].isFavorite,
    );
    await _persist();
    notifyListeners();
  }

  List<VaultItem> getByType(VaultItemType type) {
    return _cache.where((e) => e.type == type).toList();
  }

  List<VaultItem> search(String query) {
    final q = query.toLowerCase();
    return _cache.where((e) {
      if (e.title.toLowerCase().contains(q)) return true;
      return e.fields.values.any((v) => v.toLowerCase().contains(q));
    }).toList();
  }

  List<VaultItem> get favorites => _cache.where((e) => e.isFavorite).toList();

  int get totalCount => _cache.length;
  int countByType(VaultItemType type) =>
      _cache.where((e) => e.type == type).length;
}
