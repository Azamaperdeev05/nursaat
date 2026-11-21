import 'package:flutter/services.dart';
import '../services/prayer_times_service.dart';

class WidgetService {
  static const MethodChannel _channel = MethodChannel('com.nursaat/widget');

  static Future<void> updateWidgetData({
    required String cityName,
    required PrayerTime prayerTime,
  }) async {
    try {
      await _channel.invokeMethod('updateData', {
        'cityName': cityName,
        'fajr': prayerTime.fajr,
        'sunrise': prayerTime.sunrise,
        'dhuhr': prayerTime.dhuhr,
        'asr': prayerTime.asr,
        'maghrib': prayerTime.maghrib,
        'isha': prayerTime.isha,
      });
    } catch (e) {
      // Quietly ignore or log in debug mode
      // print('Widget update error: $e');
    }
  }

  static Future<void> showNotchNotification({
    required String prayerName,
    required String prayerTime,
  }) async {
    try {
      await _channel.invokeMethod('showNotchNotification', {
        'prayerName': prayerName,
        'prayerTime': prayerTime,
      });
    } catch (e) {
      // ignore
    }
  }

  static Future<void> updateWidgetSettings({
    required String arabicFont,
    required String widgetTheme,
  }) async {
    try {
      await _channel.invokeMethod('updateWidgetSettings', {
        'arabicFont': arabicFont,
        'widgetTheme': widgetTheme,
      });
    } catch (e) {
      // ignore
    }
  }

  static Future<void> syncAllSettings({
    required String arabicFont,
    required String widgetTheme,
    required String themeMode,
    required String cityName,
  }) async {
    try {
      await _channel.invokeMethod('syncAllSettings', {
        'arabicFont': arabicFont,
        'widgetTheme': widgetTheme,
        'themeMode': themeMode,
        'cityName': cityName,
      });
    } catch (e) {
      // ignore
    }
  }

  static Future<void> openNativeSettings() async {
    try {
      await _channel.invokeMethod('openNativeSettings');
    } catch (e) {
      // ignore
    }
  }

  static void registerSettingsCallback(Function(Map<String, dynamic>) callback) {
    _channel.setMethodCallHandler((call) async {
      if (call.method == 'onSettingsChanged') {
        final args = call.arguments as Map?;
        if (args != null) {
          callback(Map<String, dynamic>.from(args));
        }
      }
    });
  }
}
