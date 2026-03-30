import 'dart:convert';

enum VaultItemType { password, note, card }

class VaultItem {
  final String id;
  final VaultItemType type;
  final String title;
  final Map<String, String> fields;
  final DateTime createdAt;
  final DateTime updatedAt;
  final bool isFavorite;

  VaultItem({
    required this.id,
    required this.type,
    required this.title,
    required this.fields,
    required this.createdAt,
    required this.updatedAt,
    this.isFavorite = false,
  });

  VaultItem copyWith({
    String? title,
    Map<String, String>? fields,
    DateTime? updatedAt,
    bool? isFavorite,
  }) {
    return VaultItem(
      id: id,
      type: type,
      title: title ?? this.title,
      fields: fields ?? this.fields,
      createdAt: createdAt,
      updatedAt: updatedAt ?? DateTime.now(),
      isFavorite: isFavorite ?? this.isFavorite,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'type': type.name,
      'title': title,
      'fields': fields,
      'createdAt': createdAt.toIso8601String(),
      'updatedAt': updatedAt.toIso8601String(),
      'isFavorite': isFavorite,
    };
  }

  factory VaultItem.fromJson(Map<String, dynamic> json) {
    return VaultItem(
      id: json['id'] as String,
      type: VaultItemType.values.byName(json['type'] as String),
      title: json['title'] as String,
      fields: Map<String, String>.from(json['fields'] as Map),
      createdAt: DateTime.parse(json['createdAt'] as String),
      updatedAt: DateTime.parse(json['updatedAt'] as String),
      isFavorite: json['isFavorite'] as bool? ?? false,
    );
  }

  static String encodeList(List<VaultItem> items) {
    return jsonEncode(items.map((e) => e.toJson()).toList());
  }

  static List<VaultItem> decodeList(String data) {
    final list = jsonDecode(data) as List;
    return list
        .map((e) => VaultItem.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  // ── Convenience getters for password type ──
  String get website => fields['website'] ?? '';
  String get username => fields['username'] ?? '';
  String get password => fields['password'] ?? '';

  // ── Convenience getters for note type ──
  String get content => fields['content'] ?? '';

  // ── Convenience getters for card type ──
  String get cardNumber => fields['cardNumber'] ?? '';
  String get holderName => fields['holderName'] ?? '';
  String get expiryDate => fields['expiryDate'] ?? '';
  String get cvv => fields['cvv'] ?? '';

  // ── Shared ──
  String get notes => fields['notes'] ?? '';
}
