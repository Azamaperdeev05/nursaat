import 'package:flutter/material.dart';
import '../models/chat_message.dart';
import '../models/chat_session.dart';
import '../models/user_profile.dart';
import '../database/database_helper.dart';
import '../services/gemini_service.dart';

class ChatProvider extends ChangeNotifier {
  final DatabaseHelper _db = DatabaseHelper.instance;
  List<ChatSession> _chatSessions = [];
  String? _activeChatSessionId;
  bool _isLoading = false;

  List<ChatSession> get chatSessions => _chatSessions;
  String? get activeChatSessionId => _activeChatSessionId;
  bool get isLoading => _isLoading;

  ChatSession? get activeChat {
    if (_activeChatSessionId == null) return null;
    try {
      return _chatSessions.firstWhere((s) => s.id == _activeChatSessionId);
    } catch (_) {
      return null;
    }
  }

  Future<void> init() async {
    _chatSessions = await _db.getChatSessions();
    if (_chatSessions.isEmpty) {
      await startNewChat();
    } else if (_activeChatSessionId == null) {
      _activeChatSessionId = _chatSessions.first.id;
    }
    notifyListeners();
  }

  Future<void> startNewChat() async {
    final newChat = ChatSession(
      id: 'chat-${DateTime.now().millisecondsSinceEpoch}',
      title: 'Жаңа чат',
      messages: [],
      createdAt: DateTime.now().millisecondsSinceEpoch,
    );
    _chatSessions.insert(0, newChat);
    _activeChatSessionId = newChat.id;
    await _db.saveChatSessions(_chatSessions);
    notifyListeners();
  }

  Future<void> deleteChatSession(String id) async {
    _chatSessions.removeWhere((s) => s.id == id);
    if (_activeChatSessionId == id) {
      _activeChatSessionId =
          _chatSessions.isNotEmpty ? _chatSessions.first.id : null;
    }
    await _db.saveChatSessions(_chatSessions);
    notifyListeners();
  }

  void setActiveChatSession(String? id) {
    _activeChatSessionId = id;
    notifyListeners();
  }

  Future<void> sendMessage(String prompt, UserProfile? profile) async {
    // Тексеру
    if (prompt.trim().isEmpty) return;
    if (prompt.length > 2000) {
      // Ұзын хабарламаны қысқарту
      prompt = prompt.substring(0, 2000);
    }
    if (activeChat == null) return;

    _isLoading = true;
    notifyListeners();

    final userMessage = ChatMessage(
      id: 'msg-${DateTime.now().millisecondsSinceEpoch}',
      role: ChatRole.user,
      content: prompt,
      timestamp: DateTime.now().millisecondsSinceEpoch,
    );

    await _addMessage(userMessage);

    if (activeChat!.messages.length == 1) {
      final idx = _chatSessions.indexWhere((s) => s.id == activeChat!.id);
      if (idx != -1) {
        _chatSessions[idx] = ChatSession(
          id: _chatSessions[idx].id,
          title: prompt,
          messages: _chatSessions[idx].messages,
          createdAt: _chatSessions[idx].createdAt,
        );
        await _db.saveChatSessions(_chatSessions);
      }
    }

    try {
      final geminiService = GeminiService();
      final result = await geminiService.getChatResponse(
        activeChat!.messages,
        prompt,
        profile,
      );

      ChatMessage aiMessage;
      if (result.containsKey('error')) {
        aiMessage = ChatMessage(
          id: 'msg-${DateTime.now().millisecondsSinceEpoch}-error',
          role: ChatRole.error,
          content: result['error'] as String,
          timestamp: DateTime.now().millisecondsSinceEpoch,
        );
      } else {
        aiMessage = ChatMessage(
          id: 'ai-${DateTime.now().millisecondsSinceEpoch}',
          role: ChatRole.model,
          content: result,
          timestamp: DateTime.now().millisecondsSinceEpoch,
        );
      }
      await _addMessage(aiMessage);
    } catch (e) {
      final errorMessage = ChatMessage(
        id: 'msg-${DateTime.now().millisecondsSinceEpoch}-error',
        role: ChatRole.error,
        content: 'Қате орын алды. Сәл кейінірек қайталап көріңіз.',
        timestamp: DateTime.now().millisecondsSinceEpoch,
      );
      await _addMessage(errorMessage);
    }

    _isLoading = false;
    notifyListeners();
  }

  Future<void> _addMessage(ChatMessage message) async {
    final idx = _chatSessions.indexWhere((s) => s.id == _activeChatSessionId);
    if (idx == -1) return;

    final session = _chatSessions[idx];
    final updatedMessages = [...session.messages, message];
    _chatSessions[idx] = ChatSession(
      id: session.id,
      title: session.title,
      messages: updatedMessages,
      createdAt: session.createdAt,
    );
    await _db.saveChatSessions(_chatSessions);
    notifyListeners();
  }
}
