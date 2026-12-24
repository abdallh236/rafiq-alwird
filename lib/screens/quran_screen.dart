import 'package:flutter/material.dart';
import 'package:rafiq_alwird/core/app_theme.dart';
import 'package:rafiq_alwird/models/surah.dart';
import 'package:rafiq_alwird/services/quran_service.dart';

class QuranScreen extends StatefulWidget {
  const QuranScreen({super.key});

  @override
  State<QuranScreen> createState() => _QuranScreenState();
}

class _QuranScreenState extends State<QuranScreen> {
  final _service = QuranService();
  late Future<List<Surah>> _surahsFuture;
  String _searchQuery = '';

  @override
  void initState() {
    super.initState();
    _surahsFuture = _service.fetchSurahs();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
          child: TextField(
            onChanged: (val) => setState(() => _searchQuery = val.trim()),
            decoration: InputDecoration(
              hintText: 'ابحث عن سورة (مثال: الكهف، يس، الملك)...',
              prefixIcon: const Icon(
                Icons.search_rounded,
                color: AppTheme.emerald,
              ),
              filled: true,
              fillColor: isDark ? const Color(0xFF1B2220) : Colors.white,
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 18,
                vertical: 14,
              ),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(18),
                borderSide: BorderSide.none,
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(18),
                borderSide: BorderSide(
                  color: AppTheme.emerald.withValues(alpha: 0.12),
                ),
              ),
            ),
          ),
        ),
        Expanded(
          child: FutureBuilder<List<Surah>>(
            future: _surahsFuture,
            builder: (context, snapshot) {
              if (snapshot.connectionState == ConnectionState.waiting) {
                return const Center(child: CircularProgressIndicator());
              }
              if (snapshot.hasError) {
                return Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Text(
                        'تعذر تحميل السور، تأكد من الاتصال بالإنترنت.',
                      ),
                      const SizedBox(height: 12),
                      ElevatedButton(
                        onPressed: () {
                          setState(() {
                            _surahsFuture = _service.fetchSurahs();
                          });
                        },
                        child: const Text('إعادة المحاولة'),
                      ),
                    ],
                  ),
                );
              }

              final all = snapshot.data ?? [];
              final filtered = _searchQuery.isEmpty
                  ? all
                  : all.where((s) {
                      return s.name.contains(_searchQuery) ||
                          s.englishName.toLowerCase().contains(
                            _searchQuery.toLowerCase(),
                          ) ||
                          s.number.toString() == _searchQuery;
                    }).toList();

              return ListView.builder(
                padding: const EdgeInsets.fromLTRB(16, 4, 16, 110),
                itemCount: filtered.length,
                itemBuilder: (context, index) {
                  final surah = filtered[index];
                  return GestureDetector(
                    onTap: () {
                      Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (_) => Directionality(
                            textDirection: TextDirection.rtl,
                            child: SurahReaderScreen(surah: surah),
                          ),
                        ),
                      );
                    },
                    child: Container(
                      margin: const EdgeInsets.only(bottom: 10),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 14,
                      ),
                      decoration: BoxDecoration(
                        color: isDark ? const Color(0xFF1B2220) : Colors.white,
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(
                          color: AppTheme.emerald.withValues(alpha: 0.08),
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withValues(
                              alpha: isDark ? 0.2 : 0.03,
                            ),
                            blurRadius: 10,
                            offset: const Offset(0, 4),
                          ),
                        ],
                      ),
                      child: Row(
                        children: [
                          Container(
                            width: 42,
                            height: 42,
                            decoration: BoxDecoration(
                              gradient: const LinearGradient(
                                colors: [Color(0xFF0F3D30), Color(0xFF1B5E4B)],
                              ),
                              borderRadius: BorderRadius.circular(14),
                            ),
                            alignment: Alignment.center,
                            child: Text(
                              '${surah.number}',
                              style: const TextStyle(
                                color: AppTheme.goldAccent,
                                fontWeight: FontWeight.bold,
                                fontSize: 14,
                              ),
                            ),
                          ),
                          const SizedBox(width: 14),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  surah.name,
                                  style: TextStyle(
                                    fontSize: 17,
                                    fontWeight: FontWeight.bold,
                                    color: isDark
                                        ? Colors.white
                                        : AppTheme.emeraldDark,
                                  ),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  '${surah.revelationLabel} • ${surah.numberOfAyahs} آية',
                                  style: TextStyle(
                                    fontSize: 12,
                                    color: isDark
                                        ? Colors.white54
                                        : Colors.grey.shade600,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          Text(
                            surah.englishName,
                            style: TextStyle(
                              fontSize: 12,
                              color: AppTheme.goldAccent.withValues(alpha: 0.9),
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                },
              );
            },
          ),
        ),
      ],
    );
  }
}

