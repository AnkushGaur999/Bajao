import 'package:bajao/src/core/services/notification_service.dart';
import 'package:bajao/src/core/utils/songs_data.dart';
import 'package:bajao/src/data/models/song.dart' show Song;
import 'package:flutter/foundation.dart';
import 'package:just_audio/just_audio.dart';

class MusicProvider extends ChangeNotifier {
  final audioPlayer = AudioPlayer();

  bool serviceStarted = false;
  bool isPlaying = false;
  int currentIndex = 0;
  int currentPosition = 0;
  int totalDuration = 0;

  Future<void> initPlayerListener() async {
    audioPlayer.positionStream.listen((position) {
      currentPosition = position.inMilliseconds;
      totalDuration = audioPlayer.duration?.inMilliseconds ?? 0;
      notifyListeners();
    });

    // Listen to playback completion
    audioPlayer.playerStateStream.listen((state) {
      if (state.processingState == ProcessingState.completed) {
        playNext();
      }
    });
  }

  void playSong(int index) async {
    NotificationService().showNotification(
      101,
      currentSong.title,
      currentSong.artist,
    );

    currentIndex = index;

    try {
      isPlaying = true;
      await audioPlayer.setUrl(playlist[index].url);
      await audioPlayer.play();
    } catch (e) {
      if (kDebugMode) {
        print('Error playing: $e');
      }
      isPlaying = false;
    }

    notifyListeners();
  }

  void togglePlayPause() async {
    NotificationService().showNotification(
      101,
      currentSong.title,
      currentSong.artist,
    );

    if (isPlaying) {
      isPlaying = false;
      await audioPlayer.pause();
    } else {
      if (currentPosition == 0 && totalDuration == 0) {
        playSong(currentIndex);
      } else {
        isPlaying = true;
        await audioPlayer.play();
      }
    }
    notifyListeners();
  }

  void playNext() {
    final nextIndex = (currentIndex + 1) % playlist.length;
    playSong(nextIndex);
  }

  void playPrevious() {
    final prevIndex = (currentIndex - 1 + playlist.length) % playlist.length;
    playSong(prevIndex);
  }

  void seekTo(double value) async {
    await audioPlayer.seek(Duration(milliseconds: value.toInt()));
  }

  Song get currentSong => playlist[currentIndex];

  void stop() async {
    isPlaying = false;
    await audioPlayer.stop();

    NotificationService().cancelNotification(101);
    notifyListeners();
  }
}
