import '../datasources/quran_remote_data_source.dart';
import '../models/reciter.dart';
import '../models/surah.dart';

/// Mediates between the BLoCs and the data source.
///
/// Responsibilities:
///   * expose a clean API to the presentation layer,
///   * cache the (immutable) surah & reciter lists in memory so repeated
///     searches and reciter switches don't hit the network again.
class QuranRepository {
  QuranRepository(this._remote);

  final QuranRemoteDataSource _remote;

  List<Surah>? _surahCache;
  List<Reciter>? _reciterCache;

  Future<List<Surah>> getSurahs() async {
    return _surahCache ??= await _remote.fetchSurahs();
  }

  Future<List<Reciter>> getReciters() async {
    return _reciterCache ??= await _remote.fetchReciters();
  }

  /// Pure, synchronous client-side search over the cached surah list.
  ///
  /// Done locally because the catalogue is tiny (114 items) and fixed — a
  /// network round-trip per keystroke would be wasteful and laggy. Matching is
  /// a simple case-insensitive substring over name / english name / meaning /
  /// number.
  List<Surah> search(List<Surah> source, String query) {
    final q = query.trim().toLowerCase();
    if (q.isEmpty) return source;
    return source.where((s) => s.searchHaystack.contains(q)).toList();
  }
}
