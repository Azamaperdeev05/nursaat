import 'dart:convert';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

class SecureStorageService {
  static final SecureStorageService _instance = SecureStorageService._();
  factory SecureStorageService() => _instance;
  SecureStorageService._();

  final FlutterSecureStorage _storage = const FlutterSecureStorage(
    aOptions: AndroidOptions(encryptedSharedPreferences: true),
    iOptions: IOSOptions(
      accessibility: KeychainAccessibility.first_unlock_this_device,
    ),
  );

  // API кілтін сақтау
  Future<void> saveApiKey(String key) async {
    await _storage.write(key: 'api_key', value: key);
  }

  Future<String?> getApiKey() async {
    return await _storage.read(key: 'api_key');
  }

  // Пайдаланушы профилін сақтау
  Future<void> saveUserProfile(Map<String, dynamic> profile) async {
    await _storage.write(key: 'user_profile', value: jsonEncode(profile));
  }

  Future<Map<String, dynamic>?> getUserProfile() async {
    final data = await _storage.read(key: 'user_profile');
    if (data == null) return null;
    return jsonDecode(data) as Map<String, dynamic>;
  }

  // Чат хабарламаларын сақтау
  Future<void> saveChatSessions(List<Map<String, dynamic>> sessions) async {
    await _storage.write(key: 'chat_sessions', value: jsonEncode(sessions));
  }

  Future<List<Map<String, dynamic>>> getChatSessions() async {
    final data = await _storage.read(key: 'chat_sessions');
    if (data == null) return [];
    final list = jsonDecode(data) as List<dynamic>;
    return list.cast<Map<String, dynamic>>();
  }

  // Барлық деректерді тазалау
  Future<void> clearAll() async {
    await _storage.deleteAll();
  }
}
