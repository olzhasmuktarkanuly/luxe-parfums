import 'package:flutter/foundation.dart';
import '../services/storage_service.dart';

class ThemeProvider extends ChangeNotifier {
  final StorageService storage;
  bool _isDark;

  ThemeProvider(this.storage) : _isDark = storage.isDarkMode;

  bool get isDark => _isDark;

  void setDark(bool value) {
    if (value == _isDark) return;
    _isDark = value;
    notifyListeners();
    storage.setDarkMode(value);
  }
}
