import 'package:just_audio/just_audio.dart';

/// A narrow contract over the audio engine.
///
/// Defining our own interface (instead of using `AudioPlayer` directly in the
/// BLoC) buys two things:
///   1. The [PlayerBloc] depends on an abstraction, so it can be unit-tested
///      with a fake handler — no platform plugins required.
///   2. just_audio could be swapped for another backend without touching BLoC
///      logic.
abstract class AudioHandler {
  /// Emits the current playback position (~ every 200ms while playing).
  Stream<Duration> get positionStream;

  /// Emits the total track duration once it is known (null until then).
  Stream<Duration?> get durationStream;

  /// Emits a tick whenever play/pause/processing state changes.
  Stream<PlaybackProgress> get progressStream;

  /// Loads [url] and returns the resolved total duration (may be null if the
  /// server doesn't report it immediately).
  Future<Duration?> setUrl(String url);

  Future<void> play();
  Future<void> pause();
  Future<void> seek(Duration position);
  Future<void> stop();
  Future<void> dispose();
}

/// Lightweight value object describing whether audio is playing and whether the
/// current track has finished. Keeps just_audio's enums out of the BLoC.
class PlaybackProgress {
  const PlaybackProgress({required this.playing, required this.completed});
  final bool playing;
  final bool completed;
}

/// Concrete [AudioHandler] backed by just_audio.
class JustAudioHandler implements AudioHandler {
  JustAudioHandler([AudioPlayer? player]) : _player = player ?? AudioPlayer();

  final AudioPlayer _player;

  @override
  Stream<Duration> get positionStream => _player.positionStream;

  @override
  Stream<Duration?> get durationStream => _player.durationStream;

  @override
  Stream<PlaybackProgress> get progressStream =>
      _player.playerStateStream.map(
        (s) => PlaybackProgress(
          playing: s.playing,
          completed: s.processingState == ProcessingState.completed,
        ),
      );

  @override
  Future<Duration?> setUrl(String url) => _player.setUrl(url);

  @override
  Future<void> play() => _player.play();

  @override
  Future<void> pause() => _player.pause();

  @override
  Future<void> seek(Duration position) => _player.seek(position);

  @override
  Future<void> stop() => _player.stop();

  @override
  Future<void> dispose() => _player.dispose();
}
