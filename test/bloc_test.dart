import 'dart:async';

import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:quran_player/data/datasources/audio_handler.dart';
import 'package:quran_player/data/datasources/quran_remote_data_source.dart';
import 'package:quran_player/data/models/reciter.dart';
import 'package:quran_player/data/models/surah.dart';
import 'package:quran_player/data/repositories/quran_repository.dart';
import 'package:quran_player/presentation/bloc/player/player_bloc.dart';
import 'package:quran_player/presentation/bloc/surah/surah_bloc.dart';

// --- Test doubles -----------------------------------------------------------

class MockRemoteDataSource extends Mock implements QuranRemoteDataSource {}

/// A controllable fake audio engine. Tests push values through the controllers
/// to simulate the engine emitting positions/durations/state.
class FakeAudioHandler implements AudioHandler {
  final _pos = StreamController<Duration>.broadcast();
  final _dur = StreamController<Duration?>.broadcast();
  final _prog = StreamController<PlaybackProgress>.broadcast();

  bool playing = false;

  @override
  Stream<Duration> get positionStream => _pos.stream;
  @override
  Stream<Duration?> get durationStream => _dur.stream;
  @override
  Stream<PlaybackProgress> get progressStream => _prog.stream;

  void emitPosition(Duration d) => _pos.add(d);
  void emitDuration(Duration d) => _dur.add(d);
  void emitProgress({required bool playing, bool completed = false}) =>
      _prog.add(PlaybackProgress(playing: playing, completed: completed));

  @override
  Future<Duration?> setUrl(String url) async => const Duration(minutes: 1);
  @override
  Future<void> play() async {
    playing = true;
    emitProgress(playing: true);
  }

  @override
  Future<void> pause() async {
    playing = false;
    emitProgress(playing: false);
  }

  @override
  Future<void> seek(Duration position) async {}
  @override
  Future<void> stop() async {}
  @override
  Future<void> dispose() async {
    await _pos.close();
    await _dur.close();
    await _prog.close();
  }
}

void main() {
  const surah = Surah(
    number: 1,
    name: 'الفاتحة',
    englishName: 'Al-Faatiha',
    englishNameTranslation: 'The Opening',
    numberOfAyahs: 7,
    revelationType: 'Meccan',
  );
  const reciter = Reciter(
    identifier: 'ar.alafasy',
    language: 'ar',
    name: 'مشاري العفاسي',
    englishName: 'Alafasy',
  );

  group('SurahBloc', () {
    late MockRemoteDataSource remote;
    late QuranRepository repo;

    setUp(() {
      remote = MockRemoteDataSource();
      repo = QuranRepository(remote);
    });

    blocTest<SurahBloc, SurahState>(
      'emits [loading, success] and selects first reciter on start',
      build: () {
        when(() => remote.fetchSurahs()).thenAnswer((_) async => [surah]);
        when(() => remote.fetchReciters()).thenAnswer((_) async => [reciter]);
        return SurahBloc(repo);
      },
      act: (bloc) => bloc.add(const SurahStarted()),
      expect: () => [
        isA<SurahState>().having((s) => s.status, 'status', SurahStatus.loading),
        isA<SurahState>()
            .having((s) => s.status, 'status', SurahStatus.success)
            .having((s) => s.allSurahs.length, 'surahs', 1)
            .having((s) => s.selectedReciter, 'reciter', reciter),
      ],
    );

    blocTest<SurahBloc, SurahState>(
      'filters surahs on search',
      build: () {
        when(() => remote.fetchSurahs()).thenAnswer((_) async => [surah]);
        when(() => remote.fetchReciters()).thenAnswer((_) async => [reciter]);
        return SurahBloc(repo);
      },
      act: (bloc) async {
        bloc.add(const SurahStarted());
        await Future<void>.delayed(Duration.zero);
        bloc.add(const SurahSearchChanged('nothing-matches'));
      },
      skip: 2,
      expect: () => [
        isA<SurahState>().having(
            (s) => s.filteredSurahs.isEmpty, 'empty result', true),
      ],
    );
  });

  group('PlayerBloc', () {
    late FakeAudioHandler audio;

    setUp(() => audio = FakeAudioHandler());

    blocTest<PlayerBloc, PlayerState>(
      'loads a surah and reaches playing state',
      build: () => PlayerBloc(audio),
      act: (bloc) =>
          bloc.add(const PlayerSurahSelected(surah: surah, reciter: reciter)),
      wait: const Duration(milliseconds: 50),
      verify: (bloc) {
        expect(bloc.state.surah, surah);
        expect(bloc.state.duration, const Duration(minutes: 1));
        expect(bloc.state.status, PlaybackStatus.playing);
      },
    );

    blocTest<PlayerBloc, PlayerState>(
      'updates position from engine stream',
      build: () => PlayerBloc(audio),
      act: (bloc) async {
        bloc.add(const PlayerSurahSelected(surah: surah, reciter: reciter));
        await Future<void>.delayed(const Duration(milliseconds: 30));
        audio.emitPosition(const Duration(seconds: 12));
      },
      wait: const Duration(milliseconds: 50),
      verify: (bloc) =>
          expect(bloc.state.position, const Duration(seconds: 12)),
    );

    blocTest<PlayerBloc, PlayerState>(
      'marks track completed when engine reports completion',
      build: () => PlayerBloc(audio),
      act: (bloc) async {
        bloc.add(const PlayerSurahSelected(surah: surah, reciter: reciter));
        await Future<void>.delayed(const Duration(milliseconds: 30));
        audio.emitProgress(playing: false, completed: true);
      },
      wait: const Duration(milliseconds: 50),
      verify: (bloc) =>
          expect(bloc.state.status, PlaybackStatus.completed),
    );
  });
}
