import 'dart:async';

import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/constants/api_constants.dart';
import '../../../data/datasources/audio_handler.dart';
import '../../../data/models/reciter.dart';
import '../../../data/models/surah.dart';

part 'player_event.dart';
part 'player_state.dart';

/// Drives audio playback.
///
/// Design notes:
///   * The BLoC never reads from the audio engine directly. Instead it
///     subscribes to the engine's streams and forwards them as *internal*
///     events ([_PlayerPositionChanged] etc.). This keeps every state
///     transition flowing through `on<Event>` handlers — easy to reason about
///     and to test.
///   * Position updates are high-frequency, so [PlayerState] is built to be
///     cheap to compare (Equatable) to avoid needless rebuilds.
class PlayerBloc extends Bloc<PlayerEvent, PlayerState> {
  PlayerBloc(this._audio) : super(const PlayerState()) {
    on<PlayerSurahSelected>(_onSurahSelected);
    on<PlayerPlayPauseToggled>(_onPlayPauseToggled);
    on<PlayerSeeked>(_onSeeked);
    on<PlayerStopped>(_onStopped);
    on<_PlayerPositionChanged>(_onPositionChanged);
    on<_PlayerDurationChanged>(_onDurationChanged);
    on<_PlayerProcessingChanged>(_onProcessingChanged);

    _wireEngineStreams();
  }

  final AudioHandler _audio;

  StreamSubscription<Duration>? _posSub;
  StreamSubscription<Duration?>? _durSub;
  StreamSubscription<PlaybackProgress>? _progSub;

  /// Bridge the engine's streams into the BLoC's event pipeline.
  void _wireEngineStreams() {
    _posSub = _audio.positionStream
        .listen((p) => add(_PlayerPositionChanged(p)));
    _durSub = _audio.durationStream
        .listen((d) => add(_PlayerDurationChanged(d)));
    _progSub = _audio.progressStream.listen(
      (p) => add(_PlayerProcessingChanged(
        playing: p.playing,
        completed: p.completed,
      )),
    );
  }

  Future<void> _onSurahSelected(
    PlayerSurahSelected event,
    Emitter<PlayerState> emit,
  ) async {
    emit(state.copyWith(
      status: PlaybackStatus.loading,
      surah: event.surah,
      reciter: event.reciter,
      position: Duration.zero,
      duration: Duration.zero,
      errorMessage: null,
    ));

    final url = ApiConstants.surahAudioUrl(
      surahNumber: event.surah.number,
      edition: event.reciter.identifier,
    );

    try {
      final duration = await _audio.setUrl(url);
      emit(state.copyWith(duration: duration ?? Duration.zero));
      await _audio.play();
    } catch (_) {
      emit(state.copyWith(
        status: PlaybackStatus.error,
        errorMessage: 'Could not play this recitation. '
            'It may be unavailable for the selected reciter.',
      ));
    }
  }

  Future<void> _onPlayPauseToggled(
    PlayerPlayPauseToggled event,
    Emitter<PlayerState> emit,
  ) async {
    if (!state.hasTrack) return;
    if (state.isPlaying) {
      await _audio.pause();
    } else {
      await _audio.play();
    }
  }

  Future<void> _onSeeked(PlayerSeeked event, Emitter<PlayerState> emit) async {
    if (!state.hasTrack) return;
    // Optimistically reflect the new position so the slider feels responsive,
    // then ask the engine to seek.
    emit(state.copyWith(position: event.position));
    await _audio.seek(event.position);
  }

  Future<void> _onStopped(
    PlayerStopped event,
    Emitter<PlayerState> emit,
  ) async {
    await _audio.stop();
    emit(const PlayerState());
  }

  void _onPositionChanged(
    _PlayerPositionChanged event,
    Emitter<PlayerState> emit,
  ) {
    emit(state.copyWith(position: event.position));
  }

  void _onDurationChanged(
    _PlayerDurationChanged event,
    Emitter<PlayerState> emit,
  ) {
    if (event.duration != null) {
      emit(state.copyWith(duration: event.duration));
    }
  }

  void _onProcessingChanged(
    _PlayerProcessingChanged event,
    Emitter<PlayerState> emit,
  ) {
    if (state.status == PlaybackStatus.error || !state.hasTrack) return;

    if (event.completed) {
      emit(state.copyWith(
        status: PlaybackStatus.completed,
        position: state.duration,
      ));
    } else {
      emit(state.copyWith(
        status:
            event.playing ? PlaybackStatus.playing : PlaybackStatus.paused,
      ));
    }
  }

  @override
  Future<void> close() async {
    await _posSub?.cancel();
    await _durSub?.cancel();
    await _progSub?.cancel();
    await _audio.dispose();
    return super.close();
  }
}
