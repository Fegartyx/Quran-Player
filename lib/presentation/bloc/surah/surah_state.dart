part of 'surah_bloc.dart';

enum SurahStatus { initial, loading, success, failure }

/// Immutable state for the catalogue screen.
class SurahState extends Equatable {
  const SurahState({
    this.status = SurahStatus.initial,
    this.allSurahs = const [],
    this.filteredSurahs = const [],
    this.reciters = const [],
    this.selectedReciter,
    this.query = '',
    this.errorMessage,
  });

  final SurahStatus status;

  /// Full, unfiltered catalogue (kept so search can run without re-fetching).
  final List<Surah> allSurahs;

  /// What the list actually renders (search result).
  final List<Surah> filteredSurahs;

  final List<Reciter> reciters;

  /// Currently selected reciter; null until reciters load.
  final Reciter? selectedReciter;

  final String query;
  final String? errorMessage;

  SurahState copyWith({
    SurahStatus? status,
    List<Surah>? allSurahs,
    List<Surah>? filteredSurahs,
    List<Reciter>? reciters,
    Reciter? selectedReciter,
    String? query,
    String? errorMessage,
  }) {
    return SurahState(
      status: status ?? this.status,
      allSurahs: allSurahs ?? this.allSurahs,
      filteredSurahs: filteredSurahs ?? this.filteredSurahs,
      reciters: reciters ?? this.reciters,
      selectedReciter: selectedReciter ?? this.selectedReciter,
      query: query ?? this.query,
      errorMessage: errorMessage,
    );
  }

  @override
  List<Object?> get props => [
        status,
        allSurahs,
        filteredSurahs,
        reciters,
        selectedReciter,
        query,
        errorMessage,
      ];
}
