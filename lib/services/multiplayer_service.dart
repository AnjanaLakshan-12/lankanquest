import 'dart:math';

import 'package:cloud_firestore/cloud_firestore.dart';

import '../data/sri_lanka_locations.dart';
import '../data/difficulty_locations.dart';
import '../data/kingdom_questions.dart';
import '../data/kingdom_difficulty_questions.dart';
import '../models/match_model.dart';
import '../models/difficulty_model.dart';

class MultiplayerService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  /// Generates a unique 6-character room code (e.g. "LQ4821")
  String generateRoomCode() {
    const chars = 'ABCDEFGHJKLMNPQRSTUVWXYZ23456789';
    final random = Random();
    final buffer = StringBuffer('LQ');
    for (int i = 0; i < 4; i++) {
      buffer.write(chars[random.nextInt(chars.length)]);
    }
    return buffer.toString();
  }

  /// Host creates a new multiplayer room
  Future<MatchModel> createMatch({
    required String hostId,
    required String hostName,
    required int totalRounds,
    required String category,
    String gameMode = 'map',
    Difficulty difficulty = Difficulty.intermediate,
  }) async {
    final roomCode = generateRoomCode();
    final matchDoc = _firestore.collection('matches').doc();

    final List<String> selectedIds;
    if (gameMode == 'kingdomQuiz') {
      final pool = [...kingdomQuestions, ...kingdomDifficultyQuestions]
          .where((q) => q.difficulty == difficulty)
          .toList()
        ..shuffle();
      selectedIds = pool
          .take(totalRounds.clamp(1, pool.length))
          .map((q) => q.id)
          .toList();
    } else {
      final shuffledLocations = locationsForDifficulty(
        sriLankaLocations,
        difficulty,
      );
      selectedIds = shuffledLocations
          .take(totalRounds.clamp(1, sriLankaLocations.length))
          .map((loc) => loc.id)
          .toList();
    }

    final match = MatchModel(
      id: matchDoc.id,
      roomCode: roomCode,
      hostId: hostId,
      hostName: hostName,
      category: category,
      gameMode: gameMode,
      difficulty: difficulty,
      totalRounds: totalRounds,
      currentRound: 1,
      status: MatchStatus.waiting,
      locationIds: selectedIds,
      createdAt: DateTime.now(),
    );

    // 1. Create Match document
    await matchDoc.set(match.toMap());

    // 2. Add Host as Player #1 in players subcollection
    final hostPlayer = MatchPlayerModel(
      id: hostId,
      name: hostName,
      score: 0,
      hasAnswered: false,
      joinedAt: DateTime.now(),
    );
    await matchDoc.collection('players').doc(hostId).set(hostPlayer.toMap());

    return match;
  }

  /// Guest joins match with a 6-character room code
  Future<MatchModel?> joinMatchWithCode({
    required String roomCode,
    required String userId,
    required String userName,
  }) async {
    final query = await _firestore
        .collection('matches')
        .where('roomCode', isEqualTo: roomCode.trim().toUpperCase())
        .where('status', isEqualTo: 'waiting')
        .limit(1)
        .get();

    if (query.docs.isEmpty) {
      return null;
    }

    final matchDoc = query.docs.first;
    final match = MatchModel.fromMap(matchDoc.data(), matchDoc.id);

    // Add Player to match players subcollection
    final player = MatchPlayerModel(
      id: userId,
      name: userName,
      score: 0,
      hasAnswered: false,
      joinedAt: DateTime.now(),
    );

    await matchDoc.reference
        .collection('players')
        .doc(userId)
        .set(player.toMap());

    return match;
  }

  /// Stream of real-time match state
  Stream<MatchModel?> streamMatch(String matchId) {
    return _firestore
        .collection('matches')
        .doc(matchId)
        .snapshots()
        .map(
          (doc) => doc.exists ? MatchModel.fromMap(doc.data()!, doc.id) : null,
        );
  }

  /// Stream of players in the match lobby / live scoreboard
  Stream<List<MatchPlayerModel>> streamMatchPlayers(String matchId) {
    return _firestore
        .collection('matches')
        .doc(matchId)
        .collection('players')
        .orderBy('score', descending: true)
        .snapshots()
        .map(
          (snapshot) => snapshot.docs
              .map((doc) => MatchPlayerModel.fromMap(doc.data(), doc.id))
              .toList(),
        );
  }

  /// Host starts match (moves status from 'waiting' to 'playing')
  Future<void> startMatch(String matchId) async {
    await _firestore.collection('matches').doc(matchId).update({
      'status': MatchStatus.playing.name,
      'currentRound': 1,
    });
  }

  /// Player submits their guess/score for the current round
  Future<void> submitRoundScore({
    required String matchId,
    required String userId,
    required int roundScore,
  }) async {
    final playerRef = _firestore
        .collection('matches')
        .doc(matchId)
        .collection('players')
        .doc(userId);

    await _firestore.runTransaction((transaction) async {
      final snapshot = await transaction.get(playerRef);
      if (snapshot.exists) {
        final currentScore = (snapshot.data()?['score'] as num?)?.toInt() ?? 0;
        transaction.update(playerRef, {
          'score': currentScore + roundScore,
          'hasAnswered': true,
        });
      }
    });
  }

  /// Advances to next round or marks match as 'completed'
  Future<void> advanceToNextRound({
    required String matchId,
    required int currentRound,
    required int totalRounds,
  }) async {
    final matchRef = _firestore.collection('matches').doc(matchId);

    if (currentRound >= totalRounds) {
      // Game Over
      await matchRef.update({'status': MatchStatus.completed.name});
    } else {
      // Reset players hasAnswered flag for next round
      final playersSnapshot = await matchRef.collection('players').get();
      final batch = _firestore.batch();
      for (final doc in playersSnapshot.docs) {
        batch.update(doc.reference, {'hasAnswered': false});
      }
      batch.update(matchRef, {'currentRound': currentRound + 1});
      await batch.commit();
    }
  }

  /// Leave match
  Future<void> leaveMatch({
    required String matchId,
    required String userId,
  }) async {
    await _firestore
        .collection('matches')
        .doc(matchId)
        .collection('players')
        .doc(userId)
        .delete();
  }
}
