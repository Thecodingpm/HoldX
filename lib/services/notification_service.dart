import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/timezone.dart' as tz;
import 'package:timezone/data/latest.dart' as tz;
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';

@pragma('vm:entry-point')
Future<void> _firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  await Firebase.initializeApp();
  if (kDebugMode) {
    print('Backgorund message: ${message.messageId}');
  }
}

class NotificationService {
  static final NotificationService _instance = NotificationService._internal();
  factory NotificationService() => _instance;
  NotificationService._internal();

  final FlutterLocalNotificationsPlugin _notifications =
      FlutterLocalNotificationsPlugin();
  
  bool _initialized = false;

  // Notification IDs
  static const int _dailyReminderId = 1;
  static const int _urgePreventionBaseId = 100;
  static const int _milestoneId = 200;
  static const int _inactivityId = 300;
  static const int _blockingBaseId = 400;

  Future<void> initialize() async {
    if (_initialized) return;

    await Firebase.initializeApp();
    
    // Set the background messaging handler early on, as a named top-level function
    FirebaseMessaging.onBackgroundMessage(_firebaseMessagingBackgroundHandler);

    tz.initializeTimeZones();

    const android = AndroidInitializationSettings('@mipmap/ic_launcher');
    const iOS = DarwinInitializationSettings(
      requestAlertPermission: true,
      requestBadgePermission: true,
      requestSoundPermission: true,
    );

    const settings = InitializationSettings(android: android, iOS: iOS);
    
    await _notifications.initialize(
      settings,
      onDidReceiveNotificationResponse: _onNotificationTapped,
    );
    
    // Foreground message handler
    FirebaseMessaging.onMessage.listen((RemoteMessage message) {
      RemoteNotification? notification = message.notification;
      AndroidNotification? android = message.notification?.android;
      
      // If `onMessage` is triggered with a notification, construct our own
      // local notification to show to users using the created channel.
      if (notification != null && android != null) {
        _notifications.show(
          notification.hashCode,
          notification.title,
          notification.body,
          NotificationDetails(
            android: AndroidNotificationDetails(
              'high_importance_channel',
              'High Importance Notifications',
              channelDescription: 'This channel is used for important notifications.',
              icon: '@mipmap/ic_launcher',
            ),
            iOS: const DarwinNotificationDetails(),
          ),
        );
      }
    });

    _initialized = true;
  }
  
  Future<String?> getFcmToken() async {
    return await FirebaseMessaging.instance.getToken();
  }

  Future<void> _onNotificationTapped(NotificationResponse response) async {
    // Handle notification tap - can navigate to specific screens
    final payload = response.payload;
    if (payload != null) {
      // Navigate based on payload
      // Will be handled by app navigation
    }
  }

  // =========================================================================
  // Daily Check-In Reminders
  // =========================================================================

  Future<void> scheduleDailyReminder({
    required String checkInTime,
  }) async {
    await _notifications.cancel(_dailyReminderId);

    final (hour, minute) = _parseCheckInTime(checkInTime);
    
    await _notifications.zonedSchedule(
      _dailyReminderId,
      _getDailyReminderTitle(checkInTime),
      _getDailyReminderBody(checkInTime),
      _nextInstanceOfTime(hour, minute),
      NotificationDetails(
        android: AndroidNotificationDetails(
          'daily_reminders',
          'Daily Reminders',
          channelDescription: 'Daily check-in reminders',
          importance: Importance.defaultImportance,
          priority: Priority.defaultPriority,
        ),
        iOS: const DarwinNotificationDetails(),
      ),
      androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
      uiLocalNotificationDateInterpretation:
          UILocalNotificationDateInterpretation.absoluteTime,
      matchDateTimeComponents: DateTimeComponents.time,
    );
  }

  String _getDailyReminderTitle(String time) {
    switch (time) {
      case 'Morning':
        return 'Good morning ☀️';
      case 'Afternoon':
        return 'Afternoon check-in 💭';
      case 'Evening':
        return 'Evening reflection 🌙';
      case 'Before bed':
        return 'Before you sleep 🌃';
      default:
        return 'Check-in time 💫';
    }
  }

  String _getDailyReminderBody(String time) {
    final messages = {
      'Morning': 'How are you feeling today?',
      'Afternoon': 'Taking a moment to check in? We\'re here for you',
      'Evening': 'How did today feel? Your check-in is waiting',
      'Before bed': 'End your day with a quick check-in',
    };
    return messages[time] ?? 'Time to check in with yourself';
  }

  (int, int) _parseCheckInTime(String time) {
    switch (time) {
      case 'Morning':
        return (9, 0);
      case 'Afternoon':
        return (14, 0);
      case 'Evening':
        return (19, 0);
      case 'Before bed':
        return (22, 0);
      default:
        return (9, 0);
    }
  }

