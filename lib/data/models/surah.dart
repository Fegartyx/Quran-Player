import 'package:equatable/equatable.dart';

/// A single chapter (surah) of the Quran.
///
/// In this app a [Surah] plays the role that a "song" plays in a music player:
/// it is the playable unit shown in lists and on the now-playing screen.
class Surah extends Equatable {
  const Surah({
    required this.number,
    required this.name,
    required this.englishName,
    required this.englishNameTranslation,
    required this.numberOfAyahs,
    required this.revelationType,
  });

  /// 1..114
  final int number;

  /// Arabic name, e.g. "الفاتحة".
  final String name;

  /// Transliterated name, e.g. "Al-Faatiha".
  final String englishName;

  /// Meaning, e.g. "The Opening".
  final String englishNameTranslation;

  final int numberOfAyahs;

  /// "Meccan" or "Medinan".
  final String revelationType;

  /// Hand-written parser. We deliberately avoid codegen here to keep the
  /// mapping explicit and defensive against missing/duplicated fields.
  factory Surah.fromJson(Map<String, dynamic> json) {
    return Surah(
      number: (json['number'] as num).toInt(),
      name: json['name'] as String? ?? '',
      englishName: json['englishName'] as String? ?? '',
      englishNameTranslation: json['englishNameTranslation'] as String? ?? '',
      numberOfAyahs: (json['numberOfAyahs'] as num?)?.toInt() ?? 0,
      revelationType: json['revelationType'] as String? ?? '',
    );
  }

  /// Lower-cased haystack used by the client-side search.
  String get searchHaystack =>
      '$number $name $englishName $englishNameTranslation $revelationType'
          .toLowerCase();

  @override
  List<Object?> get props => [number];
}
