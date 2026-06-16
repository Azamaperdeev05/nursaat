import 'package:flutter/material.dart';
import '../models/dua.dart';
import '../models/user_profile.dart';
import '../models/dua_display_settings.dart';
import '../models/notification_settings.dart';
import '../models/tutorial_status.dart';
import '../models/user_stats.dart';
import '../database/database_helper.dart';
import '../data/duas.dart';
import '../services/prayer_times_service.dart';
import '../services/widget_service.dart';


class AppProvider extends ChangeNotifier {
  final DatabaseHelper _db = DatabaseHelper.instance;

  UserProfile? _userProfile;
  ThemeMode _themeMode = ThemeMode.light;
  List<Dua> _savedDuas = [];
  DuaDisplaySettings _duaDisplaySettings = const DuaDisplaySettings();
  NotificationSettings _notificationSettings = const NotificationSettings();
  TutorialStatus _tutorialStatus = const TutorialStatus();
  UserStats _userStats = const UserStats();
  bool _isOnboardingComplete = false;
  bool _isLoading = true;

  // Prayer city settings
  String _cityName = 'Нұр-Сұлтан';
  double _latitude = 51.133333;
  double _longitude = 71.433333;

  UserProfile? get userProfile => _userProfile;
  ThemeMode get themeMode => _themeMode;
  List<Dua> get savedDuas => _savedDuas;
  DuaDisplaySettings get duaDisplaySettings => _duaDisplaySettings;
  NotificationSettings get notificationSettings => _notificationSettings;
  TutorialStatus get tutorialStatus => _tutorialStatus;
  UserStats get userStats => _userStats;
  bool get isOnboardingComplete => _isOnboardingComplete;
  bool get isLoading => _isLoading;
  List<Dua> get allDuas => duas;
  String get cityName => _cityName;
  double get latitude => _latitude;
  double get longitude => _longitude;

  Future<void> init() async {
    _isOnboardingComplete = await _db.isOnboardingComplete();
    _userProfile = await _db.getUserProfile();
    _savedDuas = await _db.getSavedDuas();
    _duaDisplaySettings = await _db.getDuaDisplaySettings();
    _notificationSettings = await _db.getNotificationSettings();
    _tutorialStatus = await _db.getTutorialStatus();
    _userStats = await _db.getUserStats();
    // Load prayer city from settings
    final savedLat = await _db.getSetting('latitude');
    final savedLng = await _db.getSetting('longitude');
    final savedCity = await _db.getSetting('cityName');
    if (savedLat != null) _latitude = double.parse(savedLat);
    if (savedLng != null) _longitude = double.parse(savedLng);
    if (savedCity != null) _cityName = savedCity;
    _updateStreak();
    _isLoading = false;
    notifyListeners();
  }

  void _updateStreak() {
    final today = DateTime.now().toIso8601String().split('T')[0];
    if (_userStats.lastActiveDate == today) return;
    final yesterday = DateTime.now().subtract(const Duration(days: 1));
    final yesterdayStr = yesterday.toIso8601String().split('T')[0];
    int newStreak = _userStats.lastActiveDate == yesterdayStr ? _userStats.streak + 1 : 1;
    _userStats = UserStats(streak: newStreak, lastActiveDate: today, duaViewCounts: _userStats.duaViewCounts);
    _db.saveUserStats(_userStats);
  }

  Future<void> completeOnboarding(UserProfile profile) async {
    _userProfile = profile;
    _isOnboardingComplete = true;
    await _db.completeOnboarding();
    await _db.saveUserProfile(profile);
    notifyListeners();
  }

  void toggleTheme() {
    _themeMode = _themeMode == ThemeMode.light ? ThemeMode.dark : ThemeMode.light;
    _db.saveSetting('theme', _themeMode == ThemeMode.dark ? 'dark' : 'light');
    notifyListeners();
  }

  Future<void> updateUserProfile(UserProfile profile) async {
    _userProfile = profile;
    await _db.saveUserProfile(profile);
    notifyListeners();
  }

  Future<void> updatePrayerCity(String name, double lat, double lng) async {
    _cityName = name;
    _latitude = lat;
    _longitude = lng;
    await _db.saveSetting('cityName', name);
    await _db.saveSetting('latitude', lat.toString());
    await _db.saveSetting('longitude', lng.toString());
    notifyListeners();
    
    try {
      final pt = await PrayerTimesService.getTodayPrayerTimes(latitude: lat, longitude: lng);
      if (pt != null) {
        await WidgetService.updateWidgetData(cityName: name, prayerTime: pt);
      }
    } catch (_) {}
  }

  Future<void> saveDua(Dua dua) async {
    if (!_savedDuas.any((d) => d.id == dua.id)) {
      _savedDuas.add(dua);
      await _db.saveDua(dua);
      notifyListeners();
    }
  }

  Future<void> unsaveDua(String duaId) async {
    _savedDuas.removeWhere((d) => d.id == duaId);
    await _db.removeDua(duaId);
    notifyListeners();
  }

  bool isDuaSaved(String duaId) => _savedDuas.any((d) => d.id == duaId);

  Future<void> updateDuaDisplaySettings(DuaDisplaySettings settings) async {
    _duaDisplaySettings = settings;
    await _db.saveDuaDisplaySettings(settings);
    notifyListeners();
  }

  Future<void> updateNotificationSettings(NotificationSettings settings) async {
    _notificationSettings = settings;
    await _db.saveNotificationSettings(settings);
    notifyListeners();
  }

  Future<void> markTutorialAsSeen(String page) async {
    switch (page) {
      case 'home': _tutorialStatus = _tutorialStatus.copyWith(home: true); break;
      case 'library': _tutorialStatus = _tutorialStatus.copyWith(library: true); break;
      case 'assistant': _tutorialStatus = _tutorialStatus.copyWith(assistant: true); break;
      case 'profile': _tutorialStatus = _tutorialStatus.copyWith(profile: true); break;
    }
    await _db.saveTutorialStatus(_tutorialStatus);
    notifyListeners();
  }

  Future<void> logDuaView(String duaId) async {
    final newCounts = Map<String, int>.from(_userStats.duaViewCounts);
    newCounts[duaId] = (newCounts[duaId] ?? 0) + 1;
    _userStats = UserStats(streak: _userStats.streak, lastActiveDate: _userStats.lastActiveDate, duaViewCounts: newCounts);
    await _db.saveUserStats(_userStats);
    notifyListeners();
  }
}
