import 'package:bajao/src/core/services/music_service.dart';
import 'package:bajao/src/core/services/notification_service.dart';
import 'package:bajao/src/presentation/providers/music_provider.dart';
import 'package:bajao/src/presentation/views/music_player_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_background_service/flutter_background_service.dart';
import 'dart:async';
import 'dart:ui';

import 'package:provider/provider.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await NotificationService().init();
  runApp(const MusicPlayerApp());
}

// Initialize background service
Future<void> initializeService() async {
  final service = FlutterBackgroundService();

  await service.configure(
    androidConfiguration: AndroidConfiguration(
      onStart: onStart,
      autoStart: false,
      isForegroundMode: true,
      notificationChannelId: 'music_player_channel',
      initialNotificationTitle: 'Music Player',
      initialNotificationContent: 'Ready to play',
      foregroundServiceNotificationId: 888,
    ),
    iosConfiguration: IosConfiguration(
      autoStart: false,
      onForeground: onStart,
      onBackground: onIosBackground,
    ),
  );
}

@pragma('vm:entry-point')
Future<bool> onIosBackground(ServiceInstance service) async {
  WidgetsFlutterBinding.ensureInitialized();
  DartPluginRegistrant.ensureInitialized();
  return true;
}

@pragma('vm:entry-point')
void onStart(ServiceInstance service) async {
  DartPluginRegistrant.ensureInitialized();
  final musicService = MusicService(service: service);
  musicService.listenEvents();
}

class MusicPlayerApp extends StatelessWidget {
  const MusicPlayerApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
        create: (_) => MusicProvider(),
        child: MaterialApp(
          title: 'Music Player',
          theme: ThemeData(
            primarySwatch: Colors.purple,
            brightness: Brightness.dark,
            scaffoldBackgroundColor: const Color(0xFF1a1a2e),
            cardTheme: CardThemeData(
              color: const Color(0xFF16213e),
              elevation: 8,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
            ),
          ),
          home: const MusicPlayerScreen(),
        ));
    }
}
