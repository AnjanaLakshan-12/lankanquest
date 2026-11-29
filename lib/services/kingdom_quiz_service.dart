import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/kingdom_quiz_model.dart';
import '../models/quest_model.dart';
import '../models/user_model.dart';
import 'game_service.dart';
import 'quest_service.dart';

class KingdomQuizService {
  KingdomQuizService({FirebaseFirestore? firestore}) : _database = firestore;
  final FirebaseFirestore? _database;
  FirebaseFirestore get _db => _database ?? FirebaseFirestore.instance;
  static const pointsPerAnswer = 20;

  String newSessionId() => _db.collection('quizSessions').doc().id;

  /// The receipt and XP are committed together, making retries safe.
  Future<int> complete({
    required String userId,
    required String sessionId,
    required Kingdom? kingdom,
    required int correctAnswers,
  }) async {
    if (userId.isEmpty ||
        userId == 'guest' ||
        correctAnswers < 0 ||
        correctAnswers > 5) {
      throw ArgumentError('A player and a valid quiz score are required.');
    }
    final player = _db.collection('users').doc(userId);
    final receipt = player.collection('quizSessions').doc(sessionId);
    final xp = correctAnswers * pointsPerAnswer;
    final created = await _db.runTransaction<bool>((tx) async {
      final previous = await tx.get(receipt);
      if (previous.exists) return false;
      final profile = await tx.get(player);
      if (!profile.exists) throw StateError('Player profile is missing.');
      final badge = kingdom != null && correctAnswers == 5
          ? player.collection('badges').doc(kingdom.badgeId)
          : null;
      final badgeExists = badge == null ? true : (await tx.get(badge)).exists;
      final total = ((profile.data()?['xp'] as num?)?.toInt() ?? 0) + xp;
      final level = GameService.calculateLevel(total);
      tx.update(player, {
        'xp': total,
        'level': level,
        'levelTitle': UserModel.calculateLevelTitle(level),
      });
      tx.set(receipt, {
        'kingdom': kingdom?.name ?? 'all',
        'correctAnswers': correctAnswers,
        'xp': xp,
        'completedAt': FieldValue.serverTimestamp(),
      });
      if (badge != null && !badgeExists) {
        tx.set(badge, {
          'badgeId': kingdom!.badgeId,
          'unlockedAt': DateTime.now().toIso8601String(),
        });
      }
      return true;
    });
    if (created) QuestService().recordQuestAction(QuestType.kingdomQuiz);
    return xp;
  }
}
