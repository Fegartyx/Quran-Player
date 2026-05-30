part of 'player_bloc.dart';

/// Events for the audio player. Note the split between *intent* events coming
/// from the UI (play/pause/seek) and *progress* events coming from the audio
/// engine's streams (position/duration/state ticks).
sealed class PlayerEvent extends Equatable {
  const PlayerEvent();
  @override
  List<Object?> get props => [];
}

/// User picked a surah to play (with a given reciter).
class PlayerSurahSelected extends PlayerEvent {
  const PlayerSurahSelected({required this.surah, required this.reciter});
  final Surah surah;
  final Reciter reciter;
  @override
  List<Object?> get props => [surah, reciter];
}

class PlayerPlayPauseToggled extends PlayerEvent {
  const PlayerPlayPauseToggled();
}

/// User dragged the slider to [position].
class PlayerSeeked extends PlayerEvent {
  const PlayerSeeked(this.position);
  final Duration position;
  @override
  List<Object?> get props => [position];
}

class PlayerStopped extends PlayerEvent {
  const PlayerStopped();
}

// --- Internal events emitted from audio-engine stream subscriptions ---------

class _PlayerPositionChanged extends PlayerEvent {
  const _PlayerPositionChanged(this.position);
  final Duration position;
  @override
  List<Object?> get props => [position];
}

class _PlayerDurationChanged extends PlayerEvent {
  const _PlayerDurationChanged(this.duration);
  final Duration? duration;
  @override
  List<Object?> get props => [duration];
}

class _PlayerProcessingChanged extends PlayerEvent {
  const _PlayerProcessingChanged({required this.playing, required this.completed});
  final bool playing;
  final bool completed;
  @override
  List<Object?> get props => [playing, completed];
}
