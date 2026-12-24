import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:rafiq_alwird/models/surah.dart';

class QuranService {
  static List<Surah>? _surahsCache;
  static final Map<int, List<Ayah>> _ayahsCache = {};

  Future<List<Surah>> fetchSurahs() async {
    final cached = _surahsCache;
    if (cached != null) return cached;

    final uri = Uri.parse('https://api.alquran.cloud/v1/surah');
    final response = await http.get(uri);

    if (response.statusCode != 200) {
      throw Exception('تعذر تحميل قائمة السور');
    }

    final body = jsonDecode(response.body) as Map<String, dynamic>;
    final list = body['data'] as List;
    final surahs = list
        .map((e) => Surah.fromMap(e as Map<String, dynamic>))
        .toList();
    _surahsCache = surahs;
    return surahs;
  }

  Future<List<Ayah>> fetchSurahAyahs(int surahNumber) async {
    final cached = _ayahsCache[surahNumber];
    if (cached != null) return cached;

    final uri = Uri.parse(
      'https://api.alquran.cloud/v1/surah/$surahNumber/quran-uthmani',
    );
    final response = await http.get(uri);

    if (response.statusCode != 200) {
      throw Exception('تعذر تحميل آيات السورة');
    }

    final body = jsonDecode(response.body) as Map<String, dynamic>;
    final data = body['data'] as Map<String, dynamic>;
    final ayahsList = data['ayahs'] as List;
    final ayahs = ayahsList
        .map((e) => Ayah.fromMap(e as Map<String, dynamic>))
        .toList();

    _ayahsCache[surahNumber] = ayahs;
    return ayahs;
  }
}
