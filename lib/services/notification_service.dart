// lib/services/notification_service.dart
import 'package:flutter/material.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:timezone/timezone.dart' as tz;
import 'package:timezone/data/latest.dart' as tz;
import 'package:shared_preferences/shared_preferences.dart';

class NotificationService {
  static final NotificationService _instance = NotificationService._internal();
  factory NotificationService() => _instance;
  NotificationService._internal();

  final FlutterLocalNotificationsPlugin _notifications = FlutterLocalNotificationsPlugin();
  bool _isInitialized = false;

  // Notification IDs
  static const int morningNotificationId = 1;
  static const int eveningNotificationId = 2;
  static const int workoutReminderId = 3;
  static const int streakReminderId = 4;

  // Notification channels
  static const String morningChannelId = 'morning_reminders';
  static const String eveningChannelId = 'evening_reminders';
  static const String workoutChannelId = 'workout_reminders';
  static const String streakChannelId = 'streak_reminders';

  Future<void> initialize() async {
    if (_isInitialized) return;

    // Initialize timezone data
    tz.initializeTimeZones();

    // Android initialization settings
    const AndroidInitializationSettings androidSettings = AndroidInitializationSettings('@mipmap/ic_launcher');

    // iOS initialization settings
    const DarwinInitializationSettings iosSettings = DarwinInitializationSettings(
      requestAlertPermission: true,
      requestBadgePermission: true,
      requestSoundPermission: true,
    );

    const InitializationSettings initSettings = InitializationSettings(
      android: androidSettings,
      iOS: iosSettings,
    );

    await _notifications.initialize(
      initSettings,
      onDidReceiveNotificationResponse: _onNotificationTapped,
    );

    // Create notification channels for Android
    await _createNotificationChannels();

    _isInitialized = true;
  }

  Future<void> _createNotificationChannels() async {
    const AndroidNotificationChannel morningChannel = AndroidNotificationChannel(
      morningChannelId,
      'Morning Reminders',
      description: 'Good morning reminders to start your day with fitness',
      importance: Importance.high,
      playSound: true,
      enableVibration: true,
    );

    const AndroidNotificationChannel eveningChannel = AndroidNotificationChannel(
      eveningChannelId,
      'Evening Reminders',
      description: 'Evening workout reminders',
      importance: Importance.high,
      playSound: true,
      enableVibration: true,
    );

    const AndroidNotificationChannel workoutChannel = AndroidNotificationChannel(
      workoutChannelId,
      'Workout Reminders',
      description: 'General workout and fitness reminders',
      importance: Importance.high,
      playSound: true,
      enableVibration: true,
    );

    const AndroidNotificationChannel streakChannel = AndroidNotificationChannel(
      streakChannelId,
      'Streak Reminders',
      description: 'Workout streak and motivation reminders',
      importance: Importance.high,
      playSound: true,
      enableVibration: true,
    );

    await _notifications
        .resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>()
        ?.createNotificationChannel(morningChannel);

    await _notifications
        .resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>()
        ?.createNotificationChannel(eveningChannel);

    await _notifications
        .resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>()
        ?.createNotificationChannel(workoutChannel);

    await _notifications
        .resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>()
        ?.createNotificationChannel(streakChannel);
  }

  Future<bool> requestPermissions() async {
    // Request notification permission
    final status = await Permission.notification.request();
    
    if (status.isGranted) {
      // For iOS, also request additional permissions
      await _notifications
          .resolvePlatformSpecificImplementation<IOSFlutterLocalNotificationsPlugin>()
          ?.requestPermissions(
            alert: true,
            badge: true,
            sound: true,
          );
      return true;
    }
    return false;
  }

  Future<bool> areNotificationsEnabled() async {
    final status = await Permission.notification.status;
    return status.isGranted;
  }

  Future<void> scheduleMorningReminder() async {
    await _scheduleDailyNotification(
      id: morningNotificationId,
      title: 'Good Morning! 🌅',
      body: 'Start your day right! Don\'t forget to plan your workout and stay hydrated.',
      hour: 10,
      minute: 0,
      channelId: morningChannelId,
    );
  }

  Future<void> scheduleEveningReminder() async {
    await _scheduleDailyNotification(
      id: eveningNotificationId,
      title: 'Time to Workout! 💪',
      body: 'Your evening workout awaits! Let\'s crush those fitness goals together.',
      hour: 19,
      minute: 0,
      channelId: eveningChannelId,
    );
  }

  Future<void> scheduleWorkoutReminder({required String workoutName, required int minutesFromNow}) async {
    final scheduledTime = DateTime.now().add(Duration(minutes: minutesFromNow));
    
    await _notifications.zonedSchedule(
      workoutReminderId,
      'Workout Reminder',
      'Time for your $workoutName workout!',
      tz.TZDateTime.from(scheduledTime, tz.local),
      const NotificationDetails(
        android: AndroidNotificationDetails(
          workoutChannelId,
          'Workout Reminders',
          channelDescription: 'General workout and fitness reminders',
          importance: Importance.high,
          priority: Priority.high,
          icon: '@mipmap/ic_launcher',
        ),
        iOS: DarwinNotificationDetails(
          presentAlert: true,
          presentBadge: true,
          presentSound: true,
        ),
      ),
      androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
      uiLocalNotificationDateInterpretation: UILocalNotificationDateInterpretation.absoluteTime,
    );
  }

