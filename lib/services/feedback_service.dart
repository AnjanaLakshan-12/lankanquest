import 'package:flutter/services.dart';

/// Plays haptic and sound feedback for common interactions.
class FeedbackService {
  static final FeedbackService _instance = FeedbackService._internal();
  factory FeedbackService() => _instance;
  FeedbackService._internal();

  static void buttonClick() {
    try {
      HapticFeedback.lightImpact();
      SystemSound.play(SystemSoundType.click);
    } catch (_) {}
  }

  static void selectionPulse() {
    try {
      HapticFeedback.selectionClick();
    } catch (_) {}
  }

  static void confirmImpact() {
    try {
      HapticFeedback.mediumImpact();
    } catch (_) {}
  }

  static void errorAlert() {
    try {
      HapticFeedback.vibrate();
    } catch (_) {}
  }

  static void victoryPulse() {
    try {
      HapticFeedback.heavyImpact();
    } catch (_) {}
  }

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
