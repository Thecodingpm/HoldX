import 'package:flutter/material.dart';
import '../models/streak.dart';
import '../models/daily_check_in.dart';
import '../models/user_profile.dart';
import '../services/database_service.dart';
import '../services/notification_service.dart';

class AppState extends ChangeNotifier {
  final DatabaseService _db = DatabaseService.instance;
  final NotificationService _notifications = NotificationService();
  
  // State
  UserProfile? _userProfile;
  Streak? _currentStreak;
  DailyCheckIn? _todayCheckIn;
  bool _isLoading = true;
  
  // Getters
  UserProfile? get userProfile => _userProfile;
  Streak? get currentStreak => _currentStreak;
  DailyCheckIn? get todayCheckIn => _todayCheckIn;
  bool get isLoading => _isLoading;
  bool get hasCompletedOnboarding => _userProfile != null;
  bool get hasCheckedInToday => _todayCheckIn != null;
  
  AppState() {
    _loadData();
  }
  
  Future<void> _loadData() async {
    _isLoading = true;
    notifyListeners();
    
    _userProfile = await _db.getUserProfile();
    _currentStreak = await _db.getCurrentStreak();
    _todayCheckIn = await _db.getTodayCheckIn();
    
    // Initialize streak if profile exists but no streak
    if (_userProfile != null && _currentStreak == null) {
      await initializeStreak();
    }
    
    _isLoading = false;
    notifyListeners();
  }
  
  Future<void> saveOnboardingData(UserProfile profile) async {
    await _db.saveUserProfile(profile);
    _userProfile = profile;
    await initializeStreak();
    
    // Schedule notifications based on profile
    await _notifications.scheduleDailyReminder(
      checkInTime: profile.checkInTime,
    );
      
    if (profile.timeTriggers != null && profile.archetype != null) {
      await _notifications.scheduleUrgeAlerts(
        timeTriggers: profile.timeTriggers!,
        archetype: profile.archetype!,
      );
    }
    
    notifyListeners();
  }
  
  Future<void> saveOnboardingQuizAnswers({
    required String struggleDuration,
    required String relapseFrequency,
    required String hardestTime,
    required String mainGoal,
    required int motivationScore,
    required int estimatedRecoveryDays,
  }) async {
    if (_userProfile == null) {
      // Create a new profile if it doesn't exist
      final profile = UserProfile(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        goal: mainGoal,
        journeyDuration: struggleDuration,
        triggers: [],
        previousAttempts: true,
        checkInTime: '20:00',
        createdAt: DateTime.now(),
        timerStartDate: DateTime.now(),
        struggleDuration: struggleDuration,
        relapseFrequency: relapseFrequency,
        hardestTime: hardestTime,
        mainGoal: mainGoal,
        motivationScore: motivationScore,
        estimatedRecoveryDays: estimatedRecoveryDays,
      );
      await saveOnboardingData(profile);
    } else {
      // Update existing profile with quiz answers
      final updated = UserProfile(
        id: _userProfile!.id,
        goal: mainGoal,
        journeyDuration: struggleDuration,
        triggers: _userProfile!.triggers,
        previousAttempts: _userProfile!.previousAttempts,
        checkInTime: _userProfile!.checkInTime,
        createdAt: _userProfile!.createdAt,
        archetype: _userProfile!.archetype,
        attemptCount: _userProfile!.attemptCount,
        longestStreak: _userProfile!.longestStreak,
        timeTriggers: _userProfile!.timeTriggers,
        emotionalTriggers: _userProfile!.emotionalTriggers,
        locationTriggers: _userProfile!.locationTriggers,
        mentalHealth: _userProfile!.mentalHealth,
        supportLevel: _userProfile!.supportLevel,
        biggestFear: _userProfile!.biggestFear,
        checkInStyle: _userProfile!.checkInStyle,
        timerStartDate: _userProfile!.timerStartDate ?? DateTime.now(),
        struggleDuration: struggleDuration,
        relapseFrequency: relapseFrequency,
        hardestTime: hardestTime,
        mainGoal: mainGoal,
        motivationScore: motivationScore,
        estimatedRecoveryDays: estimatedRecoveryDays,
      );
      await _db.saveUserProfile(updated);
      _userProfile = updated;
      notifyListeners();
    }
  }
  
  Future<void> initializeStreak() async {
    final streak = Streak(
      id: 'current',
      startDate: DateTime.now(),
      currentDays: 0,
      longestDays: 0,
      totalCleanDays: 0,
      isActive: true,
    );
    await _db.saveStreak(streak);
    _currentStreak = streak;
    notifyListeners();
  }
  
