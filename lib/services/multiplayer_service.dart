import 'dart:math';

import 'package:cloud_firestore/cloud_firestore.dart';

import '../data/sri_lanka_locations.dart';
import '../data/difficulty_locations.dart';
import '../data/kingdom_questions.dart';
import '../data/kingdom_difficulty_questions.dart';
import '../models/match_model.dart';
import '../models/difficulty_model.dart';

class MultiplayerService {
  MultiplayerService({FirebaseFirestore? firestore})
    : _firestore = firestore ?? FirebaseFirestore.instance;

  final FirebaseFirestore _firestore;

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
      final pool = [
        ...kingdomQuestions,
        ...kingdomDifficultyQuestions,
      ].where((q) => q.difficulty == difficulty).toList()..shuffle();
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

    final hostPlayer = MatchPlayerModel(
      id: hostId,
      name: hostName,
      score: 0,
      hasAnswered: false,
      joinedAt: DateTime.now(),
    );
    final batch = _firestore.batch();
    batch.set(matchDoc, match.toMap());
    batch.set(matchDoc.collection('players').doc(hostId), hostPlayer.toMap());
    await batch.commit();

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
        .get(const GetOptions(source: Source.server));

    if (query.docs.isEmpty) {
      return null;
    }

    final matchRef = query.docs.first.reference;
    final playerRef = matchRef.collection('players').doc(userId);
    return _firestore.runTransaction((transaction) async {
      final matchDoc = await transaction.get(matchRef);
      final data = matchDoc.data();
      if (data == null) return null;
      final match = MatchModel.fromMap(data, matchDoc.id);
      if (match.status != MatchStatus.waiting) return null;

      final existingPlayer = await transaction.get(playerRef);
      if (!existingPlayer.exists) {
        final player = MatchPlayerModel(
          id: userId,
          name: userName,
          joinedAt: DateTime.now(),
        );
        transaction.set(playerRef, player.toMap());
        transaction.update(matchRef, {
          'rosterVersion': FieldValue.increment(1),
        });
      }
      return match;
    });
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
        .snapshots()
        .map(_readPlayers);
  }

  Future<List<MatchPlayerModel>> loadFinalStandings(String matchId) async {
    final snapshot = await _firestore
        .collection('matches')
        .doc(matchId)
        .collection('players')
        .get(const GetOptions(source: Source.server));
    return _readPlayers(snapshot);
  }

  List<MatchPlayerModel> _readPlayers(
    QuerySnapshot<Map<String, dynamic>> snapshot,
  ) {
    return snapshot.docs
        .map((doc) => MatchPlayerModel.fromMap(doc.data(), doc.id))
        .toList()
      ..sort((a, b) {
        if (a.hasLeft != b.hasLeft) return a.hasLeft ? 1 : -1;
        final scoreOrder = b.score.compareTo(a.score);
        if (scoreOrder != 0) return scoreOrder;
        return a.id.compareTo(b.id);
      });
  }

  /// Host starts match (moves status from 'waiting' to 'playing')
  Future<void> startMatch(String matchId, String userId) async {
    final matchRef = _firestore.collection('matches').doc(matchId);
    await _firestore.runTransaction((transaction) async {
      final data = (await transaction.get(matchRef)).data();
      if (data?['status'] != MatchStatus.waiting.name ||
          data?['hostId'] != userId) {
        return;
      }
      transaction.update(matchRef, {
        'status': MatchStatus.playing.name,
        'currentRound': 1,
      });
    });
  }

  /// Player submits their guess/score for the current round
  Future<void> submitRoundScore({
    required String matchId,
    required String userId,
    required int round,
    required int roundScore,
  }) async {
    final matchRef = _firestore.collection('matches').doc(matchId);
    final playerRef = matchRef.collection('players').doc(userId);

    await _firestore.runTransaction((transaction) async {
      final match = (await transaction.get(matchRef)).data();
      if (match?['status'] != MatchStatus.playing.name ||
          match?['currentRound'] != round) {
        return;
      }
      final data = (await transaction.get(playerRef)).data();
      if (data == null ||
          data['hasLeft'] == true ||
          data['hasAnswered'] == true) {
        return;
      }
      final score = (data['score'] as num?)?.toInt() ?? 0;
      transaction.update(playerRef, {
        'score': score + roundScore,
        'hasAnswered': true,
      });
    });
  }

  /// Advances to next round or marks match as 'completed'
  Future<bool> advanceToNextRound({
    required String matchId,
    required String userId,
    required int currentRound,
    bool allowUnanswered = false,
  }) async {
    final matchRef = _firestore.collection('matches').doc(matchId);
    return _firestore.runTransaction((transaction) async {
      final data = (await transaction.get(matchRef)).data();
      if (data == null) return false;
      final match = MatchModel.fromMap(data, matchId);
      if (match.status != MatchStatus.playing ||
          match.hostId != userId ||
          match.currentRound != currentRound) {
        return false;
      }
      // Join and leave also write the match so roster changes retry this transaction.
      final roster = await matchRef
          .collection('players')
          .get(const GetOptions(source: Source.server));
      final active = roster.docs.where((doc) => doc.data()['hasLeft'] != true);
      if (active.isEmpty) {
        return false;
      }
      for (final player in active) {
        // Read in the transaction so a score arriving as the round closes
        // can be committed first and carried into the standings.
        final score = (await transaction.get(player.reference)).data();
        if (!allowUnanswered && score?['hasAnswered'] != true) return false;
      }

      if (currentRound >= match.totalRounds) {
        transaction.update(matchRef, {'status': MatchStatus.completed.name});
      } else {
        for (final player in active) {
          transaction.update(player.reference, {'hasAnswered': false});
        }
        transaction.update(matchRef, {'currentRound': currentRound + 1});
      }
      return true;
    });
  }

  /// Leave match
  Future<void> leaveMatch({
    required String matchId,
    required String userId,
  }) async {
    final matchRef = _firestore.collection('matches').doc(matchId);
    final playerRef = matchRef.collection('players').doc(userId);
    await _firestore.runTransaction((transaction) async {
      final match = (await transaction.get(matchRef)).data();
      final status = match?['status'];
      if (status != MatchStatus.waiting.name &&
          status != MatchStatus.playing.name) {
        return;
      }
      final player = (await transaction.get(playerRef)).data();
      if (player == null || player['hasLeft'] == true) return;

      final updates = <String, dynamic>{
        'rosterVersion': FieldValue.increment(1),
      };
      if (match?['hostId'] == userId) {
        final roster = await matchRef
            .collection('players')
            .get(const GetOptions(source: Source.server));
        final remaining =
            _readPlayers(roster)
                .where((player) => player.id != userId && !player.hasLeft)
                .toList()
              ..sort((a, b) => a.joinedAt.compareTo(b.joinedAt));
        if (remaining.isEmpty) {
          updates['status'] = MatchStatus.cancelled.name;
        } else {
          updates['hostId'] = remaining.first.id;
          updates['hostName'] = remaining.first.name;
        }
      }

      if (status == MatchStatus.waiting.name) {
        transaction.delete(playerRef);
      } else {
        transaction.update(playerRef, {'hasLeft': true});
      }
      transaction.update(matchRef, updates);
    });
  }
}
