import 'dart:html' as html;

class NetworkUtils {
  static Future<bool> isOnline() {
    return Future.value(html.window.navigator.onLine ?? false);
  }
}
