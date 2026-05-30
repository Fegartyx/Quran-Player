part of 'player_bloc.dart';

/// High-level playback lifecycle, derived from the audio engine.
enum PlaybackStatus {
  /// Nothing loaded yet.
  idle,

  /// A track is being buffered/prepared.
  loading,

  /// Track is loaded and audio is playing.
  playing,

  /// Track is loaded but paused.
  paused,

  /// Track finished naturally.
  completed,

  /// Something went wrong loading/playing the track.
  error,
}

/// Immutable snapshot of the player. The UI binds the progress bar directly to
/// [position] / [duration].
class PlayerState extends Equatable {
  const PlayerState({
    this.status = PlaybackStatus.idle,
    this.surah,
    this.reciter,
    this.position = Duration.zero,
    this.duration = Duration.zero,
    this.errorMessage,
  });

  final PlaybackStatus status;
  final Surah? surah;
  final Reciter? reciter;
  final Duration position;
  final Duration duration;
  final String? errorMessage;

  bool get isPlaying => status == PlaybackStatus.playing;
  bool get hasTrack => surah != null;

  /// Progress in 0.0..1.0, guarded against divide-by-zero before duration is
  /// known. Useful for the slider value.
  double get progress {
    if (duration.inMilliseconds == 0) return 0;
    final p = position.inMilliseconds / duration.inMilliseconds;
    return p.clamp(0.0, 1.0);
  }

  PlayerState copyWith({
    PlaybackStatus? status,
    Surah? surah,
    Reciter? reciter,
    Duration? position,
    Duration? duration,
    String? errorMessage,
  }) {
    return PlayerState(
      status: status ?? this.status,
      surah: surah ?? this.surah,
      reciter: reciter ?? this.reciter,
      position: position ?? this.position,
      duration: duration ?? this.duration,
      errorMessage: errorMessage,
    );
  }

  @override
  List<Object?> get props =>
      [status, surah, reciter, position, duration, errorMessage];
}
