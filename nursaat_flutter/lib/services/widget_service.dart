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
}