  Future<void> scheduleStreakReminder() async {
    await _scheduleDailyNotification(
      id: streakReminderId,
      title: 'Keep Your Streak Alive! 🔥',
      body: 'You\'re doing amazing! Don\'t break your workout streak today.',
      hour: 20,
      minute: 30,
      channelId: streakChannelId,
    );
  }

  Future<void> _scheduleDailyNotification({
    required int id,
    required String title,
    required String body,
    required int hour,
    required int minute,
    required String channelId,
  }) async {
    final now = DateTime.now();
    var scheduledDate = DateTime(now.year, now.month, now.day, hour, minute);
    
    // If the time has already passed today, schedule for tomorrow
    if (scheduledDate.isBefore(now)) {
      scheduledDate = scheduledDate.add(const Duration(days: 1));
    }

    await _notifications.zonedSchedule(
      id,
      title,
      body,
      tz.TZDateTime.from(scheduledDate, tz.local),
      NotificationDetails(
        android: AndroidNotificationDetails(
          channelId,
          _getChannelName(channelId),
          channelDescription: _getChannelDescription(channelId),
          importance: Importance.high,
          priority: Priority.high,
          icon: '@mipmap/ic_launcher',
          largeIcon: const DrawableResourceAndroidBitmap('@mipmap/ic_launcher'),
          styleInformation: BigTextStyleInformation(body),
        ),
        iOS: DarwinNotificationDetails(
          presentAlert: true,
          presentBadge: true,
          presentSound: true,
        ),
      ),
      androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
      uiLocalNotificationDateInterpretation: UILocalNotificationDateInterpretation.absoluteTime,
      matchDateTimeComponents: DateTimeComponents.time,
    );
  }

  String _getChannelName(String channelId) {
    switch (channelId) {
      case morningChannelId:
        return 'Morning Reminders';
      case eveningChannelId:
        return 'Evening Reminders';
      case workoutChannelId:
        return 'Workout Reminders';
      case streakChannelId:
        return 'Streak Reminders';
      default:
        return 'General Notifications';
    }
  }

  String _getChannelDescription(String channelId) {
    switch (channelId) {
      case morningChannelId:
        return 'Good morning reminders to start your day with fitness';
      case eveningChannelId:
        return 'Evening workout reminders';
      case workoutChannelId:
        return 'General workout and fitness reminders';
      case streakChannelId:
        return 'Workout streak and motivation reminders';
      default:
        return 'General fitness notifications';
    }
  }

  Future<void> cancelNotification(int id) async {
    await _notifications.cancel(id);
  }

  Future<void> cancelAllNotifications() async {
    await _notifications.cancelAll();
  }

  Future<void> cancelScheduledNotifications() async {
    await cancelNotification(morningNotificationId);
    await cancelNotification(eveningNotificationId);
    await cancelNotification(workoutReminderId);
    await cancelNotification(streakReminderId);
  }

  Future<List<PendingNotificationRequest>> getPendingNotifications() async {
    return await _notifications.pendingNotificationRequests();
  }

  Future<void> showInstantNotification({
    required String title,
    required String body,
    String? payload,
  }) async {
    await _notifications.show(
      DateTime.now().millisecondsSinceEpoch ~/ 1000,
      title,
      body,
      NotificationDetails(
        android: AndroidNotificationDetails(
          workoutChannelId,
          'Workout Reminders',
          channelDescription: 'General workout and fitness reminders',
          importance: Importance.high,
          priority: Priority.high,
          icon: '@mipmap/ic_launcher',
        ),
        iOS: DarwinNotificationDetails(
          presentAlert: true,
          presentBadge: true,
          presentSound: true,
        ),
      ),
      payload: payload,
    );
  }

  void _onNotificationTapped(NotificationResponse response) {
    // Handle notification tap
    print('Notification tapped: ${response.payload}');
    // You can add navigation logic here based on the payload
  }

  // Settings management
  Future<void> saveNotificationSettings({
    required bool morningEnabled,
    required bool eveningEnabled,
    required bool workoutEnabled,
    required bool streakEnabled,
  }) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('morning_notifications', morningEnabled);
    await prefs.setBool('evening_notifications', eveningEnabled);
    await prefs.setBool('workout_notifications', workoutEnabled);
    await prefs.setBool('streak_notifications', streakEnabled);
  }

  Future<Map<String, bool>> getNotificationSettings() async {
    final prefs = await SharedPreferences.getInstance();
    return {
      'morning_notifications': prefs.getBool('morning_notifications') ?? true,
      'evening_notifications': prefs.getBool('evening_notifications') ?? true,
      'workout_notifications': prefs.getBool('workout_notifications') ?? true,
      'streak_notifications': prefs.getBool('streak_notifications') ?? true,
    };
  }

  Future<void> updateScheduledNotifications() async {
    final settings = await getNotificationSettings();
    
    // Cancel all existing notifications
    await cancelScheduledNotifications();
    
    // Schedule notifications based on settings
    if (settings['morning_notifications'] == true) {
      await scheduleMorningReminder();
    }
    
    if (settings['evening_notifications'] == true) {
      await scheduleEveningReminder();
    }
    
    if (settings['streak_notifications'] == true) {
      await scheduleStreakReminder();
    }
  }
}
