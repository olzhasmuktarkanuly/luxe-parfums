import 'package:app_links/app_links.dart';

/// Deep links вида narxoz://store/... (бонус +3).
/// Проверка: adb shell am start -a android.intent.action.VIEW -d "narxoz://store/product/1"
class DeepLinkService {
  final AppLinks _appLinks = AppLinks();

  static String? productIdFromUri(Uri uri) {
    if (uri.scheme != 'narxoz' || uri.host != 'store') return null;
    final segments = uri.pathSegments;
    if (segments.length == 2 && segments.first == 'product') {
      return segments[1].isEmpty ? null : segments[1];
    }
    return null;
  }

  /// narxoz://store/product/1 -> '1'
  /// narxoz://store/promo/NARXOZ10 -> 'NARXOZ10' (например, из рассылки).
  static String? promoCodeFromUri(Uri uri) {
    if (uri.scheme != 'narxoz' || uri.host != 'store') return null;
    final segments = uri.pathSegments;
    if (segments.length == 2 && segments.first == 'promo') {
      return segments[1].isEmpty ? null : segments[1];
    }
    return null;
  }

  Future<Uri?> getInitialLink() async {
    try {
      return await _appLinks.getInitialLink();
    } catch (_) {
      return null;
    }
  }

  Stream<Uri> get linkStream => _appLinks.uriLinkStream;
}
