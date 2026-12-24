import 'package:flutter/material.dart';
import 'package:rafiq_alwird/core/app_theme.dart';
import 'package:rafiq_alwird/models/content_item.dart';
import 'package:rafiq_alwird/screens/share_card_screen.dart';
import 'package:rafiq_alwird/services/content_service.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final _service = ContentService();
  late Future<List<ContentItem>> _itemsFuture;
  String _selectedCategory = 'all';
  final Map<int, int> _progressCounts = {};

  final _filters = [
    {'value': 'all', 'label': 'الكل', 'icon': Icons.apps_rounded},
    {
      'value': 'morning_azkar',
      'label': 'الصباح',
      'icon': Icons.wb_sunny_rounded,
    },
    {
      'value': 'evening_azkar',
      'label': 'المساء',
      'icon': Icons.nights_stay_rounded,
    },
    {
      'value': 'dua',
      'label': 'أدعية',
      'icon': Icons.volunteer_activism_rounded,
    },
  ];

  @override
  void initState() {
    super.initState();
    _itemsFuture = _service.fetchAllContent();
  }

  void _showTafsirSheet(ContentItem item) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    showModalBottomSheet(
      context: context,
      backgroundColor: isDark ? const Color(0xFF1A2220) : Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      builder: (context) => Directionality(
        textDirection: TextDirection.rtl,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(24, 14, 24, 28),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Container(
                  width: 44,
                  height: 4,
                  decoration: BoxDecoration(
                    color: Colors.grey.withValues(alpha: 0.3),
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
              ),
              const SizedBox(height: 20),
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: AppTheme.goldAccent.withValues(alpha: 0.18),
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: const Icon(
                      Icons.lightbulb_rounded,
                      color: AppTheme.goldAccent,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      item.title,
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: isDark ? AppTheme.goldAccent : AppTheme.emerald,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              Text(
                item.virtueOrTafsir ??
                    'ذكر مأثور يطمئن به القلب وتتنزل به البركة والسكينة.',
                style: TextStyle(
                  fontSize: 16,
                  height: 1.8,
                  color: isDark
                      ? Colors.white.withValues(alpha: 0.9)
                      : const Color(0xFF2B3A35),
                ),
              ),
              const SizedBox(height: 18),
            ],
          ),
        ),
      ),
    );
  }

  String _categoryLabel(String category) {
    switch (category) {
      case 'morning_azkar':
        return 'أذكار الصباح';
      case 'evening_azkar':
        return 'أذكار المساء';
      case 'dua':
        return 'دعاء';
      default:
        return 'ذكر';
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return SafeArea(
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 6),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'الأذكار والأدعية',
                      style: TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.bold,
                        color: isDark ? AppTheme.goldAccent : AppTheme.emerald,
                      ),
                    ),
                    Text(
                      'حصن المسلم اليومي بتجربة هادئة',
                      style: TextStyle(
                        fontSize: 12,
                        color: isDark ? Colors.white54 : Colors.grey.shade600,
                      ),
                    ),
                  ],
                ),
                Container(
                  decoration: BoxDecoration(
                    color: AppTheme.emerald.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: IconButton(
                    icon: const Icon(
                      Icons.refresh_rounded,
                      color: AppTheme.emerald,
                    ),
                    onPressed: () {
                      setState(() {
                        _itemsFuture = _service.fetchAllContent();
                      });
                    },
                  ),
                ),
              ],
            ),
          ),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
            child: Row(
              children: _filters.map((f) {
                final val = f['value'] as String;
                final label = f['label'] as String;
                final icon = f['icon'] as IconData;
                final isSelected = _selectedCategory == val;

                return GestureDetector(
                  onTap: () => setState(() => _selectedCategory = val),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 220),
                    margin: const EdgeInsets.only(left: 8),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 10,
                    ),
                    decoration: BoxDecoration(
                      gradient: isSelected
                          ? const LinearGradient(
                              colors: [Color(0xFF0F3D30), Color(0xFF1B5E4B)],
                            )
                          : null,
                      color: isSelected
                          ? null
                          : (isDark ? const Color(0xFF1B2220) : Colors.white),
                      borderRadius: BorderRadius.circular(18),
                      border: Border.all(
                        color: isSelected
                            ? Colors.transparent
                            : AppTheme.emerald.withValues(alpha: 0.14),
                      ),
                      boxShadow: isSelected
                          ? [
                              BoxShadow(
                                color: AppTheme.emerald.withValues(alpha: 0.25),
                                blurRadius: 10,
                                offset: const Offset(0, 4),
                              ),
                            ]
                          : null,
                    ),
                    child: Row(
                      children: [
                        Icon(
                          icon,
                          size: 16,
                          color: isSelected
                              ? AppTheme.goldAccent
                              : (isDark ? Colors.white60 : AppTheme.emerald),
                        ),
                        const SizedBox(width: 6),
                        Text(
                          label,
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.bold,
                            color: isSelected
                                ? Colors.white
                                : (isDark
                                      ? Colors.white70
                                      : AppTheme.emeraldDark),
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              }).toList(),
            ),
          ),
          Expanded(
            child: FutureBuilder<List<ContentItem>>(
              future: _itemsFuture,
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                }
                if (snapshot.hasError) {
                  return Center(
                    child: Padding(
                      padding: const EdgeInsets.all(24),
                      child: Text(
                        'تعذر الاتصال بقاعدة البيانات:\n${snapshot.error}',
                        textAlign: TextAlign.center,
                      ),
                    ),
                  );
                }

                final allItems = snapshot.data ?? [];
                final filtered = _selectedCategory == 'all'
                    ? allItems
                    : allItems
                          .where((i) => i.category == _selectedCategory)
                          .toList();

                if (filtered.isEmpty) {
                  return const Center(
                    child: Text('لا يوجد محتوى في هذا القسم حالياً.'),
                  );
                }

                return ListView.builder(
                  padding: const EdgeInsets.fromLTRB(16, 6, 16, 110),
                  itemCount: filtered.length,
                  itemBuilder: (context, index) =>
                      _buildContentCard(filtered[index], isDark),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildContentCard(ContentItem item, bool isDark) {
    final current = _progressCounts[item.id] ?? 0;
    final isDone = current >= item.repeatCount;
    final ratio = item.repeatCount == 0
        ? 1.0
        : (current / item.repeatCount).clamp(0.0, 1.0);

    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF1B2220) : Colors.white,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(
          color: isDone
              ? AppTheme.goldAccent.withValues(alpha: 0.7)
              : AppTheme.emerald.withValues(alpha: 0.08),
          width: isDone ? 1.5 : 1,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: isDark ? 0.25 : 0.04),
            blurRadius: 14,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: AppTheme.emerald.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    _categoryLabel(item.category),
                    style: const TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.bold,
                      color: AppTheme.emerald,
                    ),
                  ),
                ),
                const Spacer(),
                Icon(
                  Icons.schedule_rounded,
                  size: 14,
                  color: Colors.grey.shade500,
                ),
                const SizedBox(width: 4),
                Text(
                  '${item.estimatedSeconds} ث',
                  style: TextStyle(fontSize: 12, color: Colors.grey.shade500),
                ),
              ],
            ),
            const SizedBox(height: 10),
            Text(
              item.title,
              style: TextStyle(
                fontSize: 17,
                fontWeight: FontWeight.bold,
                color: isDark ? AppTheme.goldAccent : AppTheme.emeraldDark,
              ),
            ),
            const SizedBox(height: 10),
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
            const SizedBox(height: 14),
            ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: LinearProgressIndicator(
                value: ratio,
                minHeight: 6,
                backgroundColor: AppTheme.emerald.withValues(alpha: 0.1),
                valueColor: AlwaysStoppedAnimation(
                  isDone ? AppTheme.goldAccent : AppTheme.emerald,
                ),
              ),
            ),
            const SizedBox(height: 14),
            Row(
              children: [
                TextButton.icon(
                  onPressed: () => _showTafsirSheet(item),
                  icon: const Icon(Icons.lightbulb_outline_rounded, size: 18),
                  label: const Text('تدبر وفضل'),
                  style: TextButton.styleFrom(
                    foregroundColor: isDark
                        ? AppTheme.goldAccent
                        : AppTheme.emerald,
                  ),
                ),
                IconButton(
                  onPressed: () {
                    Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (_) => Directionality(
                          textDirection: TextDirection.rtl,
                          child: ShareCardScreen(
                            title: item.title,
                            bodyText: item.bodyText,
                          ),
                        ),
                      ),
                    );
                  },
                  icon: Icon(
                    Icons.share_rounded,
                    size: 20,
                    color: isDark ? AppTheme.goldAccent : AppTheme.emerald,
                  ),
                  tooltip: 'بطاقة مشاركة',
                ),
                const Spacer(),
                ElevatedButton.icon(
                  onPressed: () {
                    setState(() {
                      if (!isDone) _progressCounts[item.id] = current + 1;
                    });
                  },
                  style: ElevatedButton.styleFrom(
                    elevation: 0,
                    backgroundColor: isDone
                        ? AppTheme.goldAccent
                        : AppTheme.emerald,
                    foregroundColor: isDone
                        ? const Color(0xFF103227)
                        : Colors.white,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 18,
                      vertical: 10,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                  icon: Icon(
                    isDone
                        ? Icons.check_circle_rounded
                        : Icons.touch_app_rounded,
                    size: 18,
                  ),
                  label: Text(
                    isDone ? 'تم بحمد الله' : '$current / ${item.repeatCount}',
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
