import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/utils/exceptions.dart';
import '../../../data/models/reciter.dart';
import '../../../data/models/surah.dart';
import '../../../data/repositories/quran_repository.dart';

part 'surah_event.dart';
part 'surah_state.dart';

/// Owns the catalogue: loading the surah + reciter lists, running search, and
/// tracking which reciter is selected. Playback lives in a separate
/// [PlayerBloc] so the two concerns don't entangle.
class SurahBloc extends Bloc<SurahEvent, SurahState> {
  SurahBloc(this._repository) : super(const SurahState()) {
    on<SurahStarted>(_onStarted);
    on<SurahSearchChanged>(_onSearchChanged);
    on<SurahReciterSelected>(_onReciterSelected);
  }

  final QuranRepository _repository;

  Future<void> _onStarted(SurahStarted event, Emitter<SurahState> emit) async {
    emit(state.copyWith(status: SurahStatus.loading, errorMessage: null));
    try {
      // Load both in parallel — they are independent requests.
      final results = await Future.wait([
        _repository.getSurahs(),
        _repository.getReciters(),
      ]);
      final surahs = results[0] as List<Surah>;
      final reciters = results[1] as List<Reciter>;

      emit(state.copyWith(
        status: SurahStatus.success,
        allSurahs: surahs,
        filteredSurahs: surahs,
        reciters: reciters,
        selectedReciter: state.selectedReciter ??
            (reciters.isNotEmpty ? reciters.first : null),
      ));
    } on AppException catch (e) {
      emit(state.copyWith(
        status: SurahStatus.failure,
        errorMessage: e.message,
      ));
    }
  }

  void _onSearchChanged(SurahSearchChanged event, Emitter<SurahState> emit) {
    final filtered = _repository.search(state.allSurahs, event.query);
    emit(state.copyWith(query: event.query, filteredSurahs: filtered));
  }

  void _onReciterSelected(
    SurahReciterSelected event,
    Emitter<SurahState> emit,
  ) {
    emit(state.copyWith(selectedReciter: event.reciter));
  }
}
