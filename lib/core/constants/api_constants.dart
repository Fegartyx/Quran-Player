/// Central place for every network endpoint the app talks to.
///
/// Two distinct hosts are involved, which is a quirk of the AlQuran.Cloud
/// platform worth understanding:
///
///   1. [apiBaseUrl]  — the JSON REST API. Used for *metadata* (the list of
///      114 surahs, the list of audio reciters/editions). The API works at the
///      ayah level and does NOT expose full-surah audio files.
///
///   2. [cdnBaseUrl]  — a static media CDN. Full-surah MP3 files live here and
///      are addressed by a predictable path, so we build their URLs by hand
///      via [surahAudioUrl] instead of asking the API for them.
class ApiConstants {
  const ApiConstants._();

  static const String apiBaseUrl = 'https://api.alquran.cloud/v1';
  static const String cdnBaseUrl = 'https://cdn.islamic.network/quran';

  /// Returns the list of all 114 surahs with metadata (names, ayah counts...).
  static const String surahListEndpoint = '$apiBaseUrl/surah';

  /// Returns every audio edition (reciter) available on the platform.
  static const String audioEditionsEndpoint =
      '$apiBaseUrl/edition/format/audio';

  /// Default reciter used before the user picks one. Mishary Alafasy is the
  /// most widely-available edition and exists for all 114 surahs.
  static const String defaultEdition = 'ar.alafasy';

  /// Audio bitrate (kbps). 128 is the highest universally-available quality
  /// for full-surah files.
  static const int audioBitrate = 128;

  /// Builds the direct CDN URL for a full-surah recitation.
  ///
  /// Example: surah 1 by `ar.alafasy` ->
  /// `https://cdn.islamic.network/quran/audio-surah/128/ar.alafasy/1.mp3`
  static String surahAudioUrl({
    required int surahNumber,
    required String edition,
  }) {
    return '$cdnBaseUrl/audio-surah/$audioBitrate/$edition/$surahNumber.mp3';
  }
}
