import 'package:flutter/foundation.dart';

class AppConfig {
  // لو بتجرب على موبايل حقيقي: حط هنا IP اللابتوب (من ipconfig أو من تيرمنال السيرفر)
  // مثال: 'http://192.168.1.2:5000'. سيبه فاضي في باقي الحالات.
  static const String _realDeviceUrl = '';

  static String get baseUrl {
    if (_realDeviceUrl.isNotEmpty) return _realDeviceUrl;
    if (!kIsWeb && defaultTargetPlatform == TargetPlatform.android) {
      return 'http://10.0.2.2:5000'; // Android emulator
    }
    return 'http://localhost:5000'; // Windows / Chrome / iOS simulator
  }

  static const Duration requestTimeout = Duration(seconds: 10);
}