class SurahReaderScreen extends StatefulWidget {
  final Surah surah;

  const SurahReaderScreen({super.key, required this.surah});

  @override
  State<SurahReaderScreen> createState() => _SurahReaderScreenState();
}

class _SurahReaderScreenState extends State<SurahReaderScreen> {
  final _service = QuranService();
  late Future<List<Ayah>> _ayahsFuture;
  double _fontSize = 23;

  @override
  void initState() {
    super.initState();
    _ayahsFuture = _service.fetchSurahAyahs(widget.surah.number);
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final showBismillah = widget.surah.number != 1 && widget.surah.number != 9;

    return Scaffold(
      appBar: AppBar(
        title: Text(
          widget.surah.name,
          style: TextStyle(
            fontWeight: FontWeight.bold,
            color: isDark ? AppTheme.goldAccent : AppTheme.emerald,
          ),
        ),
        actions: [
          IconButton(
            onPressed: () {
              setState(() {
                if (_fontSize > 16) _fontSize -= 2;
              });
            },
            icon: const Icon(Icons.text_decrease_rounded),
            tooltip: 'تصغير الخط',
          ),
          IconButton(
            onPressed: () {
              setState(() {
                if (_fontSize < 36) _fontSize += 2;
              });
            },
            icon: const Icon(Icons.text_increase_rounded),
            tooltip: 'تكبير الخط',
          ),
        ],
      ),
      body: FutureBuilder<List<Ayah>>(
        future: _ayahsFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError) {
            return const Center(
              child: Text('تعذر تحميل الآيات، تأكد من الاتصال بالإنترنت.'),
            );
          }

          final ayahs = snapshot.data ?? [];

          return ListView(
            padding: const EdgeInsets.all(18),
            children: [
              Container(
                padding: const EdgeInsets.all(20),
                margin: const EdgeInsets.only(bottom: 20),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(24),
                  gradient: const LinearGradient(
                    colors: [
                      Color(0xFF0F3D30),
                      Color(0xFF1B5E4B),
                      Color(0xFF287A62),
                    ],
                  ),
                ),
                child: Column(
                  children: [
                    Text(
                      widget.surah.name,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      '${widget.surah.revelationLabel} • ${widget.surah.numberOfAyahs} آية',
                      style: const TextStyle(
                        color: AppTheme.goldAccent,
                        fontSize: 13,
                      ),
                    ),
                    if (showBismillah) ...[
                      const SizedBox(height: 16),
                      const Text(
                        'بِسْمِ اللَّهِ الرَّحْمَٰنِ الرَّحِيمِ',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 20,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.all(22),
                decoration: BoxDecoration(
                  color: isDark ? const Color(0xFF1B2220) : Colors.white,
                  borderRadius: BorderRadius.circular(24),
                  border: Border.all(
                    color: AppTheme.goldAccent.withValues(alpha: 0.3),
                  ),
                ),
                child: RichText(
                  textAlign: TextAlign.justify,
                  text: TextSpan(
                    style: TextStyle(
                      fontSize: _fontSize,
                      height: 2.1,
                      color: isDark
                          ? Colors.white.withValues(alpha: 0.94)
                          : const Color(0xFF1E2A26),
                    ),
                    children: ayahs.map((ayah) {
                      return TextSpan(
                        children: [
                          TextSpan(text: '${ayah.text} '),
                          TextSpan(
                            text: '﴿${ayah.numberInSurah}﴾  ',
                            style: TextStyle(
                              fontSize: _fontSize * 0.78,
                              color: AppTheme.goldAccent,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      );
                    }).toList(),
                  ),
                ),
              ),
              const SizedBox(height: 30),
            ],
          );
        },
      ),
    );
  }
}
