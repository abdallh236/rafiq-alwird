import 'package:flutter/material.dart';
import 'package:rafiq_alwird/core/app_theme.dart';
import 'package:rafiq_alwird/models/content_item.dart';
import 'package:rafiq_alwird/services/content_service.dart';

class MoodsScreen extends StatefulWidget {
  const MoodsScreen({super.key});

  @override
  State<MoodsScreen> createState() => _MoodsScreenState();
}

class _MoodsScreenState extends State<MoodsScreen> {
  final _service = ContentService();
  late Future<List<ContentItem>> _itemsFuture;
  String _selectedMood = 'anxiety';

  final _moods = [
    {
      'tag': 'anxiety',
      'label': 'قلق أو ضيق',
      'icon': Icons.spa_rounded,
      'c1': const Color(0xFF1B5E4B),
      'c2': const Color(0xFF2D8A70),
    },
    {
      'tag': 'work_study',
      'label': 'الشغل والمذاكرة',
      'icon': Icons.menu_book_rounded,
      'c1': const Color(0xFF2B4C7E),
      'c2': const Color(0xFF436FA8),
    },
    {
      'tag': 'gratitude',
      'label': 'شكر وحمد',
      'icon': Icons.favorite_rounded,
      'c1': const Color(0xFF8C6226),
      'c2': const Color(0xFFC89B4B),
    },
    {
      'tag': 'peace',
      'label': 'هدوء وسكينة',
      'icon': Icons.nights_stay_rounded,
      'c1': const Color(0xFF3E3A5C),
      'c2': const Color(0xFF635D8A),
    },
    {
      'tag': 'morning_azkar',
      'label': 'طاقة الصباح',
      'icon': Icons.wb_sunny_rounded,
      'c1': const Color(0xFF9C5C24),
      'c2': const Color(0xFFD68D45),
    },
    {
      'tag': 'evening_azkar',
      'label': 'ختام اليوم',
      'icon': Icons.bedtime_rounded,
      'c1': const Color(0xFF1E3A3F),
      'c2': const Color(0xFF325E66),
    },
  ];

  @override
  void initState() {
    super.initState();
    _itemsFuture = _service.fetchAllContent();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 110),
      children: [
        Text(
          'اختر شعورك أو موقفك الآن لتجد ما يطمئن قلبك',
          style: TextStyle(
            fontSize: 14,
            color: isDark ? Colors.white60 : Colors.grey.shade700,
          ),
        ),
        const SizedBox(height: 14),
        GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 2,
            childAspectRatio: 2.25,
            crossAxisSpacing: 12,
            mainAxisSpacing: 12,
          ),
          itemCount: _moods.length,
          itemBuilder: (context, index) {
            final mood = _moods[index];
            final tag = mood['tag'] as String;
            final isSelected = _selectedMood == tag;
            final c1 = mood['c1'] as Color;
            final c2 = mood['c2'] as Color;

            return GestureDetector(
              onTap: () => setState(() => _selectedMood = tag),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 220),
                padding: const EdgeInsets.symmetric(horizontal: 14),
                decoration: BoxDecoration(
                  gradient: isSelected
                      ? LinearGradient(
                          colors: [c1, c2],
                          begin: Alignment.topRight,
                          end: Alignment.bottomLeft,
                        )
                      : null,
                  color: isSelected
                      ? null
                      : (isDark ? const Color(0xFF1B2220) : Colors.white),
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(
                    color: isSelected
                        ? Colors.transparent
                        : c1.withValues(alpha: 0.2),
                  ),
                  boxShadow: isSelected
                      ? [
                          BoxShadow(
                            color: c1.withValues(alpha: 0.32),
                            blurRadius: 12,
                            offset: const Offset(0, 5),
                          ),
                        ]
                      : null,
                ),
                child: Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: isSelected
                            ? Colors.white.withValues(alpha: 0.2)
                            : c1.withValues(alpha: 0.12),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Icon(
                        mood['icon'] as IconData,
                        size: 20,
                        color: isSelected ? Colors.white : c1,
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        mood['label'] as String,
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.bold,
                          color: isSelected
                              ? Colors.white
                              : (isDark
                                    ? Colors.white.withValues(alpha: 0.85)
                                    : c1),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        ),
        const SizedBox(height: 22),
        FutureBuilder<List<ContentItem>>(
          future: _itemsFuture,
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const Padding(
                padding: EdgeInsets.all(32),
                child: Center(child: CircularProgressIndicator()),
              );
            }
            final all = snapshot.data ?? [];
            final filtered = all.where((item) {
              return item.moodTag == _selectedMood ||
                  item.category == _selectedMood;
            }).toList();

            if (filtered.isEmpty) {
              return Container(
                padding: const EdgeInsets.all(28),
                decoration: BoxDecoration(
                  color: isDark ? const Color(0xFF1B2220) : Colors.white,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: const Center(
                  child: Text('لا توجد أدعية مضافة لهذه الحالة بعد.'),
                ),
              );
            }

            return Column(
              children: filtered.map((item) {
                return Container(
                  width: double.infinity,
                  margin: const EdgeInsets.only(bottom: 14),
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: isDark ? const Color(0xFF1B2220) : Colors.white,
                    borderRadius: BorderRadius.circular(22),
                    border: Border.all(
                      color: AppTheme.emerald.withValues(alpha: 0.08),
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(
                          alpha: isDark ? 0.25 : 0.04,
                        ),
                        blurRadius: 14,
                        offset: const Offset(0, 6),
                      ),
                    ],
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          const Icon(
                            Icons.auto_awesome_rounded,
                            color: AppTheme.goldAccent,
                            size: 18,
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              item.title,
                              style: TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 16,
                                color: isDark
                                    ? AppTheme.goldAccent
                                    : AppTheme.emerald,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      Text(
                        item.bodyText,
                        style: TextStyle(
                          fontSize: 18,
                          height: 1.9,
                          color: isDark
                              ? Colors.white.withValues(alpha: 0.92)
                              : const Color(0xFF22302B),
                        ),
                      ),
                      if (item.virtueOrTafsir != null) ...[
                        const SizedBox(height: 14),
                        Container(
                          width: double.infinity,
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: AppTheme.emerald.withValues(
                              alpha: isDark ? 0.2 : 0.07,
                            ),
                            borderRadius: BorderRadius.circular(14),
                          ),
                          child: Text(
                            item.virtueOrTafsir!,
                            style: TextStyle(
                              fontSize: 13,
                              height: 1.6,
                              color: isDark
                                  ? Colors.white70
                                  : AppTheme.emeraldDark,
                            ),
                          ),
                        ),
                      ],
                    ],
                  ),
                );
              }).toList(),
            );
          },
        ),
      ],
    );
  }
}