  Future<void> submitDailyCheckIn({
    required int moodRating,
    required String dayStatus,
    String? note,
  }) async {
    final checkIn = DailyCheckIn(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      date: DateTime.now(),
      moodRating: moodRating,
      dayStatus: dayStatus,
      note: note,
    );
    
    await _db.saveDailyCheckIn(checkIn);
    _todayCheckIn = checkIn;
    
    // First check-in milestone
    final previousCheckIns = await _db.getDailyCheckIns(days: 7);
    if (previousCheckIns.length == 1) {
      await _notifications.sendFirstCheckIn();
    }
    
    // Update streak based on status
    if (_currentStreak != null) {
      if (dayStatus == 'clean' || dayStatus == 'close_call') {
        // Increment streak
        final newDays = _currentStreak!.currentDays + 1;
        final updated = _currentStreak!.copyWith(
          currentDays: newDays,
          totalCleanDays: _currentStreak!.totalCleanDays + 1,
          longestDays: newDays > _currentStreak!.longestDays
              ? newDays
              : _currentStreak!.longestDays,
        );
        await _db.saveStreak(updated);
        _currentStreak = updated;
        
        // Send milestone notification
        if (_isMilestone(newDays)) {
          await _notifications.sendMilestone(days: newDays);
        }
      } else if (dayStatus == 'relapsed') {
        // Reset streak but keep longest
        final updated = _currentStreak!.copyWith(
          startDate: DateTime.now(),
          currentDays: 0,
        );
        await _db.saveStreak(updated);
        _currentStreak = updated;
        
        // Send supportive message on reset
        await _notifications.sendTimerReset();
      }
    }
    
    notifyListeners();
  }
  
  Future<void> incrementStreak() async {
    if (_currentStreak == null) return;
    
    final updated = _currentStreak!.copyWith(
      currentDays: _currentStreak!.currentDays + 1,
      totalCleanDays: _currentStreak!.totalCleanDays + 1,
      longestDays: _currentStreak!.currentDays + 1 > _currentStreak!.longestDays
          ? _currentStreak!.currentDays + 1
          : _currentStreak!.longestDays,
    );
    
    await _db.saveStreak(updated);
    _currentStreak = updated;
    notifyListeners();
  }
  
  Future<void> resetStreak() async {
    if (_currentStreak == null) return;
    
    final updated = _currentStreak!.copyWith(
      startDate: DateTime.now(),
      currentDays: 0,
    );
    
    await _db.saveStreak(updated);
    _currentStreak = updated;
    notifyListeners();
  }

  /// Quick daily check-in from the popup (no mood/notes required)
  Future<void> quickCheckIn(bool stayedClean) async {
    final checkIn = DailyCheckIn(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      date: DateTime.now(),
      moodRating: stayedClean ? 4 : 2,
      dayStatus: stayedClean ? 'clean' : 'relapsed',
      note: null,
    );

    await _db.saveDailyCheckIn(checkIn);
    _todayCheckIn = checkIn;

    if (_currentStreak != null) {
      if (stayedClean) {
        final newDays = _currentStreak!.currentDays + 1;
        final updated = _currentStreak!.copyWith(
          currentDays: newDays,
          totalCleanDays: _currentStreak!.totalCleanDays + 1,
          longestDays: newDays > _currentStreak!.longestDays
              ? newDays
              : _currentStreak!.longestDays,
        );
        await _db.saveStreak(updated);
        _currentStreak = updated;

        if (_isMilestone(newDays)) {
          await _notifications.sendMilestone(days: newDays);
        }
      } else {
        final updated = _currentStreak!.copyWith(
          startDate: DateTime.now(),
          currentDays: 0,
        );
        await _db.saveStreak(updated);
        _currentStreak = updated;
        await _notifications.sendTimerReset();
      }
    }

    notifyListeners();
  }
  
  Future<void> resetTimer() async {
    if (_userProfile == null) return;
    
    // Reset timer start date in profile
    final updated = UserProfile(
      id: _userProfile!.id,
      goal: _userProfile!.goal,
      journeyDuration: _userProfile!.journeyDuration,
      triggers: _userProfile!.triggers,
      previousAttempts: _userProfile!.previousAttempts,
      checkInTime: _userProfile!.checkInTime,
      createdAt: _userProfile!.createdAt,
      archetype: _userProfile!.archetype,
      attemptCount: _userProfile!.attemptCount,
      longestStreak: _userProfile!.longestStreak,
      timeTriggers: _userProfile!.timeTriggers,
      emotionalTriggers: _userProfile!.emotionalTriggers,
      locationTriggers: _userProfile!.locationTriggers,
      mentalHealth: _userProfile!.mentalHealth,
      supportLevel: _userProfile!.supportLevel,
      biggestFear: _userProfile!.biggestFear,
      checkInStyle: _userProfile!.checkInStyle,
      timerStartDate: DateTime.now(), // Reset to now
    );
    
    await _db.saveUserProfile(updated);
    _userProfile = updated;
    notifyListeners();
  }
  
  Future<void> reload() async {
    await _loadData();
  }
  
  bool _isMilestone(int days) {
    const milestones = [1, 3, 7, 14, 30, 60, 90, 180, 365];
    return milestones.contains(days);
  }
}
