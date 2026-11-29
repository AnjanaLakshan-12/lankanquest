import 'dart:async';

import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/user_model.dart';
import '../models/difficulty_model.dart';
import '../services/auth_service.dart';
import '../services/adaptive_ai_service.dart';
import '../services/game_service.dart';
import '../services/badge_service.dart';
import '../services/quest_service.dart';

class AuthProvider extends ChangeNotifier {
  final AuthService _authService;

  UserModel? _currentUser;
  bool _isLoading = false;
  String? _errorMessage;
  StreamSubscription<User?>? _authSubscription;
  StreamSubscription<UserModel?>? _profileSubscription;
  StreamSubscription<Set<String>>? _discoveriesSubscription;
  bool _disposed = false;
  int _authRevision = 0;

  UserModel? get currentUser => _currentUser;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  bool get isAuthenticated => _currentUser != null;

  AuthProvider({AuthService? authService})
    : _authService = authService ?? AuthService() {
    _listenToAuthChanges();
  }

  void _listenToAuthChanges() {
    _authSubscription = _authService.authStateChanges.listen(
      (User? firebaseUser) async {
        final revision = ++_authRevision;
        await _profileSubscription?.cancel();
        await _discoveriesSubscription?.cancel();
        if (_disposed || revision != _authRevision) return;
        GameService.discoveredLocationIds.clear();
        BadgeService.unlockedBadgeIds.clear();
        QuestService().resetSession();
        AdaptiveAiService.resetSession();
        try {
          final profile = firebaseUser == null
              ? null
              : await _authService
                    .getUserProfile(firebaseUser.uid)
                    .timeout(const Duration(seconds: 20));
          if (_disposed || revision != _authRevision) return;
          _currentUser = profile;
          if (firebaseUser != null) {
            _profileSubscription = _authService
                .watchUserProfile(firebaseUser.uid)
                .listen(
                  (updated) {
                    if (_disposed || revision != _authRevision) return;
                    _currentUser = updated;
                    notifyListeners();
                  },
                  onError: (Object error) {
                    if (_disposed || revision != _authRevision) return;
                    _errorMessage = 'Progress could not be refreshed. Check your connection.';
                    notifyListeners();
                  },
                );
            _discoveriesSubscription = _authService
                .watchDiscoveries(firebaseUser.uid)
                .listen(
                  (ids) {
                    if (_disposed || revision != _authRevision) return;
                    GameService.discoveredLocationIds
                      ..clear()
                      ..addAll(ids);
                    notifyListeners();
                  },
                  onError: (Object error) {
                    if (_disposed || revision != _authRevision) return;
                    _errorMessage = 'Saved discoveries could not be loaded.';
                    notifyListeners();
                  },
                );
          }
        } catch (error) {
          if (_disposed || revision != _authRevision) return;
          _currentUser = null;
          _errorMessage =
              error is FirebaseException && error.code == 'permission-denied'
              ? 'Your profile could not be accessed. Please contact the app administrator.'
              : 'Unable to load your profile. Check your connection and sign in again.';
          debugPrint('Profile restoration failed: $error');
        }
        notifyListeners();
      },
      onError: (Object error) {
        if (_disposed) return;
        _errorMessage = 'Unable to restore your session. Please sign in again.';
        notifyListeners();
      },
    );
  }

  @override
  void dispose() {
    _disposed = true;
    _authSubscription?.cancel();
    _profileSubscription?.cancel();
    _discoveriesSubscription?.cancel();
    super.dispose();
  }

  Future<bool> register({
    required String name,
    required String email,
    required String password,
    Difficulty? startingDifficulty,
  }) async {
    _setLoading(true);
    try {
      _currentUser = await _authService.registerWithEmailPassword(
        name: name,
        email: email,
        password: password,
        startingDifficulty: startingDifficulty,
      );
      _errorMessage = null;
      _setLoading(false);
      return true;
    } on FirebaseAuthException catch (e) {
      _errorMessage = _getReadableAuthErrorMessage(e.code);
      _setLoading(false);
      return false;
    } on FirebaseException catch (e) {
      _errorMessage = e.code == 'permission-denied'
          ? 'Your sign-in was created, but the app could not save your player profile. Try signing in with the same email and password.'
          : 'Your sign-in was created, but profile setup failed. Try signing in to finish setup.';
      _setLoading(false);
      return false;
    } catch (e) {
      _errorMessage = 'Account setup failed. Please try again.';
      _setLoading(false);
      return false;
    }
  }

  Future<bool> login({required String email, required String password}) async {
    _setLoading(true);
    try {
      _currentUser = await _authService.loginWithEmailPassword(
        email: email,
        password: password,
      );
      _errorMessage = null;
      _setLoading(false);
      return true;
    } on FirebaseAuthException catch (e) {
      _errorMessage = _getReadableAuthErrorMessage(e.code);
      _setLoading(false);
      return false;
    } on FirebaseException catch (e) {
      _errorMessage = e.code == 'permission-denied'
          ? 'Signed in, but the app could not access your player profile. Please contact support.'
          : 'Signed in, but your player profile could not be loaded. Try again.';
      _setLoading(false);
      return false;
    } catch (e) {
      _errorMessage = 'Could not finish signing in. Please try again.';
      _setLoading(false);
      return false;
    }
  }

