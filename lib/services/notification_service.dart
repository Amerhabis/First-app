import 'package:flutter/material.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/timezone.dart' as tz;
import 'package:permission_handler/permission_handler.dart';
import '../models/reminder.dart';

class NotificationService {
  static final FlutterLocalNotificationsPlugin _notifications =
      FlutterLocalNotificationsPlugin();

  static bool _initialized = false;

  // Initialize notification service
  static Future<void> initialize() async {
    if (_initialized) return;

    // Android initialization settings
    const AndroidInitializationSettings initializationSettingsAndroid =
        AndroidInitializationSettings('@mipmap/ic_launcher');

    // iOS initialization settings
    const DarwinInitializationSettings initializationSettingsIOS =
        DarwinInitializationSettings(
      requestAlertPermission: true,
      requestBadgePermission: true,
      requestSoundPermission: true,
    );

    // Combined initialization settings
    const InitializationSettings initializationSettings =
        InitializationSettings(
      android: initializationSettingsAndroid,
      iOS: initializationSettingsIOS,
    );

    // Initialize the plugin
    await _notifications.initialize(
      initializationSettings,
      onDidReceiveNotificationResponse: _onNotificationTapped,
    );

    // Request permissions
    await _requestPermissions();

    _initialized = true;
  }

  // Request notification permissions
  static Future<void> _requestPermissions() async {
    // Request notification permission
    await Permission.notification.request();

    // For Android 13+ (API level 33+), request POST_NOTIFICATIONS permission
    if (await Permission.notification.isDenied) {
      await Permission.notification.request();
    }

    // Request exact alarm permission for Android 12+
    await Permission.scheduleExactAlarm.request();
  }

  // Handle notification tap
  static void _onNotificationTapped(NotificationResponse response) {
    // Handle notification tap - navigate to reminder details
    debugPrint('Notification tapped: ${response.payload}');
  }

  // Schedule a reminder notification
  static Future<void> scheduleReminderNotification(Reminder reminder) async {
    if (!_initialized) await initialize();

    // Check if notifications are enabled
    if (!await _areNotificationsEnabled()) return;

    // Don't schedule if reminder is in the past or completed
    if (reminder.dateTime.isBefore(DateTime.now()) || reminder.isCompleted) {
      return;
    }

    // Generate unique notification ID
    final notificationId = reminder.notificationId ?? 
        DateTime.now().millisecondsSinceEpoch.remainder(100000);

    // Android notification details
    const AndroidNotificationDetails androidDetails =
        AndroidNotificationDetails(
      'reminders_channel',
      'التذكيرات',
      channelDescription: 'إشعارات التذكيرات والمهام',
      importance: Importance.high,
      priority: Priority.high,
      showWhen: true,
      enableVibration: true,
      playSound: true,
      icon: '@mipmap/ic_launcher',
    );

    // iOS notification details
    const DarwinNotificationDetails iosDetails = DarwinNotificationDetails(
      presentAlert: true,
      presentBadge: true,
      presentSound: true,
    );

    // Combined notification details
    const NotificationDetails notificationDetails = NotificationDetails(
      android: androidDetails,
      iOS: iosDetails,
    );

    // Schedule the notification
    await _notifications.zonedSchedule(
      notificationId,
      'تذكير: ${reminder.title}',
      reminder.description.isNotEmpty ? reminder.description : 'لديك تذكير مهم',
      tz.TZDateTime.from(reminder.dateTime, tz.local),
      notificationDetails,
      payload: reminder.id,
      uiLocalNotificationDateInterpretation:
          UILocalNotificationDateInterpretation.absoluteTime,
      matchDateTimeComponents: DateTimeComponents.time,
    );

    debugPrint('Scheduled notification for reminder: ${reminder.title}');
  }

  // Cancel a reminder notification
  static Future<void> cancelReminderNotification(int notificationId) async {
    if (!_initialized) await initialize();
    await _notifications.cancel(notificationId);
    debugPrint('Cancelled notification with ID: $notificationId');
  }

  // Cancel all notifications
  static Future<void> cancelAllNotifications() async {
    if (!_initialized) await initialize();
    await _notifications.cancelAll();
    debugPrint('Cancelled all notifications');
  }

  // Show immediate notification
  static Future<void> showImmediateNotification({
    required String title,
    required String body,
    String? payload,
  }) async {
    if (!_initialized) await initialize();

    // Check if notifications are enabled
    if (!await _areNotificationsEnabled()) return;

    const AndroidNotificationDetails androidDetails =
        AndroidNotificationDetails(
      'immediate_channel',
      'الإشعارات الفورية',
      channelDescription: 'إشعارات فورية للتطبيق',
      importance: Importance.high,
      priority: Priority.high,
      showWhen: true,
      enableVibration: true,
      playSound: true,
      icon: '@mipmap/ic_launcher',
    );

    const DarwinNotificationDetails iosDetails = DarwinNotificationDetails(
      presentAlert: true,
      presentBadge: true,
      presentSound: true,
    );

    const NotificationDetails notificationDetails = NotificationDetails(
      android: androidDetails,
      iOS: iosDetails,
    );

    await _notifications.show(
      DateTime.now().millisecondsSinceEpoch.remainder(100000),
      title,
      body,
      notificationDetails,
      payload: payload,
    );
  }

