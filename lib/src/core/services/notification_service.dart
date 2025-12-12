import 'dart:io';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';

class NotificationService {
  final FlutterLocalNotificationsPlugin _flutterLocalNotificationsPlugin =
      FlutterLocalNotificationsPlugin();

  static final NotificationService _instance = NotificationService._private();

  static const String _music = "music";
  static const String _channelId = "music";

  NotificationService._private();

  factory NotificationService() {
    return _instance;
  }

  Future<void> init() async {
    // Request notification permissions.
    bool? isEnable = await _requestPermissions();

    // If permissions are not granted, do not proceed.
    if (isEnable != true) return;

    // Initialization settings for Android.
    final androidInitialize = AndroidInitializationSettings(
      "@mipmap/ic_launcher",
    );
    // Initialization settings for iOS.
    final iOSInitialize = DarwinInitializationSettings(
      requestAlertPermission: true,
      requestBadgePermission: false,
      requestSoundPermission: false,
    );

    // Combine the initialization settings.
    final initializationSettings = InitializationSettings(
      android: androidInitialize,
      iOS: iOSInitialize,
    );

    _flutterLocalNotificationsPlugin.initialize(initializationSettings);

    _createChannel();
  }

  Future<void> _createChannel() async {
    if (Platform.isAndroid) {
      final notificationChannel = AndroidNotificationChannel(
        _channelId,
        _music,
        description: "This channel handle music player activities",
        importance: Importance.low,
      );

      _flutterLocalNotificationsPlugin
          .resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin
          >()
          ?.createNotificationChannel(notificationChannel);
    }
  }

  /// Shows a notification.
  ///
  /// [id] is the notification ID.
  /// [title] is the notification title.
  /// [body] is the notification body.
  Future<void> showNotification(int id, String title, String body) async {
    // Notification details for Android.
    final androidNotificationDetails = AndroidNotificationDetails(
      _channelId,
      _music,
      channelDescription: "This channel handle music player activities",
      playSound: false,
      priority: Priority.low,
    );

    // Notification details for iOS.
    final iOSNotificationDetails = DarwinNotificationDetails(
      presentAlert: false,
      presentBadge: false,
      presentSound: false,
    );

    // Combine the notification details.
    final notificationDetails = NotificationDetails(
      android: androidNotificationDetails,
      iOS: iOSNotificationDetails,
    );

    // Show the notification.
    await _flutterLocalNotificationsPlugin.show(id, title, body, notificationDetails);
  }

  /// Requests notification permissions for the platform.
  Future<bool?> _requestPermissions() async {
    if (Platform.isIOS) {
      // Request permissions for iOS.
      return await _flutterLocalNotificationsPlugin
          .resolvePlatformSpecificImplementation<
            IOSFlutterLocalNotificationsPlugin
          >()
          ?.requestPermissions(alert: false, badge: false, sound: false);
    } else if (Platform.isAndroid) {
      // Request permissions for Android.
      final AndroidFlutterLocalNotificationsPlugin? androidImplementation =
          _flutterLocalNotificationsPlugin
              .resolvePlatformSpecificImplementation<
                AndroidFlutterLocalNotificationsPlugin
              >();
      return await androidImplementation?.requestNotificationsPermission();
    }

    return false;
  }

  Future<void> cancelNotification(int id)async{
    _flutterLocalNotificationsPlugin.cancel(id);
  }

}
