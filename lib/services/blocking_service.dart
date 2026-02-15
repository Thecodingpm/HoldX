import 'package:uuid/uuid.dart';
import '../models/blocked_website.dart';
import '../models/blocking_schedule.dart';
import '../models/block_attempt.dart';
import '../models/emergency_lock.dart';
import 'database_service.dart';

class BlockingService {
  final DatabaseService _db = DatabaseService.instance;
  final _uuid = const Uuid();
  
  // Temporary unlocks (in memory)
  final Map<String, DateTime> _temporaryUnlocks = {};
  
  // Strict mode hours (10 PM - 6 AM)
  static const int _strictModeStartHour = 22;
  static const int _strictModeEndHour = 6;
  
  // Post-reset strictness duration (48 hours)
  static const int _postResetStrictHours = 48;

  // ============================================================================
  // Smart Blocking Features
  // ============================================================================

  /// Check if app is in strict mode (night hours or post-reset)
  Future<bool> isStrictMode() async {
    final now = DateTime.now();
    final hour = now.hour;
    
    // Night hours check
    if (hour >= _strictModeStartHour || hour < _strictModeEndHour) {
      return true;
    }
    
    // Check for post-reset strictness
    final streak = await _db.getCurrentStreak();
    if (streak != null) {
      final hoursSinceStart = now.difference(streak.startDate).inHours;
      if (hoursSinceStart < _postResetStrictHours) {
        return true;
      }
    }
    
    return false;
  }

  /// Check if emergency lock is active
  Future<EmergencyLock?> getActiveEmergencyLock() async {
    final map = await _db.getActiveEmergencyLock();
    if (map == null) return null;
    
    final lock = EmergencyLock.fromMap(map);
    if (lock.isExpired) {
      // Deactivate expired lock
      await _db.updateEmergencyLock(lock.id, {'isActive': 0});
      return null;
    }
    
    return lock;
  }

  /// Activate emergency lock
  Future<void> activateEmergencyLock(List<String> websiteIds, int durationMinutes) async {
    final lock = EmergencyLock(
      id: _uuid.v4(),
      websiteIds: websiteIds,
      startTime: DateTime.now(),
      durationMinutes: durationMinutes,
      isActive: true,
    );
    
    await _db.saveEmergencyLock(lock.toMap());
  }

  /// Check if website is under emergency lock
  Future<bool> isWebsiteEmergencyLocked(String websiteId) async {
    final lock = await getActiveEmergencyLock();
    if (lock == null) return false;
    return lock.websiteIds.contains(websiteId);
  }

  /// Get delay duration for a website (in seconds)
  /// Returns 0 if no delay configured
  int getDelayDuration(BlockedWebsite website) {
    // For now, use a default 60-second delay
    // This can be made configurable per-website later
    return 60;
  }

  // ============================================================================
  // Core Blocking Logic
  // ============================================================================

  /// Check if a URL should be blocked right now
  Future<BlockedWebsite?> shouldBlockUrl(String url) async {
    final websites = await getBlockedWebsites();
    
    for (final website in websites) {
      if (!website.enabled) continue;
      
      // Check if temporarily unlocked
      if (isTemporarilyUnlocked(website.id)) {
        continue;
      }
      
      // Check if URL matches
      if (!website.matches(url)) continue;
      
      // Check schedule
      final schedules = await getSchedulesForWebsite(website.id);
      if (schedules.isEmpty) {
        // No schedule = block always
        return website;
      }
      
      // Check if any schedule is active now
      for (final schedule in schedules) {
        if (schedule.isActiveNow()) {
          return website;
        }
      }
    }
    
    return null; // Not blocked
  }

  /// Check if a website is temporarily unlocked
  bool isTemporarilyUnlocked(String websiteId) {
    final unlockExpiry = _temporaryUnlocks[websiteId];
    if (unlockExpiry == null) return false;
    
    if (DateTime.now().isAfter(unlockExpiry)) {
      _temporaryUnlocks.remove(websiteId);
      return false;
    }
    
    return true;
  }

  /// Temporarily unlock a website for specified duration
  Future<void> temporarilyUnlock(String websiteId, int durationMinutes) async {
    final expiry = DateTime.now().add(Duration(minutes: durationMinutes));
    _temporaryUnlocks[websiteId] = expiry;
  }

  // ============================================================================
  // Blocked Websites CRUD
  // ============================================================================

  Future<List<BlockedWebsite>> getBlockedWebsites() async {
    final maps = await _db.getBlockedWebsites();
    return maps.map((map) => BlockedWebsite.fromMap(map)).toList();
  }

  Future<BlockedWebsite?> getBlockedWebsite(String id) async {
    final map = await _db.getBlockedWebsite(id);
    if (map == null) return null;
    return BlockedWebsite.fromMap(map);
  }

  Future<void> addBlockedWebsite(
    BlockedWebsite website,
    BlockingSchedule schedule,
  ) async {
    await _db.saveBlockedWebsite(website.toMap());
    await _db.saveBlockingSchedule(schedule.toMap());
  }

  Future<void> removeBlockedWebsite(String websiteId) async {
    await _db.deleteSchedulesForWebsite(websiteId);
    await _db.deleteBlockedWebsite(websiteId);
    _temporaryUnlocks.remove(websiteId);
  }

  Future<void> updateBlockedWebsite(BlockedWebsite website) async {
    await _db.updateBlockedWebsite(website.id, website.toMap());
  }

  Future<void> toggleWebsiteEnabled(String websiteId, bool enabled) async {
    await _db.updateBlockedWebsite(websiteId, {'enabled': enabled ? 1 : 0});
  }

