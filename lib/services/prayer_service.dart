import 'dart:convert';

import 'package:http/http.dart' as http;

class PrayerTimesData {
  final String hijriDate;
  final String gregorianDate;
  final Map<String, String> timings;

  PrayerTimesData({
    required this.hijriDate,
    required this.gregorianDate,
    required this.timings,
  });
}

class PrayerService {
  static final Map<String, PrayerTimesData> _cache = {};

  Future<PrayerTimesData> fetchPrayerTimes({
    String city = 'Cairo',
    String country = 'Egypt',
  }) async {
    final cacheKey = '$city-$country';
    final cached = _cache[cacheKey];
    if (cached != null) return cached;

    final uri = Uri.parse(
      'https://api.aladhan.com/v1/timingsByCity?city=$city&country=$country&method=5',
    );
    final response = await http.get(uri);

    if (response.statusCode != 200) {
      throw Exception('تعذر تحميل مواقيت الصلاة');
    }

    final body = jsonDecode(response.body) as Map<String, dynamic>;
    final data = body['data'] as Map<String, dynamic>;
    final rawTimings = data['timings'] as Map<String, dynamic>;
    final dateMap = data['date'] as Map<String, dynamic>;
    final hijri = dateMap['hijri'] as Map<String, dynamic>;
    final hijriMonth = hijri['month'] as Map<String, dynamic>;
    final gregorian = dateMap['gregorian'] as Map<String, dynamic>;

    final timings = <String, String>{
      'Fajr': _cleanTime(rawTimings['Fajr'] as String),
      'Sunrise': _cleanTime(rawTimings['Sunrise'] as String),
      'Dhuhr': _cleanTime(rawTimings['Dhuhr'] as String),
      'Asr': _cleanTime(rawTimings['Asr'] as String),
      'Maghrib': _cleanTime(rawTimings['Maghrib'] as String),
      'Isha': _cleanTime(rawTimings['Isha'] as String),
    };

    final result = PrayerTimesData(
      hijriDate: '${hijri['day']} ${hijriMonth['ar']} ${hijri['year']} هـ',
      gregorianDate: gregorian['date'] as String,
      timings: timings,
    );

    _cache[cacheKey] = result;
    return result;
  }

  String _cleanTime(String value) {
    return value.split(' ').first;
  }
}
