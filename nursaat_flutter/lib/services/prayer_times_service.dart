import 'dart:convert';
import 'package:http/http.dart' as http;

class PrayerTime {
  final String date;
  final String imsak;
  final String fajr;
  final String sunrise;
  final String dhuhr;
  final String asr;
  final String sunset;
  final String maghrib;
  final String isha;
  final String midnight;

  PrayerTime({
    required this.date,
    required this.imsak,
    required this.fajr,
    required this.sunrise,
    required this.dhuhr,
    required this.asr,
    required this.sunset,
    required this.maghrib,
    required this.isha,
    required this.midnight,
  });

  factory PrayerTime.fromJson(Map<String, dynamic> json) {
    return PrayerTime(
      date: json['Date'] ?? '',
      imsak: json['imsak'] ?? '',
      fajr: json['fajr'] ?? '',
      sunrise: json['sunrise'] ?? '',
      dhuhr: json['dhuhr'] ?? '',
      asr: json['asr'] ?? '',
      sunset: json['sunset'] ?? '',
      maghrib: json['maghrib'] ?? '',
      isha: json['isha'] ?? '',
      midnight: json['midnight'] ?? '',
    );
  }
}

class City {
  final int id;
  final String title;
  final String lng;
  final String lat;
  final String timezone;
  final String region;
  final String district;

  City({
    required this.id,
    required this.title,
    required this.lng,
    required this.lat,
    required this.timezone,
    required this.region,
    required this.district,
  });

  factory City.fromJson(Map<String, dynamic> json) {
    return City(
      id: json['id'] ?? 0,
      title: json['title'] ?? '',
      lng: json['lng'] ?? '',
      lat: json['lat'] ?? '',
      timezone: json['timezone'] ?? '',
      region: json['region'] ?? '',
      district: json['district'] ?? '',
    );
  }
}

class PrayerTimesService {
  static const String _baseUrl = 'https://api.muftyat.kz';

  static Future<List<City>> getCities({String? search, String? region}) async {
    try {
      String url = '$_baseUrl/cities/?page_size=100';
      if (search != null && search.isNotEmpty) {
        url += '&search=${Uri.encodeComponent(search)}';
      }
      if (region != null && region.isNotEmpty) {
        url += '&region=${Uri.encodeComponent(region)}';
      }

      final response = await http.get(
        Uri.parse(url),
        headers: {'Accept': 'application/json'},
      );

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        final results = data['results'] as List<dynamic>;
        return results.map((json) => City.fromJson(json)).toList();
      }
      return [];
    } catch (e) {
      //print('Error fetching cities: $e');
      return [];
    }
  }

  static Future<City?> findNearestCity(double lat, double lng) async {
    try {
      final response = await http.get(
        Uri.parse('$_baseUrl/cities/?page_size=1000'),
        headers: {'Accept': 'application/json'},
      );

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        final results = data['results'] as List<dynamic>;
        final cities = results.map((json) => City.fromJson(json)).toList();
        
        if (cities.isEmpty) return null;

        City? nearest;
        double minDistance = double.infinity;

        for (final city in cities) {
          final cLat = double.tryParse(city.lat);
          final cLng = double.tryParse(city.lng);
          if (cLat == null || cLng == null) continue;

          final dLat = lat - cLat;
          final dLng = lng - cLng;
          final dist = dLat * dLat + dLng * dLng;

          if (dist < minDistance) {
            minDistance = dist;
            nearest = city;
          }
        }
        return nearest;
      }
      return null;
    } catch (e) {
      return null;
    }
  }

  static Future<List<String>> getRegions() async {
    try {
      final response = await http.get(
        Uri.parse('$_baseUrl/cities/?page_size=1000'),
        headers: {'Accept': 'application/json'},
      );

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        final results = data['results'] as List<dynamic>;
        final regions = results
            .map((json) => (json['region'] as String?) ?? '')
            .where((r) => r.isNotEmpty)
            .toSet()
            .toList();
        regions.sort();
        return regions;
      }
      return [];
    } catch (e) {
      //print('Error fetching regions: $e');
      return [];
    }
  }

  static Future<List<PrayerTime>> getPrayerTimes({
    required double latitude,
    required double longitude,
    required int year,
  }) async {
    try {
      final response = await http.get(
        Uri.parse('$_baseUrl/prayer-times/$year/$latitude/$longitude'),
        headers: {'Accept': 'application/json'},
      );

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        final results = data['result'] as List<dynamic>;
        return results.map((json) => PrayerTime.fromJson(json)).toList();
      }
      return [];
    } catch (e) {
      //print('Error fetching prayer times: $e');
      return [];
    }
  }

  static Future<PrayerTime?> getTodayPrayerTimes({
    required double latitude,
    required double longitude,
  }) async {
    final now = DateTime.now();
    final times = await getPrayerTimes(
      latitude: latitude,
      longitude: longitude,
      year: now.year,
    );

    final todayStr = now.toIso8601String().split('T')[0];
    try {
      return times.firstWhere((t) => t.date == todayStr);
    } catch (_) {
      return times.isNotEmpty ? times.first : null;
    }
  }

  static String getNextPrayer(PrayerTime prayerTime) {
    final now = DateTime.now();
    final prayers = [
      {'name': 'Имсақ', 'time': prayerTime.imsak},
      {'name': 'Фажр', 'time': prayerTime.fajr},
      {'name': 'Күн шығу', 'time': prayerTime.sunrise},
      {'name': 'Бесін', 'time': prayerTime.dhuhr},
      {'name': 'Екін', 'time': prayerTime.asr},
      {'name': 'Ақшам', 'time': prayerTime.maghrib},
      {'name': 'Құпт', 'time': prayerTime.isha},
    ];

    for (final prayer in prayers) {
      final time = prayer['time'] as String;
      final parts = time.split(':');
      final prayerDateTime = DateTime(
        now.year,
        now.month,
        now.day,
        int.parse(parts[0]),
        int.parse(parts[1]),
      );

      if (prayerDateTime.isAfter(now)) {
        return '${prayer['name']} - $time';
      }
    }

    return 'Барлық намаз оқылды';
  }
}
