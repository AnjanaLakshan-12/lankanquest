import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:google_sign_in/google_sign_in.dart';

import '../models/user_model.dart';
import '../models/difficulty_model.dart';

class AuthService {
  AuthService({FirebaseAuth? auth, FirebaseFirestore? firestore})
    : _injectedAuth = auth,
      _injectedFirestore = firestore;
  final FirebaseAuth? _injectedAuth;
  final FirebaseFirestore? _injectedFirestore;
  FirebaseAuth get _auth => _injectedAuth ?? FirebaseAuth.instance;
  FirebaseFirestore get _firestore =>
      _injectedFirestore ?? FirebaseFirestore.instance;
  final GoogleSignIn _googleSignIn = GoogleSignIn();

  /// Stream of authentication state (logged in or logged out)
  Stream<User?> get authStateChanges => _auth.authStateChanges();

  /// Currently logged in Firebase User
  User? get currentUser => _auth.currentUser;

  /// Register a new student with Email & Password
  Future<UserModel> registerWithEmailPassword({
    required String name,
    required String email,
    required String password,
    Difficulty? startingDifficulty,
  }) async {
    final userCredential = await _auth.createUserWithEmailAndPassword(
      email: email.trim(),
      password: password,
    );

    final firebaseUser = userCredential.user!;

    final newUser = UserModel(
      learning: LearningProfile.newPlayer(
        startingLevel: startingDifficulty ?? Difficulty.beginner,
        choiceMade: startingDifficulty != null,
      ),
      id: firebaseUser.uid,
      name: name.trim(),
      email: firebaseUser.email ?? email.trim(),
      xp: 0,
      level: 1,
      levelTitle: 'Explorer',
      streak: 1,
      avatarId: 'avatar_scout',
      createdAt: DateTime.now(),
    );

    await _firestore
        .collection('users')
        .doc(firebaseUser.uid)
        .set(newUser.toMap());

    return newUser;
  }

  Future<void> sendPasswordResetEmail(String email) =>
      _auth.sendPasswordResetEmail(email: email.trim());

  /// Sign in with Email & Password
  Future<UserModel> loginWithEmailPassword({
    required String email,
    required String password,
  }) async {
    final userCredential = await _auth.signInWithEmailAndPassword(
      email: email.trim(),
      password: password,
    );

    final firebaseUser = userCredential.user!;
    final userProfile = await getUserProfile(firebaseUser.uid);

    if (userProfile != null) {
      return userProfile;
    }

    // Fallback if profile doesn't exist yet
    final profileEmail = firebaseUser.email ?? email.trim();
    final defaultUser = UserModel(
      learning: const LearningProfile.newPlayer(),
      id: firebaseUser.uid,
      name: profileEmail.split('@').first,
      email: profileEmail,
      avatarId: 'avatar_scout',
      createdAt: DateTime.now(),
    );
    await _firestore
        .collection('users')
        .doc(firebaseUser.uid)
        .set(defaultUser.toMap());
    return defaultUser;
  }

  /// Signs in anonymously and reuses the guest's saved profile if available.
  Future<UserModel> signInAsGuest() async {
    final userCredential = await _auth.signInAnonymously();
    final firebaseUser = userCredential.user!;

    final existingProfile = await getUserProfile(firebaseUser.uid);
    if (existingProfile != null) {
      return existingProfile;
    }

    final guestUser = UserModel(
      learning: const LearningProfile.newPlayer(),
      id: firebaseUser.uid,
      name: 'Guest Explorer',
      email: 'guest@lankaquest.lk',
      xp: 0,
      level: 1,
      levelTitle: 'Explorer',
      streak: 1,
      avatarId: 'avatar_scout',
      createdAt: DateTime.now(),
    );

    await _firestore
        .collection('users')
        .doc(firebaseUser.uid)
        .set(guestUser.toMap());

    return guestUser;
  }

  /// Fetch user profile from Cloud Firestore
  Future<UserModel?> getUserProfile(String uid) async {
    final docSnapshot = await _firestore.collection('users').doc(uid).get();
    if (docSnapshot.exists && docSnapshot.data() != null) {
      return UserModel.fromMap(docSnapshot.data()!, docSnapshot.id);
    }
    return null;
  }

  Stream<UserModel?> watchUserProfile(String uid) =>
      _firestore.collection('users').doc(uid).snapshots().map((snapshot) {
        final data = snapshot.data();
        return data == null ? null : UserModel.fromMap(data, uid);
      });

  Stream<Set<String>> watchDiscoveries(String uid) => _firestore
      .collection('users')
      .doc(uid)
      .collection('discoveries')
      .snapshots()
      .map((snapshot) => snapshot.docs.map((doc) => doc.id).toSet());

  /// Update student profile (name, title, avatar)
  Future<void> updateProfile({
    required String uid,
    required String name,
    required String levelTitle,
    required String avatarId,
  }) async {
    await _firestore.collection('users').doc(uid).update({
      'name': name.trim(),
      'levelTitle': levelTitle.trim(),
      'avatarId': avatarId,
    });
  }

  /// Sign in using Google Account
  Future<UserModel> signInWithGoogle() async {
    final GoogleSignInAccount? googleUser = await _googleSignIn.signIn();
    if (googleUser == null) {
      throw FirebaseAuthException(
        code: 'ERROR_ABORTED_BY_USER',
        message: 'Sign in aborted by user',
      );
    }

    final GoogleSignInAuthentication googleAuth =
        await googleUser.authentication;

    final OAuthCredential credential = GoogleAuthProvider.credential(
      accessToken: googleAuth.accessToken,
      idToken: googleAuth.idToken,
    );

    final UserCredential userCredential = await _auth.signInWithCredential(
      credential,
    );
    final User firebaseUser = userCredential.user!;

    final existingProfile = await getUserProfile(firebaseUser.uid);
    if (existingProfile != null) {
      return existingProfile;
    }

    final newGoogleUser = UserModel(
      learning: const LearningProfile.newPlayer(),
      id: firebaseUser.uid,
      name: firebaseUser.displayName ?? googleUser.displayName ?? 'Explorer',
      email: firebaseUser.email ?? googleUser.email,
      xp: 0,
      level: 1,
      levelTitle: 'Explorer',
      streak: 1,
      avatarId: 'avatar_scout',
      createdAt: DateTime.now(),
    );

    await _firestore
        .collection('users')
        .doc(firebaseUser.uid)
        .set(newGoogleUser.toMap());

    return newGoogleUser;
  }

  /// Sign out
  Future<void> saveLearning(String uid, LearningProfile learning) => _firestore
      .collection('users')
      .doc(uid)
      .update({'learning': learning.toMap()});

  Future<void> recordGameResult(
    String uid,
    GameMode game,
    Difficulty difficulty,
    bool correct,
  ) async {
    final ref = _firestore.collection('users').doc(uid);
    await _firestore.runTransaction((tx) async {
      final snapshot = await tx.get(ref);
      if (!snapshot.exists) return;
      final learning = UserModel.fromMap(snapshot.data()!, uid).learning;
      if (learning.forGame(game) != difficulty) return;
      final results = [...?learning.recentResults[game], correct];
      tx.update(ref, {
        'learning': learning
            .copyWith(
              recentResults: {
                ...learning.recentResults,
                game: results
                    .skip(results.length > 5 ? results.length - 5 : 0)
                    .toList(),
              },
            )
            .toMap(),
      });
    });
  }

  Future<void> signOut() async {
    try {
      await _googleSignIn.signOut();
    } catch (_) {}
    await _auth.signOut();
  }
}
