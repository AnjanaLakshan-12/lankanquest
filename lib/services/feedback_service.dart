import 'package:flutter/services.dart';

/// Centralized sensory feedback service for LankaQuest:
/// Manages tactile haptic vibrations and device audio clicks.
class FeedbackService {
  static final FeedbackService _instance = FeedbackService._internal();
  factory FeedbackService() => _instance;
  FeedbackService._internal();

  /// Soft tactile click for standard buttons, tabs, and navigation
  static void buttonClick() {
    try {
      HapticFeedback.lightImpact();
      SystemSound.play(SystemSoundType.click);
    } catch (_) {}
  }

  /// Gentle pulse when tapping options, moving map pins, or dragging cards
  static void selectionPulse() {
    try {
      HapticFeedback.selectionClick();
    } catch (_) {}
  }

  /// Satisfying medium impact when confirming coordinates or submitting quizzes
  static void confirmImpact() {
    try {
      HapticFeedback.mediumImpact();
    } catch (_) {}
  }

  /// Warning vibration when an answer is incorrect or distance is too far
  static void errorAlert() {
    try {
      HapticFeedback.vibrate();
    } catch (_) {}
  }

  /// Triumphant heavy impact when completing a challenge or claiming quest XP
  static void victoryPulse() {
    try {
      HapticFeedback.heavyImpact();
    } catch (_) {}
  }

  /// Rhythmic celebratory burst for level-ups, badge unlocks, and multiplayer wins
  static Future<void> celebrationBurst() async {
    try {
      HapticFeedback.heavyImpact();
      await Future.delayed(const Duration(milliseconds: 140));
      HapticFeedback.mediumImpact();
      await Future.delayed(const Duration(milliseconds: 120));
      HapticFeedback.heavyImpact();
    } catch (_) {}
  }
}
