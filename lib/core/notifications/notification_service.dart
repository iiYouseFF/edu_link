import 'package:flutter/foundation.dart';

class NotificationService {
  static Future<void> initialize() async {
    if (kIsWeb) return;
    // Firebase Messaging initialization — mobile only
    // Will be fully wired when Firebase is configured for iOS/Android
  }

  static Future<void> registerToken() async {
    if (kIsWeb) return;
    // Push token registration — mobile only
  }
}
