import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/dua.dart';
import '../models/user_profile.dart';
import '../models/chat_session.dart';
import '../models/dhikr.dart';
import '../models/user_stats.dart';
import '../models/dua_display_settings.dart';
import '../models/notification_settings.dart';
import '../models/tutorial_status.dart';

class DatabaseHelper {
  static final DatabaseHelper instance = DatabaseHelper._init();
  SharedPreferences? _prefs;

  DatabaseHelper._init();

  Future<SharedPreferences> get prefs async {
    if (_prefs != null) return _prefs!;
    _prefs = await SharedPreferences.getInstance();
    return _prefs!;
  }


  Map<String, dynamic> _decodeJson(String? json) {
    if (json == null || json.isEmpty) return {};
    return jsonDecode(json) as Map<String, dynamic>;
  }

  // General settings
  Future<String?> getSetting(String key) async {
    final p = await prefs;
    return p.getString('nursaat_$key');
  }

  Future<void> saveSetting(String key, String value) async {
    final p = await prefs;
    await p.setString('nursaat_$key', value);
  }

  List<dynamic> _decodeList(String? json) {
    if (json == null || json.isEmpty) return [];
    return jsonDecode(json) as List<dynamic>;
  }

  // Onboarding
  Future<bool> isOnboardingComplete() async {
    final p = await prefs;
    return p.getBool('nursaat_onboarding') ?? false;
  }

  Future<void> completeOnboarding() async {
    final p = await prefs;
    await p.setBool('nursaat_onboarding', true);
  }

  // User Profile
  Future<UserProfile?> getUserProfile() async {
    final p = await prefs;
    final json = p.getString('nursaat_userProfile');
    if (json == null) return null;
    final map = _decodeJson(json);
    return UserProfile.fromJson(map);
  }

  Future<void> saveUserProfile(UserProfile profile) async {
    final p = await prefs;
    await p.setString('nursaat_userProfile', jsonEncode(profile.toJson()));
  }

  // Theme
  Future<String?> getTheme() async {
    final p = await prefs;
    return p.getString('nursaat_theme');
  }

  Future<void> saveTheme(String theme) async {
    final p = await prefs;
    await p.setString('nursaat_theme', theme);
  }

  // Saved Duas
  Future<List<Dua>> getSavedDuas() async {
    final p = await prefs;
    final json = p.getString('nursaat_savedDuas');
    if (json == null) return [];
    final list = _decodeList(json);
    return list.map((item) => Dua.fromJson(item as Map<String, dynamic>)).toList();
  }

  Future<void> saveDuasList(List<Dua> duas) async {
    final p = await prefs;
    final json = jsonEncode(duas.map((d) => d.toJson()).toList());
    await p.setString('nursaat_savedDuas', json);
  }

  Future<void> saveDua(Dua dua) async {
    final duas = await getSavedDuas();
    if (!duas.any((d) => d.id == dua.id)) {
      duas.add(dua);
      await saveDuasList(duas);
    }
  }

  Future<void> removeDua(String duaId) async {
    final duas = await getSavedDuas();
    duas.removeWhere((d) => d.id == duaId);
    await saveDuasList(duas);
  }

  // Dua Display Settings
  Future<DuaDisplaySettings> getDuaDisplaySettings() async {
    final p = await prefs;
    final json = p.getString('nursaat_duaDisplaySettings');
    if (json == null) return const DuaDisplaySettings();
    return DuaDisplaySettings.fromJson(_decodeJson(json));
  }

  Future<void> saveDuaDisplaySettings(DuaDisplaySettings settings) async {
    final p = await prefs;
    await p.setString('nursaat_duaDisplaySettings', jsonEncode(settings.toJson()));
  }

  // Notification Settings
  Future<NotificationSettings> getNotificationSettings() async {
    final p = await prefs;
    final json = p.getString('nursaat_notificationSettings');
    if (json == null) return const NotificationSettings();
    return NotificationSettings.fromJson(_decodeJson(json));
  }

  Future<void> saveNotificationSettings(NotificationSettings settings) async {
    final p = await prefs;
    await p.setString('nursaat_notificationSettings', jsonEncode(settings.toJson()));
  }

  // Last Notification Sent
  Future<String?> getLastNotificationSent() async {
    final p = await prefs;
    return p.getString('nursaat_lastNotificationSent');
  }

  Future<void> setLastNotificationSent(String date) async {
    final p = await prefs;
    await p.setString('nursaat_lastNotificationSent', date);
  }

  // Chat Sessions
  Future<List<ChatSession>> getChatSessions() async {
    final p = await prefs;
    final json = p.getString('nursaat_chatSessions');
    if (json == null) return [];
    final list = _decodeList(json);
    return list.map((item) => ChatSession.fromJson(item as Map<String, dynamic>)).toList();
  }

  Future<void> saveChatSessions(List<ChatSession> sessions) async {
    final p = await prefs;
    await p.setString('nursaat_chatSessions', jsonEncode(sessions.map((s) => s.toJson()).toList()));
  }

  // Tutorial Status
  Future<TutorialStatus> getTutorialStatus() async {
    final p = await prefs;
    final json = p.getString('nursaat_tutorialStatus');
    if (json == null) return const TutorialStatus();
    return TutorialStatus.fromJson(_decodeJson(json));
  }

  Future<void> saveTutorialStatus(TutorialStatus status) async {
    final p = await prefs;
    await p.setString('nursaat_tutorialStatus', jsonEncode(status.toJson()));
  }

  // Custom Dhikrs
  Future<List<Dhikr>> getCustomDhikrs() async {
    final p = await prefs;
    final json = p.getString('nursaat_customDhikrs');
    if (json == null) return [];
    final list = _decodeList(json);
    return list.map((item) => Dhikr.fromJson(item as Map<String, dynamic>)).toList();
  }

  Future<void> saveCustomDhikrs(List<Dhikr> dhikrs) async {
    final p = await prefs;
    await p.setString('nursaat_customDhikrs', jsonEncode(dhikrs.map((d) => d.toJson()).toList()));
  }

  // Tasbih State
  Future<Map<String, dynamic>> getTasbihState() async {
    final p = await prefs;
    final json = p.getString('nursaat_tasbihState');
    if (json == null) {
      return {'currentDhikrId': 'subhanallah-33', 'counts': <String, int>{}};
    }
    return _decodeJson(json);
  }

  Future<void> saveTasbihState(String currentDhikrId, Map<String, int> counts) async {
    final p = await prefs;
    await p.setString('nursaat_tasbihState', jsonEncode({
      'currentDhikrId': currentDhikrId,
      'counts': counts,
    }));
  }

  // User Stats
  Future<UserStats> getUserStats() async {
    final p = await prefs;
    final json = p.getString('nursaat_userStats');
    if (json == null) return const UserStats();
    return UserStats.fromJson(_decodeJson(json));
  }

  Future<void> saveUserStats(UserStats stats) async {
    final p = await prefs;
    await p.setString('nursaat_userStats', jsonEncode(stats.toJson()));
  }
}