  // Check if notifications are enabled
  static Future<bool> _areNotificationsEnabled() async {
    final status = await Permission.notification.status;
    return status.isGranted;
  }

  // Get notification permission status
  static Future<bool> areNotificationsEnabled() async {
    return await _areNotificationsEnabled();
  }

  // Request notification permissions
  static Future<bool> requestNotificationPermissions() async {
    final status = await Permission.notification.request();
    return status.isGranted;
  }

  // Get pending notifications
  static Future<List<PendingNotificationRequest>> getPendingNotifications() async {
    if (!_initialized) await initialize();
    return await _notifications.pendingNotificationRequests();
  }

  // Schedule daily reminder notification
  static Future<void> scheduleDailyReminder({
    required String title,
    required String body,
    required TimeOfDay time,
  }) async {
    if (!_initialized) await initialize();

    // Check if notifications are enabled
    if (!await _areNotificationsEnabled()) return;

    const AndroidNotificationDetails androidDetails =
        AndroidNotificationDetails(
      'daily_reminders_channel',
      'التذكيرات اليومية',
      channelDescription: 'تذكيرات يومية متكررة',
      importance: Importance.high,
      priority: Priority.high,
      showWhen: true,
      enableVibration: true,
      playSound: true,
      icon: '@mipmap/ic_launcher',
    );

    const DarwinNotificationDetails iosDetails = DarwinNotificationDetails(
      presentAlert: true,
      presentBadge: true,
      presentSound: true,
    );

    const NotificationDetails notificationDetails = NotificationDetails(
      android: androidDetails,
      iOS: iosDetails,
    );

    // Create scheduled date
    final now = DateTime.now();
    var scheduledDate = DateTime(
      now.year,
      now.month,
      now.day,
      time.hour,
      time.minute,
    );

    // If the time has passed today, schedule for tomorrow
    if (scheduledDate.isBefore(now)) {
      scheduledDate = scheduledDate.add(const Duration(days: 1));
    }

    await _notifications.zonedSchedule(
      999999, // Special ID for daily reminders
      title,
      body,
      tz.TZDateTime.from(scheduledDate, tz.local),
      notificationDetails,
      uiLocalNotificationDateInterpretation:
          UILocalNotificationDateInterpretation.absoluteTime,
      matchDateTimeComponents: DateTimeComponents.time,
    );
  }

  // Update reminder notification
  static Future<void> updateReminderNotification(Reminder reminder) async {
    // Cancel existing notification if it exists
    if (reminder.notificationId != null) {
      await cancelReminderNotification(reminder.notificationId!);
    }

    // Schedule new notification if enabled
    if (reminder.hasNotification) {
      await scheduleReminderNotification(reminder);
    }
  }

  // Reschedule all reminder notifications
  static Future<void> rescheduleAllReminders(List<Reminder> reminders) async {
    // Cancel all existing notifications
    await cancelAllNotifications();

    // Schedule notifications for active reminders
    for (final reminder in reminders) {
      if (reminder.hasNotification && 
          !reminder.isCompleted && 
          reminder.dateTime.isAfter(DateTime.now())) {
        await scheduleReminderNotification(reminder);
      }
    }
  }

  // Create notification channels (Android)
  static Future<void> createNotificationChannels() async {
    if (!_initialized) await initialize();

    // Reminders channel
    const AndroidNotificationChannel remindersChannel =
        AndroidNotificationChannel(
      'reminders_channel',
      'التذكيرات',
      description: 'إشعارات التذكيرات والمهام',
      importance: Importance.high,
      playSound: true,
      enableVibration: true,
    );

    // Daily reminders channel
    const AndroidNotificationChannel dailyRemindersChannel =
        AndroidNotificationChannel(
      'daily_reminders_channel',
      'التذكيرات اليومية',
      description: 'تذكيرات يومية متكررة',
      importance: Importance.high,
      playSound: true,
      enableVibration: true,
    );

    // Immediate notifications channel
    const AndroidNotificationChannel immediateChannel =
        AndroidNotificationChannel(
      'immediate_channel',
      'الإشعارات الفورية',
      description: 'إشعارات فورية للتطبيق',
      importance: Importance.high,
      playSound: true,
      enableVibration: true,
    );

    // Create channels
    await _notifications
        .resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin>()
        ?.createNotificationChannel(remindersChannel);

    await _notifications
        .resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin>()
        ?.createNotificationChannel(dailyRemindersChannel);

    await _notifications
        .resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin>()
        ?.createNotificationChannel(immediateChannel);
  }
}