  Future<bool> sendPasswordResetEmail(String email) async {
    _errorMessage = null;
    _setLoading(true);
    try {
      await _authService.sendPasswordResetEmail(email);
      return true;
    } on FirebaseAuthException catch (error) {
      if (error.code == 'user-not-found') return true;
      _errorMessage = switch (error.code) {
        'invalid-email' => 'Please enter a valid email address.',
        'network-request-failed' => 'Check your connection and try again.',
        'too-many-requests' =>
          'Too many reset requests. Please wait and try again.',
        _ => 'Could not request a reset link. Please try again.',
      };
      return false;
    } finally {
      _setLoading(false);
    }
  }

  Future<bool> signInAsGuest() async {
    _setLoading(true);
    try {
      _currentUser = await _authService.signInAsGuest();
      _errorMessage = null;
      _setLoading(false);
      return true;
    } on FirebaseAuthException catch (e) {
      _errorMessage = _getReadableAuthErrorMessage(e.code);
      _setLoading(false);
      return false;
    } catch (e) {
      _errorMessage = 'Unable to connect. Check your connection and try again.';
      _setLoading(false);
      return false;
    }
  }

  /// Sign in using Google Account
  Future<bool> signInWithGoogle() async {
    _setLoading(true);
    try {
      _currentUser = await _authService.signInWithGoogle();
      _errorMessage = null;
      _setLoading(false);
      return true;
    } on FirebaseAuthException catch (e) {
      if (e.code == 'ERROR_ABORTED_BY_USER') {
        _errorMessage = null;
      } else {
        _errorMessage = _getReadableAuthErrorMessage(e.code);
      }
      _setLoading(false);
      return false;
    } catch (e) {
      _errorMessage =
          'Google sign-in was canceled or failed. Please try again.';
      _setLoading(false);
      return false;
    }
  }

  /// Update student profile (name, title, avatar)
  Future<bool> updateProfile({
    required String name,
    required String levelTitle,
    required String avatarId,
  }) async {
    if (_currentUser == null) return false;
    _setLoading(true);
    try {
      await _authService.updateProfile(
        uid: _currentUser!.id,
        name: name,
        levelTitle: levelTitle,
        avatarId: avatarId,
      );
      _currentUser = _currentUser!.copyWith(
        name: name.trim(),
        levelTitle: levelTitle.trim(),
        avatarId: avatarId,
      );
      _setLoading(false);
      notifyListeners();
      return true;
    } catch (_) {
      _setLoading(false);
      return false;
    }
  }

  Future<void> logout() async {
    _setLoading(true);
    await _authService.signOut();
    _currentUser = null;
    _setLoading(false);
  }

  Future<bool> saveLearning(LearningProfile learning) async {
    final user = _currentUser;
    if (user == null) return false;
    try {
      await _authService.saveLearning(user.id, learning);
      if (!_disposed && _currentUser?.id == user.id) {
        _currentUser = _currentUser!.copyWith(learning: learning);
        notifyListeners();
      }
      return true;
    } catch (_) {
      return false;
    }
  }

  Future<void> recordGameResult(
    GameMode game,
    Difficulty difficulty,
    bool correct,
  ) async {
    final user = _currentUser;
    if (user == null) return;
    try {
      await _authService.recordGameResult(user.id, game, difficulty, correct);
    } catch (error) {
      debugPrint('Difficulty progress could not be saved: $error');
    }
  }

  /// Persist an episode reward once, even if its sheet is opened again.
  Future<int> awardPodcastXp(String episodeId, int reward) async {
    final user = _currentUser;
    if (user == null || reward <= 0 || episodeId.isEmpty) return 0;
    final firestore = FirebaseFirestore.instance;
    final ref = firestore.collection('users').doc(user.id);
    final earned = await firestore.runTransaction<int>((transaction) async {
      final snapshot = await transaction.get(ref);
      final data = snapshot.data();
      if (data == null) return 0;
      final completed = List<String>.from(data['completedPodcastIds'] ?? []);
      if (completed.contains(episodeId)) return 0;
      final xp = ((data['xp'] as num?)?.toInt() ?? 0) + reward;
      final level = GameService.calculateLevel(xp);
      transaction.update(ref, {
        'xp': xp,
        'level': level,
        'levelTitle': UserModel.calculateLevelTitle(level),
        'completedPodcastIds': [...completed, episodeId],
      });
      return reward;
    });
    final refreshed = await _authService.getUserProfile(user.id);
    if (_currentUser?.id == user.id && refreshed != null) {
      _currentUser = refreshed;
      notifyListeners();
    }
    return earned;
  }

  void _setLoading(bool value) {
    _isLoading = value;
    notifyListeners();
  }

  String _getReadableAuthErrorMessage(String code) {
    switch (code) {
      case 'user-not-found':
      case 'wrong-password':
      case 'invalid-credential':
        return 'Check your email and password, or tap Forgot password.';
      case 'email-already-in-use':
        return 'An account already exists with this email address.';
      case 'invalid-email':
        return 'Please enter a valid email address.';
      case 'network-request-failed':
        return 'Unable to connect. Check your connection and try again.';
      case 'weak-password':
        return 'Password should be at least 6 characters.';
      default:
        return 'We could not sign you in. Please try again.';
    }
  }
}
