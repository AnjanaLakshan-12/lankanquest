import 'dart:async';

import 'package:firebase_auth/firebase_auth.dart' hide AuthProvider;
import 'package:flutter_test/flutter_test.dart';
import 'package:lankanquest/state/auth_provider.dart';
import 'package:lankanquest/models/user_model.dart';
import 'package:lankanquest/services/auth_service.dart';
import 'package:lankanquest/services/game_service.dart';

class _User implements User {
  @override
  String get uid => 'test-user';
  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _AuthService implements AuthService {
  final events = StreamController<User?>();
  final profile = Completer<UserModel?>();
  final updates = StreamController<UserModel?>();
  final discoveries = StreamController<Set<String>>();
  @override
  Stream<User?> get authStateChanges => events.stream;
  @override
  Future<UserModel?> getUserProfile(String uid) => profile.future;
  @override
  Stream<UserModel?> watchUserProfile(String uid) => updates.stream;
  @override
  Stream<Set<String>> watchDiscoveries(String uid) => discoveries.stream;
  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

void main() {
  test(
    'saved progress updates live and discoveries clear on sign-out',
    () async {
      final service = _AuthService();
      final provider = AuthProvider(authService: service);
      final user = UserModel(
        id: 'test-user',
        name: 'Test',
        email: 'test@example.com',
        createdAt: DateTime(2026),
      );
      service.profile.complete(user);
      service.events.add(_User());
      await Future<void>.delayed(Duration.zero);
      service.updates.add(user.copyWith(xp: 120));
      service.discoveries.add({'sigiriya'});
      await Future<void>.delayed(Duration.zero);
      expect(provider.currentUser?.xp, 120);
      expect(GameService.isDiscovered('sigiriya'), isTrue);
      service.events.add(null);
      await Future<void>.delayed(Duration.zero);
      expect(provider.currentUser, isNull);
      expect(GameService.discoveredLocationIds, isEmpty);
      expect(service.updates.hasListener, isFalse);
      expect(service.discoveries.hasListener, isFalse);
      provider.dispose();
      await service.events.close();
      await service.updates.close();
      await service.discoveries.close();
    },
  );
  test(
    'profile permission failure is handled during session restoration',
    () async {
      final service = _AuthService();
      final provider = AuthProvider(authService: service);
      service.events.add(_User());
      await Future<void>.delayed(Duration.zero);
      service.profile.completeError(
        FirebaseException(plugin: 'cloud_firestore', code: 'permission-denied'),
      );
      await Future<void>.delayed(Duration.zero);
      expect(provider.isAuthenticated, isFalse);
      expect(provider.errorMessage, contains('administrator'));
      provider.dispose();
      await service.events.close();
    },
  );

  test('late profile result does not restore a signed-out session', () async {
    final service = _AuthService();
    final provider = AuthProvider(authService: service);
    service.events.add(_User());
    await Future<void>.delayed(Duration.zero);
    service.events.add(null);
    await Future<void>.delayed(Duration.zero);
    service.profile.complete(
      UserModel(
        id: 'test-user',
        name: 'Test',
        email: 'test@example.com',
        createdAt: DateTime(2026),
      ),
    );
    await Future<void>.delayed(Duration.zero);
    expect(provider.isAuthenticated, isFalse);
    provider.dispose();
    expect(service.events.hasListener, isFalse);
    await service.events.close();
  });
}