  // ============================================================================
  // Schedules
  // ============================================================================

  Future<List<BlockingSchedule>> getSchedulesForWebsite(String websiteId) async {
    final maps = await _db.getSchedulesForWebsite(websiteId);
    return maps.map((map) => BlockingSchedule.fromMap(map)).toList();
  }

  Future<void> updateSchedule(BlockingSchedule schedule) async {
    await _db.saveBlockingSchedule(schedule.toMap());
  }

  // ============================================================================
  // Block Attempts Tracking
  // ============================================================================

  Future<void> logBlockAttempt(
    String websiteId,
    String url, {
    String? emotionTag,
  }) async {
    final attempt = BlockAttempt(
      id: _uuid.v4(),
      websiteId: websiteId,
      url: url,
      timestamp: DateTime.now(),
      unlocked: false,
      emotionTag: emotionTag,
    );
    
    await _db.saveBlockAttempt(attempt.toMap());
  }

  Future<void> logUnlock(
    String websiteId,
    String url,
    int durationMinutes, {
    String? emotionTag,
  }) async {
    final attempt = BlockAttempt(
      id: _uuid.v4(),
      websiteId: websiteId,
      url: url,
      timestamp: DateTime.now(),
      unlocked: true,
      emotionTag: emotionTag,
      unlockDurationMinutes: durationMinutes,
    );
    
    await _db.saveBlockAttempt(attempt.toMap());
  }

  Future<List<BlockAttempt>> getBlockAttempts({int days = 7}) async {
    final maps = await _db.getBlockAttempts(days: days);
    return maps.map((map) => BlockAttempt.fromMap(map)).toList();
  }

  Future<List<BlockAttempt>> getBlockAttemptsForWebsite(
    String websiteId, {
    int days = 7,
  }) async {
    final maps = await _db.getBlockAttemptsForWebsite(websiteId, days: days);
    return maps.map((map) => BlockAttempt.fromMap(map)).toList();
  }

  // ============================================================================
  // Analytics & Stats
  // ============================================================================

  Future<Map<String, dynamic>> getBlockingStats() async {
    final attempts = await getBlockAttempts(days: 30);
    final websites = await getBlockedWebsites();
    
    final totalAttempts = attempts.length;
    final unlockCount = attempts.where((a) => a.unlocked).length;
    final successRate = totalAttempts > 0 
        ? ((totalAttempts - unlockCount) / totalAttempts * 100).round()
        : 100;
    
    // Most blocked site
    final attemptsByWebsite = <String, int>{};
    for (final attempt in attempts) {
      attemptsByWebsite[attempt.websiteId] = 
          (attemptsByWebsite[attempt.websiteId] ?? 0) + 1;
    }
    
    String? mostBlockedSiteId;
    int maxAttempts = 0;
    attemptsByWebsite.forEach((id, count) {
      if (count > maxAttempts) {
        maxAttempts = count;
        mostBlockedSiteId = id;
      }
    });
    
    BlockedWebsite? mostBlockedSite;
    if (mostBlockedSiteId != null) {
      mostBlockedSite = await getBlockedWebsite(mostBlockedSiteId!);
    }
    
    // Emotion breakdown
    final emotions = <String, int>{};
    for (final attempt in attempts) {
      if (attempt.emotionTag != null) {
        emotions[attempt.emotionTag!] = 
            (emotions[attempt.emotionTag!] ?? 0) + 1;
      }
    }
    
    return {
      'totalAttempts': totalAttempts,
      'unlockCount': unlockCount,
      'successRate': successRate,
      'activeWebsites': websites.where((w) => w.enabled).length,
      'totalWebsites': websites.length,
      'mostBlockedSite': mostBlockedSite?.domain,
      'mostBlockedAttempts': maxAttempts,
      'emotionBreakdown': emotions,
    };
  }

  // ============================================================================
  // Preset Categories (Premium Feature)
  // ============================================================================

  List<Map<String, dynamic>> getPresetCategories() {
    return [
      {
        'name': 'Social Media',
        'icon': 'users',
        'domains': [
          'twitter.com',
          'instagram.com',
          'tiktok.com',
          'facebook.com',
          'snapchat.com',
          'reddit.com',
        ],
      },
      {
        'name': 'News & Doom Scrolling',
        'icon': 'newspaper',
        'domains': [
          'cnn.com',
          'bbc.com',
          'reddit.com',
          'news.ycombinator.com',
          'buzzfeed.com',
        ],
      },
      {
        'name': 'Entertainment',
        'icon': 'tv',
        'domains': [
          'youtube.com',
          'netflix.com',
          'twitch.tv',
          'hulu.com',
        ],
      },
      {
        'name': 'Shopping',
        'icon': 'shoppingBag',
        'domains': [
          'amazon.com',
          'ebay.com',
          'aliexpress.com',
          'etsy.com',
        ],
      },
    ];
  }

  Future<void> addPresetCategory(String categoryName) async {
    final category = getPresetCategories().firstWhere(
      (c) => c['name'] == categoryName,
      orElse: () => {},
    );
    
    if (category.isEmpty) return;
    
    final domains = category['domains'] as List<String>;
    for (final domain in domains) {
      final website = BlockedWebsite(
        id: _uuid.v4(),
        domain: domain,
        includeSubdomains: true,
        createdAt: DateTime.now(),
        userNote: 'From $categoryName category',
        isPremiumCategory: true,
      );
      
      final schedule = BlockingSchedule(
        id: _uuid.v4(),
        websiteId: website.id,
        scheduleType: ScheduleType.always,
      );
      
      await addBlockedWebsite(website, schedule);
    }
  }
}
