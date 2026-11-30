import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';

import '../data/heritage_podcasts.dart';
import '../data/sri_lanka_locations.dart';
import '../models/location_model.dart';
import '../models/podcast_model.dart';

/// Loads bundled locations and podcasts, then syncs them for signed-in players.
class DiscoveryContentService extends ChangeNotifier {
  DiscoveryContentService._internal() {
    _initData();
  }

  static final DiscoveryContentService instance =
      DiscoveryContentService._internal();
  factory DiscoveryContentService() => instance;

  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  List<LocationModel> _locations = [];
  List<PodcastEpisodeModel> _podcasts = [];

  bool _isInitialized = false;
  bool _isSyncing = false;
  bool _isCloudConnected = false;
  DateTime? _lastSyncTime;
  String? _syncStatusMessage;

  StreamSubscription<QuerySnapshot<Map<String, dynamic>>>? _locationsSub;
  StreamSubscription<QuerySnapshot<Map<String, dynamic>>>? _podcastsSub;
  StreamSubscription<User?>? _authSub;

  List<LocationModel> get locations =>
      _locations.isNotEmpty ? _locations : defaultStarterLocations;

  List<PodcastEpisodeModel> get podcasts => _podcasts
      .where((episode) => episode.audioUrl?.trim().isNotEmpty ?? false)
      .toList();

  bool get isSyncing => _isSyncing;
  bool get isCloudConnected => _isCloudConnected;
  DateTime? get lastSyncTime => _lastSyncTime;
  String? get syncStatusMessage => _syncStatusMessage;
  int get locationsCount => locations.length;
  int get podcastsCount => podcasts.length;

  void _initData() {
    if (_isInitialized) return;
    _isInitialized = true;

    _locations = List.of(defaultStarterLocations);
    _podcasts = List.of(defaultStarterPodcasts);

    _authSub = FirebaseAuth.instance.authStateChanges().listen((user) {
      if (user != null) {
        startSync();
      } else {
        _locationsSub?.cancel();
        _podcastsSub?.cancel();
        _isCloudConnected = false;
        _isSyncing = false;
        _locations = List.of(defaultStarterLocations);
        _podcasts = List.of(defaultStarterPodcasts);
        notifyListeners();
      }
    });
  }

  /// Start real-time Firestore listeners for locations and podcasts
  void startSync() {
    try {
      _isSyncing = true;
      notifyListeners();

      _locationsSub?.cancel();
      _locationsSub = _firestore
          .collection('locations')
          .snapshots()
          .listen(
            (snapshot) {
              if (snapshot.docs.isNotEmpty) {
                final cloudList = snapshot.docs.map((doc) {
                  return LocationModel.fromMap(doc.data(), doc.id);
                }).toList();

                _locations = cloudList;
                _isCloudConnected = true;
                _lastSyncTime = DateTime.now();
                _syncStatusMessage =
                    'Synced ${cloudList.length} sites from cloud';
                debugPrint(
                  '🌿 [DiscoveryContentService] Synced ${_locations.length} locations from Cloud Firestore',
                );
              } else {
                _locations = List.of(defaultStarterLocations);
              }
              _isSyncing = false;
              notifyListeners();
            },
            onError: (e) {
              debugPrint(
                '⚠️ [DiscoveryContentService] Locations sync error (using offline fallback): $e',
              );
              _locations = List.of(defaultStarterLocations);
              _isSyncing = false;
              _isCloudConnected = false;
              _syncStatusMessage = 'Offline cache active';
              notifyListeners();
            },
          );

      _podcastsSub?.cancel();
      _podcastsSub = _firestore
          .collection('podcasts')
          .snapshots()
          .listen(
            (snapshot) {
              if (snapshot.docs.isNotEmpty) {
                final cloudPodcasts = snapshot.docs.map((doc) {
                  return PodcastEpisodeModel.fromMap(doc.data(), doc.id);
                }).toList();

                _podcasts = cloudPodcasts;
                _isCloudConnected = true;
                _lastSyncTime = DateTime.now();
                debugPrint(
                  '🎧 [DiscoveryContentService] Synced ${_podcasts.length} podcasts from Cloud Firestore',
                );
              } else {
                _podcasts = List.of(defaultStarterPodcasts);
              }
              _isSyncing = false;
              notifyListeners();
            },
            onError: (e) {
              debugPrint(
                '⚠️ [DiscoveryContentService] Podcasts sync error (using offline fallback): $e',
              );
              _podcasts = List.of(defaultStarterPodcasts);
              _isSyncing = false;
              notifyListeners();
            },
          );
    } catch (e) {
      debugPrint('⚠️ [DiscoveryContentService] Init exception: $e');
      _locations = List.of(defaultStarterLocations);
      _podcasts = List.of(defaultStarterPodcasts);
      _isSyncing = false;
      notifyListeners();
    }
  }