  tz.TZDateTime _nextInstanceOfTime(int hour, int minute) {
    final now = tz.TZDateTime.now(tz.local);
    var scheduledDate = tz.TZDateTime(
      tz.local,
      now.year,
      now.month,
      now.day,
      hour,
      minute,
    );

    if (scheduledDate.isBefore(now)) {
      scheduledDate = scheduledDate.add(const Duration(days: 1));
    }

    return scheduledDate;
  }

  // =========================================================================
  // Urge Prevention Alerts
  // =========================================================================

  Future<void> scheduleUrgeAlerts({
    required List<String> timeTriggers,
    required String archetype,
  }) async {
    // Cancel existing urge alerts
    for (int i = 0; i < 4; i++) {
      await _notifications.cancel(_urgePreventionBaseId + i);
    }

    int alertIndex = 0;
    
    if (timeTriggers.contains('Late night')) {
      await _scheduleUrgeAlert(
        id: _urgePreventionBaseId + alertIndex++,
        hour: 21,
        minute: 45,
        message: _getUrgeMessage('late_night', archetype),
      );
    }

    if (timeTriggers.contains('After work')) {
      await _scheduleUrgeAlert(
        id: _urgePreventionBaseId + alertIndex++,
        hour: 17,
        minute: 15,
        message: _getUrgeMessage('after_work', archetype),
      );
    }

    if (timeTriggers.contains('Weekends')) {
      await _scheduleUrgeAlert(
        id: _urgePreventionBaseId + alertIndex++,
        hour: 11,
        minute: 0,
        message: _getUrgeMessage('weekend', archetype),
        weekday: DateTime.saturday,
      );
    }

    if (timeTriggers.contains('Morning')) {
      await _scheduleUrgeAlert(
        id: _urgePreventionBaseId + alertIndex++,
        hour: 6,
        minute: 45,
        message: _getUrgeMessage('morning', archetype),
      );
    }
  }

  Future<void> _scheduleUrgeAlert({
    required int id,
    required int hour,
    required int minute,
    required String message,
    int? weekday,
  }) async {
    await _notifications.zonedSchedule(
      id,
      'You\'ve got this 💪',
      message,
      _nextInstanceOfTime(hour, minute),
      NotificationDetails(
        android: AndroidNotificationDetails(
          'urge_alerts',
          'Urge Prevention',
          channelDescription: 'Proactive support during high-risk times',
          importance: Importance.high,
          priority: Priority.high,
          enableVibration: true,
        ),
        iOS: const DarwinNotificationDetails(),
      ),
      androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
      uiLocalNotificationDateInterpretation:
          UILocalNotificationDateInterpretation.absoluteTime,
      matchDateTimeComponents: weekday != null
          ? DateTimeComponents.dayOfWeekAndTime
          : DateTimeComponents.time,
    );
  }

  String _getUrgeMessage(String trigger, String archetype) {
    final messages = {
      'late_night': [
        'Evening approaching. Remember why you started this journey',
        'Late night vibes? You\'ve got this. Take it one hour at a time 🌙',
        'Time to wind down mindfully tonight',
      ],
      'after_work': [
        'Work\'s done. Time to decompress mindfully 🧘',
        'Transitioning from work? Let\'s do it safely together',
        'Evening freedom, use it well 💫',
      ],
      'weekend': [
        'Weekend freedom, weekend strength 🎯',
        'Enjoy your weekend without regrets',
        'Saturday vibes, stay strong 💪',
      ],
      'morning': [
        'Starting strong today. You\'re in control 🌅',
        'Morning clarity. Keep that momentum going',
        'New day, new wins. Let\'s do this ✨',
      ],
    };

    final triggerMessages = messages[trigger] ?? ['Stay strong'];
    return triggerMessages[DateTime.now().second % triggerMessages.length];
  }

  // =========================================================================
  // Milestone Celebrations
  // =========================================================================

  Future<void> sendMilestone({required int days}) async {
    final (title, body) = _getMilestoneMessage(days);
    
    await _notifications.show(
      _milestoneId,
      title,
      body,
      NotificationDetails(
        android: AndroidNotificationDetails(
          'milestones',
          'Milestone Celebrations',
          channelDescription: 'Celebrate your progress',
          importance: Importance.max,
          priority: Priority.max,
          sound: RawResourceAndroidNotificationSound('celebration'),
        ),
        iOS: const DarwinNotificationDetails(
          sound: 'celebration.aiff',
        ),
      ),
    );
  }

  (String, String) _getMilestoneMessage(int days) {
    final messages = {
      1: ('You did it! 🌟', 'Day 1 complete. That\'s courage'),
      3: ('3 days strong! 💪', 'You\'re building something real'),
      7: ('One week! 🎉', 'Look how far you\'ve come'),
      14: ('2 weeks! 🚀', 'You\'re unstoppable'),
      30: ('30 days! 👏', 'This is transformative. Proud of you'),
      60: ('60 days! 🔥', 'Two months of freedom. Incredible'),
      90: ('90 days! 🏆', 'You\'ve changed your life'),
      180: ('6 months! 💎', 'Half a year of strength'),
      365: ('One year! 🌈', 'You\'ve redefined yourself. Incredible'),
    };

    return messages[days] ?? ('Day $days! 🎯', 'Keep going strong');
  }

