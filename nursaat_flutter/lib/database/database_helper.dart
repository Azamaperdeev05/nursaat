import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import '../models/dua.dart';
import '../models/user_profile.dart';
import '../models/chat_message.dart';
import '../models/chat_session.dart';
import '../models/dhikr.dart';
import '../models/user_stats.dart';
import '../models/dua_display_settings.dart';
import '../models/notification_settings.dart';
import '../models/tutorial_status.dart';

class DatabaseHelper {
  static final DatabaseHelper instance = DatabaseHelper._init();
  SharedPreferences? _prefs;
  final FlutterSecureStorage _secureStorage = const FlutterSecureStorage(
    aOptions: AndroidOptions(encryptedSharedPreferences: true),
  );

  DatabaseHelper._init();

  Future<SharedPreferences> get prefs async {
    if (_prefs != null) return _prefs!;
    _prefs = await SharedPreferences.getInstance();
    return _prefs!;
  }

  // Жалпы сақтау
  Future<String?> getSetting(String key) async {
    final p = await prefs;
    return p.getString('nursaat_$key');
  }

  Future<void> saveSetting(String key, String value) async {
    final p = await prefs;
    await p.setString('nursaat_$key', value);
  }

  // Қауіпсіз сақтау (шифрланған)
  Future<void> saveSecure(String key, String value) async {
    await _secureStorage.write(key: 'nursaat_$key', value: value);
  }

  Future<String?> getSecure(String key) async {
    return await _secureStorage.read(key: 'nursaat_$key');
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

  // User Profile (қауіпсіз сақтау)
  Future<UserProfile?> getUserProfile() async {
    final data = await getSecure('userProfile');
    if (data == null) return null;
    return UserProfile.fromJson(jsonDecode(data));
  }

  Future<void> saveUserProfile(UserProfile profile) async {
    await saveSecure('userProfile', jsonEncode(profile.toJson()));
  }

  // Saved Duas
  Future<List<Dua>> getSavedDuas() async {
    final p = await prefs;
    final data = p.getString('nursaat_savedDuas');
    if (data == null) return [];
    final list = jsonDecode(data) as List<dynamic>;
    return list.map((item) => Dua.fromJson(item as Map<String, dynamic>)).toList();
  }

  Future<void> saveDua(Dua dua) async {
    final duas = await getSavedDuas();
    if (!duas.any((d) => d.id == dua.id)) {
      duas.add(dua);
      final p = await prefs;
      await p.setString('nursaat_savedDuas', jsonEncode(duas.map((d) => d.toJson()).toList()));
    }
  }

  Future<void> removeDua(String duaId) async {
    final duas = await getSavedDuas();
    duas.removeWhere((d) => d.id == duaId);
    final p = await prefs;
    await p.setString('nursaat_savedDuas', jsonEncode(duas.map((d) => d.toJson()).toList()));
  }

  // Dua Display Settings
  Future<DuaDisplaySettings> getDuaDisplaySettings() async {
    final p = await prefs;
    final data = p.getString('nursaat_duaDisplaySettings');
    if (data == null) return const DuaDisplaySettings();
    return DuaDisplaySettings.fromJson(jsonDecode(data));
  }

  Future<void> saveDuaDisplaySettings(DuaDisplaySettings settings) async {
    final p = await prefs;
    await p.setString('nursaat_duaDisplaySettings', jsonEncode(settings.toJson()));
  }

  // Notification Settings
  Future<NotificationSettings> getNotificationSettings() async {
    final p = await prefs;
    final data = p.getString('nursaat_notificationSettings');
    if (data == null) return const NotificationSettings();
    return NotificationSettings.fromJson(jsonDecode(data));
  }

  Future<void> saveNotificationSettings(NotificationSettings settings) async {
    final p = await prefs;
    await p.setString('nursaat_notificationSettings', jsonEncode(settings.toJson()));
  }

  // Chat Sessions (қауіпсіз сақтау)
  Future<List<ChatSession>> getChatSessions() async {
    final data = await getSecure('chatSessions');
    if (data == null) return [];
    final list = jsonDecode(data) as List<dynamic>;
    return list.map((item) => ChatSession.fromJson(item as Map<String, dynamic>)).toList();
  }

  Future<void> saveChatSessions(List<ChatSession> sessions) async {
    await saveSecure('chatSessions', jsonEncode(sessions.map((s) => s.toJson()).toList()));
  }

  // Tutorial Status
  Future<TutorialStatus> getTutorialStatus() async {
    final p = await prefs;
    final data = p.getString('nursaat_tutorialStatus');
    if (data == null) return const TutorialStatus();
    return TutorialStatus.fromJson(jsonDecode(data));
  }

  Future<void> saveTutorialStatus(TutorialStatus status) async {
    final p = await prefs;
    await p.setString('nursaat_tutorialStatus', jsonEncode(status.toJson()));
  }

  // Custom Dhikrs
  Future<List<Dhikr>> getCustomDhikrs() async {
    final p = await prefs;
    final data = p.getString('nursaat_customDhikrs');
    if (data == null) return [];
    final list = jsonDecode(data) as List<dynamic>;
    return list.map((item) => Dhikr.fromJson(item as Map<String, dynamic>)).toList();
  }

  Future<void> saveCustomDhikrs(List<Dhikr> dhikrs) async {
    final p = await prefs;
    await p.setString('nursaat_customDhikrs', jsonEncode(dhikrs.map((d) => d.toJson()).toList()));
  }

  // Tasbih State
  Future<Map<String, dynamic>> getTasbihState() async {
    final p = await prefs;
    final data = p.getString('nursaat_tasbihState');
    if (data == null) {
      return {'currentDhikrId': 'subhanallah-33', 'counts': <String, int>{}};
    }
    return jsonDecode(data) as Map<String, dynamic>;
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
    final data = p.getString('nursaat_userStats');
    if (data == null) return const UserStats();
    return UserStats.fromJson(jsonDecode(data));
  }

  Future<void> saveUserStats(UserStats stats) async {
    final p = await prefs;
    await p.setString('nursaat_userStats', jsonEncode(stats.toJson()));
  }

  // Барлық деректерді тазалау
  Future<void> clearAll() async {
    final p = await prefs;
    final keys = p.getKeys().where((k) => k.startsWith('nursaat_'));
    for (final key in keys) {
      await p.remove(key);
    }
    await _secureStorage.deleteAll();
  }
}
