import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/product.dart';
import '../models/note_item.dart';

class StorageService {
  final SharedPreferences _prefs;
  const StorageService(this._prefs);

  static const String keyDarkMode = 'app_theme_dark_mode';
  static const String keyUserName = 'user_display_name';
  static const String keyNotes = 'notes_json_list';
  static const String keyCart = 'cart_items_json';
  static const String keyFavorites = 'favorite_items_json';
  static const String keyFeedCatalog = 'feed_catalog_json';
  static const String keyExploreCache = 'explore_cache_json';
  static const String keyLoyalty = 'loyalty_program_json';

  bool get isDarkMode => _prefs.getBool(keyDarkMode) ?? false;
  Future<bool> setDarkMode(bool value) => _prefs.setBool(keyDarkMode, value);

  String? get savedUserName => _prefs.getString(keyUserName);
  String get userName => savedUserName ?? 'Guest User';
  Future<bool> setUserName(String value) =>
      _prefs.setString(keyUserName, value);

  List<NoteItem> loadNotes() {
    final raw = _prefs.getString(keyNotes);
    if (raw == null || raw.isEmpty) return [];
    try {
      final decoded = jsonDecode(raw) as List<dynamic>;
      return decoded
          .map((item) => NoteItem.fromJson(item as Map<String, dynamic>))
          .toList();
    } catch (_) {
      return [];
    }
  }

  Future<bool> saveNotes(List<NoteItem> notes) {
    final jsonString = jsonEncode(notes.map((n) => n.toJson()).toList());
    return _prefs.setString(keyNotes, jsonString);
  }

  List<Product>? loadProducts(String key) {
    final raw = _prefs.getString(key);
    if (raw == null) return null;
    try {
      final decoded = jsonDecode(raw) as List<dynamic>;
      return decoded
          .map((item) => Product.fromJson(item as Map<String, dynamic>))
          .toList();
    } catch (_) {
      return null;
    }
  }

  Future<bool> saveProducts(String key, List<Product> items) {
    final jsonString = jsonEncode(items.map((p) => p.toJson()).toList());
    return _prefs.setString(key, jsonString);
  }

  /// Программа лояльности хранится одним JSON-объектом.
  Map<String, dynamic>? loadLoyalty() {
    final raw = _prefs.getString(keyLoyalty);
    if (raw == null || raw.isEmpty) return null;
    try {
      return jsonDecode(raw) as Map<String, dynamic>;
    } catch (_) {
      return null;
    }
  }

  Future<bool> saveLoyalty(Map<String, dynamic> data) =>
      _prefs.setString(keyLoyalty, jsonEncode(data));
}