  Future<void> sendFirstCheckIn() async {
    await _notifications.show(
      _milestoneId + 1,
      'First check-in done! 📝',
      'This is how we build awareness',
      const NotificationDetails(
        android: AndroidNotificationDetails(
          'milestones',
          'Milestone Celebrations',
          importance: Importance.high,
          priority: Priority.high,
        ),
        iOS: DarwinNotificationDetails(),
      ),
    );
  }

  Future<void> sendTimerReset() async {
    await _notifications.show(
      _milestoneId + 2,
      'Timer reset 🤍',
      'That\'s okay. What matters is you\'re here now',
      const NotificationDetails(
        android: AndroidNotificationDetails(
          'milestones',
          'Milestone Celebrations',
          importance: Importance.defaultImportance,
          priority: Priority.defaultPriority,
        ),
        iOS: DarwinNotificationDetails(),
      ),
    );
  }

  // =========================================================================
  // Inactivity Re-engagement
  // =========================================================================

  Future<void> scheduleInactivityCheck(int daysInactive) async {
    final message = _getInactivityMessage(daysInactive);
    
    await _notifications.zonedSchedule(
      _inactivityId,
      'We miss you 💭',
      message,
      tz.TZDateTime.now(tz.local).add(const Duration(days: 1)),
      NotificationDetails(
        android: AndroidNotificationDetails(
          'inactivity',
          'Inactivity Check-ins',
          channelDescription: 'Gentle check-ins when you\'ve been away',
          importance: Importance.defaultImportance,
          priority: Priority.defaultPriority,
        ),
        iOS: const DarwinNotificationDetails(),
      ),
      androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
      uiLocalNotificationDateInterpretation:
          UILocalNotificationDateInterpretation.absoluteTime,
    );
  }

  String _getInactivityMessage(int days) {
    if (days <= 3) {
      return 'Everything okay? No pressure, just checking in';
    } else if (days <= 7) {
      return 'We\'re here whenever you\'re ready 🌱';
    } else {
      return 'This journey isn\'t linear, and that\'s okay 💫';
    }
  }

  // =========================================================================
  // Website Blocking Alerts
  // =========================================================================

  Future<void> sendBlockingAlert({
    required String type,
    required String message,
  }) async {
    int id;
    String title;
    
    switch (type) {
      case 'vpn_disabled':
        id = _blockingBaseId;
        title = 'Blocking paused 🛡️';
        break;
      case 'multiple_unlocks':
        id = _blockingBaseId + 1;
        title = 'Struggling today? 💙';
        break;
      case 'first_block':
        id = _blockingBaseId + 2;
        title = 'First block today! 💪';
        break;
      case 'unlock_expiring':
        id = _blockingBaseId + 3;
        title = '5 minutes left 💭';
        break;
      default:
        id = _blockingBaseId + 4;
        title = 'Blocking alert';
    }

    await _notifications.show(
      id,
      title,
      message,
      NotificationDetails(
        android: AndroidNotificationDetails(
          'blocking',
          'Blocking Alerts',
          channelDescription: 'Website blocking status and support',
          importance: Importance.high,
          priority: Priority.high,
        ),
        iOS: const DarwinNotificationDetails(),
      ),
    );
  }

  // =========================================================================
  // Utilities
  // =========================================================================

  Future<void> cancelAll() async {
    await _notifications.cancelAll();
  }

  Future<void> cancelDailyReminder() async {
    await _notifications.cancel(_dailyReminderId);
  }

  Future<bool> requestPermissions() async {
    // Request permission for Firebase Messaging
    NotificationSettings settings = await FirebaseMessaging.instance.requestPermission(
      alert: true,
      announcement: false,
      badge: true,
      carPlay: false,
      criticalAlert: false,
      provisional: false,
      sound: true,
    );
    
    if (settings.authorizationStatus == AuthorizationStatus.authorized) {
       // User granted permission
    } else if (settings.authorizationStatus == AuthorizationStatus.provisional) {
       // User granted provisional permission
    } else {
       // User declined or has not accepted permission
       return false;
    }

    if (_notifications.resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin>() !=
        null) {
      return await _notifications
              .resolvePlatformSpecificImplementation<
                  AndroidFlutterLocalNotificationsPlugin>()!
              .requestNotificationsPermission() ??
          false;
    }
    
    if (_notifications.resolvePlatformSpecificImplementation<
            IOSFlutterLocalNotificationsPlugin>() !=
        null) {
      return await _notifications
              .resolvePlatformSpecificImplementation<
                  IOSFlutterLocalNotificationsPlugin>()!
              .requestPermissions(
                alert: true,
                badge: true,
                sound: true,
              ) ??
          false;
    }
    
    return true;
  }
}
