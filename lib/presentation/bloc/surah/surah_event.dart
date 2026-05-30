part of 'surah_bloc.dart';

/// Events driving the catalogue screen (loading + searching surahs/reciters).
sealed class SurahEvent extends Equatable {
  const SurahEvent();
  @override
  List<Object?> get props => [];
}

/// Triggered on startup (and on retry) to load surahs + reciters.
class SurahStarted extends SurahEvent {
  const SurahStarted();
}

/// Triggered whenever the search text changes.
class SurahSearchChanged extends SurahEvent {
  const SurahSearchChanged(this.query);
  final String query;
  @override
  List<Object?> get props => [query];
}

/// Triggered when the user selects a different reciter ("artist").
class SurahReciterSelected extends SurahEvent {
  const SurahReciterSelected(this.reciter);
  final Reciter reciter;
  @override
  List<Object?> get props => [reciter];
}
