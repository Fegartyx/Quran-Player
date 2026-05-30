import 'package:equatable/equatable.dart';

/// An audio edition of the Quran — i.e. a reciter (qari).
///
/// This plays the role of the "artist" in the music-player analogy: the same
/// surah ("song") can be played by different reciters.
class Reciter extends Equatable {
  const Reciter({
    required this.identifier,
    required this.language,
    required this.name,
    required this.englishName,
  });

  /// Edition identifier used to build CDN URLs, e.g. "ar.alafasy".
  final String identifier;

  /// Language code, e.g. "ar".
  final String language;

  /// Native name of the reciter.
  final String name;

  /// English/transliterated name, e.g. "Alafasy".
  final String englishName;

  factory Reciter.fromJson(Map<String, dynamic> json) {
    return Reciter(
      identifier: json['identifier'] as String,
      language: json['language'] as String? ?? '',
      name: json['name'] as String? ?? '',
      englishName: json['englishName'] as String? ?? '',
    );
  }

  String get searchHaystack => '$name $englishName'.toLowerCase();

  @override
  List<Object?> get props => [identifier];
}
