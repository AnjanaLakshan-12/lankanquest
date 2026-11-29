import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Persists mid-round progress per player and game mode so a student who
/// exits after answering e.g. 5 questions resumes directly at Question 6.
class SavedGameSession {
  const SavedGameSession({
    required this.itemIds,
    required this.currentIndex,
    required this.score,
    required this.difficultyName,
    this.sessionId,
  });

  final List<String> itemIds;
  final int currentIndex;
  final int score;
  final String difficultyName;
  final String? sessionId;

  Map<String, dynamic> toJson() => {
    'itemIds': itemIds,
    'currentIndex': currentIndex,
    'score': score,
    'difficultyName': difficultyName,
    if (sessionId != null) 'sessionId': sessionId,
  };

  factory SavedGameSession.fromJson(Map<String, dynamic> json) {
    return SavedGameSession(
      itemIds: (json['itemIds'] as List<dynamic>? ?? const [])
          .map((e) => e.toString())
          .toList(),
      currentIndex: (json['currentIndex'] as num?)?.toInt() ?? 0,
      score: (json['score'] as num?)?.toInt() ?? 0,
      difficultyName: json['difficultyName'] as String? ?? 'intermediate',
      sessionId: json['sessionId'] as String?,
    );
  }
}

class GameSessionStore {
  GameSessionStore._internal();
  static final GameSessionStore instance = GameSessionStore._internal();
  factory GameSessionStore() => instance;

  static final Map<String, String> _memoryFallback = {};

  String _storageKey(String userId, String modeKey) =>
      'lq_session_${userId.isEmpty ? 'guest' : userId}_$modeKey';

  Future<SavedGameSession?> load({
    required String userId,
    required String modeKey,
  }) async {
    final key = _storageKey(userId, modeKey);
    String? raw;
    try {
      final prefs = await SharedPreferences.getInstance();
      raw = prefs.getString(key);
    } catch (e) {
      debugPrint('GameSessionStore fallback load: $e');
      raw = _memoryFallback[key];
    }
    raw ??= _memoryFallback[key];
    if (raw == null || raw.isEmpty) return null;
    try {
      final decoded = jsonDecode(raw) as Map<String, dynamic>;
      final session = SavedGameSession.fromJson(decoded);
      if (session.itemIds.isEmpty ||
          session.currentIndex <= 0 ||
          session.currentIndex >= session.itemIds.length) {
        return null;
      }
      return session;
    } catch (_) {
      return null;
    }
  }

  Future<void> save({
    required String userId,
    required String modeKey,
    required SavedGameSession session,
  }) async {
    final key = _storageKey(userId, modeKey);
    if (session.currentIndex <= 0 ||
        session.currentIndex >= session.itemIds.length) {
      await clear(userId: userId, modeKey: modeKey);
      return;
    }
    final raw = jsonEncode(session.toJson());
    _memoryFallback[key] = raw;
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(key, raw);
    } catch (e) {
      debugPrint('GameSessionStore fallback save: $e');
    }
  }

  Future<void> clear({
    required String userId,
    required String modeKey,
  }) async {
    final key = _storageKey(userId, modeKey);
    _memoryFallback.remove(key);
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove(key);
    } catch (e) {
      debugPrint('GameSessionStore fallback clear: $e');
    }
  }
}
