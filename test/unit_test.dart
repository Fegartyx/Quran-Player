import 'package:flutter_test/flutter_test.dart';
import 'package:quran_player/core/constants/api_constants.dart';
import 'package:quran_player/core/utils/formatters.dart';
import 'package:quran_player/data/models/surah.dart';

void main() {
  group('Formatters.duration', () {
    test('formats sub-hour durations as m:ss', () {
      expect(Formatters.duration(const Duration(seconds: 5)), '0:05');
      expect(Formatters.duration(const Duration(seconds: 65)), '1:05');
      expect(Formatters.duration(const Duration(minutes: 12, seconds: 9)),
          '12:09');
    });

    test('formats hour-plus durations as h:mm:ss', () {
      expect(
        Formatters.duration(const Duration(hours: 1, minutes: 2, seconds: 3)),
        '1:02:03',
      );
    });

    test('clamps negative durations to zero', () {
      expect(Formatters.duration(const Duration(seconds: -10)), '0:00');
    });
  });

  group('Surah model', () {
    final json = {
      'number': 1,
      'name': 'الفاتحة',
      'englishName': 'Al-Faatiha',
      'englishNameTranslation': 'The Opening',
      'numberOfAyahs': 7,
      'revelationType': 'Meccan',
    };

    test('parses JSON correctly', () {
      final surah = Surah.fromJson(json);
      expect(surah.number, 1);
      expect(surah.englishName, 'Al-Faatiha');
      expect(surah.numberOfAyahs, 7);
    });

    test('equality is by surah number', () {
      expect(Surah.fromJson(json), Surah.fromJson(json));
    });

    test('search haystack is lower-cased and includes meaning', () {
      final surah = Surah.fromJson(json);
      expect(surah.searchHaystack, contains('opening'));
      expect(surah.searchHaystack, contains('meccan'));
    });
  });

  group('ApiConstants.surahAudioUrl', () {
    test('builds the expected CDN path', () {
      final url = ApiConstants.surahAudioUrl(
        surahNumber: 1,
        edition: 'ar.alafasy',
      );
      expect(
        url,
        'https://cdn.islamic.network/quran/audio-surah/128/ar.alafasy/1.mp3',
      );
    });
  });
}
