import 'dart:async';

import 'package:flutter/material.dart';
import 'package:rafiq_alwird/core/app_theme.dart';
import 'package:rafiq_alwird/services/prayer_service.dart';

class PrayerTimesScreen extends StatefulWidget {
  const PrayerTimesScreen({super.key});

  @override
  State<PrayerTimesScreen> createState() => _PrayerTimesScreenState();
}

class _PrayerTimesScreenState extends State<PrayerTimesScreen> {
  final _service = PrayerService();
  late Future<PrayerTimesData> _future;
  Timer? _timer;
  String _selectedCity = 'Cairo';

  final _cities = [
    {'key': 'Cairo', 'label': 'القاهرة'},
    {'key': 'Alexandria', 'label': 'الإسكندرية'},
    {'key': 'Zagazig', 'label': 'الزقازيق'},
    {'key': 'Mansoura', 'label': 'المنصورة'},
    {'key': 'Tanta', 'label': 'طنطا'},
    {'key': 'Aswan', 'label': 'أسوان'},
  ];

  final _prayerMeta = [
    {'key': 'Fajr', 'name': 'الفجر', 'icon': Icons.wb_twilight_rounded},
    {'key': 'Sunrise', 'name': 'الشروق', 'icon': Icons.wb_sunny_outlined},
    {'key': 'Dhuhr', 'name': 'الظهر', 'icon': Icons.wb_sunny_rounded},
    {'key': 'Asr', 'name': 'العصر', 'icon': Icons.light_mode_rounded},
    {'key': 'Maghrib', 'name': 'المغرب', 'icon': Icons.nights_stay_outlined},
    {'key': 'Isha', 'name': 'العشاء', 'icon': Icons.bedtime_rounded},
  ];

  @override
  void initState() {
    super.initState();
    _future = _service.fetchPrayerTimes(city: _selectedCity);
    _timer = Timer.periodic(const Duration(seconds: 30), (_) {
      if (mounted) setState(() {});
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  String _format12Hour(String hhmm) {
    final parts = hhmm.split(':');
    int hour = int.tryParse(parts[0]) ?? 0;
    final min = parts.length > 1 ? parts[1] : '00';
    final period = hour >= 12 ? 'م' : 'ص';
    if (hour == 0) {
      hour = 12;
    } else if (hour > 12) {
      hour -= 12;
    }
    return '$hour:$min $period';
  }

  Map<String, String> _getNextPrayer(Map<String, String> timings) {
    final now = DateTime.now();
    for (final key in ['Fajr', 'Dhuhr', 'Asr', 'Maghrib', 'Isha']) {
      final timeStr = timings[key];
      if (timeStr == null) continue;
      final parts = timeStr.split(':');
      final h = int.tryParse(parts[0]) ?? 0;
      final m = int.tryParse(parts[1]) ?? 0;
      final prayerDate = DateTime(now.year, now.month, now.day, h, m);
      if (prayerDate.isAfter(now)) {
        final diff = prayerDate.difference(now);
        final hours = diff.inHours;
        final mins = diff.inMinutes % 60;
        final name =
            _prayerMeta.firstWhere((e) => e['key'] == key)['name'] as String;
        return {
          'key': key,
          'name': name,
          'time': _format12Hour(timeStr),
          'remaining': hours > 0
              ? 'متبقي $hours س و $mins د'
              : 'متبقي $mins دقيقة',
        };
      }
    }
    final fajr = timings['Fajr'] ?? '05:00';
    return {
      'key': 'Fajr',
      'name': 'الفجر',
      'time': _format12Hour(fajr),
      'remaining': 'الصلاة القادمة غداً',
    };
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return FutureBuilder<PrayerTimesData>(
      future: _future,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }
        if (snapshot.hasError) {
          return Scaffold(
            appBar: AppBar(title: const Text('مواقيت الصلاة')),
            body: Center(
              child: ElevatedButton(
                onPressed: () {
                  setState(() {
                    _future = _service.fetchPrayerTimes(city: _selectedCity);
                  });
                },
                child: const Text('إعادة تحميل المواقيت'),
              ),
            ),
          );
        }

        final data = snapshot.data;
        if (data == null) return const SizedBox.shrink();

        final next = _getNextPrayer(data.timings);

        return Scaffold(
          appBar: AppBar(
            title: Text(
              'مواقيت الصلاة',
              style: TextStyle(
                fontWeight: FontWeight.bold,
                color: isDark ? AppTheme.goldAccent : AppTheme.emerald,
              ),
            ),
          ),
          body: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              Container(
                padding: const EdgeInsets.all(22),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(28),
                  gradient: const LinearGradient(
                    colors: [
                      Color(0xFF0F3D30),
                      Color(0xFF1B5E4B),
                      Color(0xFF287A62),
                    ],
                    begin: Alignment.topRight,
                    end: Alignment.bottomLeft,
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: AppTheme.emerald.withValues(alpha: 0.35),
                      blurRadius: 20,
                      offset: const Offset(0, 10),
                    ),
                  ],
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          data.hijriDate,
                          style: const TextStyle(
                            color: AppTheme.goldAccent,
                            fontSize: 13,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        DropdownButton<String>(
                          value: _selectedCity,
                          dropdownColor: const Color(0xFF124033),
                          underline: const SizedBox.shrink(),
                          icon: const Icon(
                            Icons.location_on_rounded,
                            color: AppTheme.goldAccent,
                            size: 18,
                          ),
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 13,
                          ),
                          items: _cities.map((c) {
                            return DropdownMenuItem(
                              value: c['key'],
                              child: Text(c['label']!),
                            );
                          }).toList(),
                          onChanged: (val) {
                            if (val == null) return;
                            setState(() {
                              _selectedCity = val;
                              _future = _service.fetchPrayerTimes(city: val);
                            });
                          },
                        ),
                      ],
                    ),
                    const SizedBox(height: 14),
                    Text(
                      'الصلاة القادمة: ${next['name']}',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 22,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          next['time']!,
                          style: const TextStyle(
                            color: AppTheme.goldAccent,
                            fontSize: 26,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 6,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.white.withValues(alpha: 0.16),
                            borderRadius: BorderRadius.circular(16),
                          ),
                          child: Text(
                            next['remaining']!,
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 12,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),
              ..._prayerMeta.map((p) {
                final key = p['key'] as String;
                final isNext = key == next['key'];
                final rawTime = data.timings[key] ?? '--:--';

                return Container(
                  margin: const EdgeInsets.only(bottom: 10),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 18,
                    vertical: 16,
                  ),
                  decoration: BoxDecoration(
                    color: isNext
                        ? AppTheme.emerald.withValues(alpha: isDark ? 0.3 : 0.1)
                        : (isDark ? const Color(0xFF1B2220) : Colors.white),
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(
                      color: isNext
                          ? AppTheme.goldAccent
                          : AppTheme.emerald.withValues(alpha: 0.08),
                      width: isNext ? 1.5 : 1,
                    ),
                  ),
                  child: Row(
                    children: [
                      Icon(
                        p['icon'] as IconData,
                        color: isNext ? AppTheme.goldAccent : AppTheme.emerald,
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Text(
                          p['name'] as String,
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                            color: isDark ? Colors.white : AppTheme.emeraldDark,
                          ),
                        ),
                      ),
                      Text(
                        _format12Hour(rawTime),
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: isNext
                              ? AppTheme.goldAccent
                              : (isDark ? Colors.white70 : AppTheme.emerald),
                        ),
                      ),
                    ],
                  ),
                );
              }),
            ],
          ),
        );
      },
    );
  }
}