  /// Merges the bundled locations and podcasts into Firestore.
  Future<int> seedInitialContentToFirestore() async {
    _isSyncing = true;
    _syncStatusMessage = 'Seeding starter dataset to Cloud Firestore...';
    notifyListeners();

    int totalUploaded = 0;
    try {
      final batch = _firestore.batch();

      for (final loc in defaultStarterLocations) {
        final docRef = _firestore.collection('locations').doc(loc.id);
        batch.set(docRef, loc.toMap(), SetOptions(merge: true));
        totalUploaded++;
      }

      for (final pod in defaultStarterPodcasts) {
        final docRef = _firestore.collection('podcasts').doc(pod.id);
        batch.set(docRef, pod.toMap(), SetOptions(merge: true));
        totalUploaded++;
      }

      await batch.commit();

      _isCloudConnected = true;
      _lastSyncTime = DateTime.now();
      _syncStatusMessage =
          'Successfully seeded $totalUploaded items to Cloud Firestore!';
      debugPrint(
        '🚀 [DiscoveryContentService] Seeded $totalUploaded items to Firestore',
      );
      _isSyncing = false;
      notifyListeners();
      return totalUploaded;
    } catch (e) {
      debugPrint('❌ [DiscoveryContentService] Error seeding to Firestore: $e');
      _syncStatusMessage = 'Seeding failed: $e';
      _isSyncing = false;
      notifyListeners();
      rethrow;
    }
  }

  /// Manually force a refresh from Cloud Firestore
  Future<void> refreshFromCloud() async {
    _isSyncing = true;
    notifyListeners();
    try {
      final locSnap = await _firestore.collection('locations').get();
      if (locSnap.docs.isNotEmpty) {
        _locations = locSnap.docs
            .map((doc) => LocationModel.fromMap(doc.data(), doc.id))
            .toList();
        _isCloudConnected = true;
      }

      final podSnap = await _firestore.collection('podcasts').get();
      if (podSnap.docs.isNotEmpty) {
        _podcasts = podSnap.docs
            .map((doc) => PodcastEpisodeModel.fromMap(doc.data(), doc.id))
            .toList();
        _isCloudConnected = true;
      }

      _lastSyncTime = DateTime.now();
      _syncStatusMessage = 'Refreshed from cloud successfully.';
    } catch (e) {
      debugPrint('⚠️ [DiscoveryContentService] Refresh error: $e');
      _syncStatusMessage = 'Refresh failed (using offline cache)';
    } finally {
      _isSyncing = false;
      notifyListeners();
    }
  }

  /// Find a location by its ID (checking synced locations first, then fallback)
  LocationModel? findLocationById(String id) {
    try {
      return locations.firstWhere((loc) => loc.id == id);
    } catch (_) {
      return null;
    }
  }

  /// Get all podcast episodes belonging to a specific location
  List<PodcastEpisodeModel> getPodcastsForLocation(String locationId) {
    return podcasts.where((p) => p.locationId == locationId).toList();
  }

  @override
  void dispose() {
    _authSub?.cancel();
    _locationsSub?.cancel();
    _podcastsSub?.cancel();
    super.dispose();
  }
}
