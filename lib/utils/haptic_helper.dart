import 'package:flutter/services.dart';
import 'package:flutter/foundation.dart';

/// Haptic feedback helper with consistent patterns across the app
/// Uses Flutter's built-in HapticFeedback for cross-platform support
class HapticHelper {
  /// Light haptic - For toggles, radio buttons, tab navigation
  static void light() {
    if (!kIsWeb) {
      HapticFeedback.selectionClick();
    }
  }

  /// Medium haptic - For buttons, confirmations
  static void medium() {
    if (!kIsWeb) {
      HapticFeedback.mediumImpact();
    }
  }

  /// Heavy haptic - For success events, milestones
  static void heavy() {
    if (!kIsWeb) {
      HapticFeedback.heavyImpact();
    }
  }

  /// Selection haptic - For picker changes, slider movements
  static void selection() {
    if (kIsWeb) return;
    try {
      HapticFeedback.selectionClick();
    } catch (e) {
      debugPrint('Haptic feedback not supported: $e');
    }
  }

  /// Warning haptic - For destructive actions, confirmations
  static void warning() {
    if (kIsWeb) return;
    try {
      HapticFeedback.vibrate();
    } catch (e) {
      debugPrint('Haptic feedback not supported: $e');
    }
  }
}
