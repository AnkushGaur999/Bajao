import 'package:flutter/foundation.dart';
import 'package:flutter_background_service/flutter_background_service.dart';
import 'package:just_audio/just_audio.dart';

class MusicService {
  final ServiceInstance _service;

  static MusicService? _instance;

  static ServiceInstance? get service => _instance?._service;


  const MusicService._private(this._service);

  factory MusicService({required ServiceInstance service}) {
    _instance ??= MusicService._private(service);
    return _instance!;
  }

  Future<void> listenEvents() async {
    // Initialize the player (do this in initState or similar, not in build)
    final audioPlayer = AudioPlayer();

    _service.on('play').listen((event) async {
      final url = event!['url'] as String;
      final title = event['title'] as String;

      if (_service is AndroidServiceInstance) {
        _service.setForegroundNotificationInfo(
          title: "Music Player",
          content: title,
        );
      }

      try {
        await audioPlayer.setUrl(url);
        await audioPlayer.play();
        _service.invoke('updateStatus', {'isPlaying': true, 'title': title});
      } catch (e) {
        if (kDebugMode) {
          print('Error playing: $e');
        }
      }
    });

    _service.on('pause').listen((event) async {
      await audioPlayer.pause();
      _service.invoke('updateStatus', {'isPlaying': false});
    });

    _service.on('resume').listen((event) async {
      await audioPlayer.play();
      _service.invoke('updateStatus', {'isPlaying': true});
    });

    _service.on('stop').listen((event) async {
      await audioPlayer.stop();
      _service.invoke('updateStatus', {'isPlaying': false});
      _service.stopSelf();
    });

    _service.on('seek').listen((event) async {
      final position = event!['position'] as int;
      await audioPlayer.seek(Duration(milliseconds: position));
    });

    //  Listen to position updates
    audioPlayer.positionStream.listen((position) {
      _service.invoke('positionUpdate', {
        'position': position.inMilliseconds,
        'duration': audioPlayer.duration?.inMilliseconds ?? 0,
      });
    });

    // Listen to playback completion
    audioPlayer.playerStateStream.listen((state) {
      if (state.processingState == ProcessingState.completed) {
        _service.invoke('songCompleted');
      }
    });
  }
}
