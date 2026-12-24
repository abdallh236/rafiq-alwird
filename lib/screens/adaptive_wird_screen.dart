import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:rafiq_alwird/core/app_theme.dart';
import 'package:rafiq_alwird/models/content_item.dart';
import 'package:rafiq_alwird/services/content_service.dart';

class AdaptiveWirdScreen extends StatefulWidget {
  const AdaptiveWirdScreen({super.key});

  @override
  State<AdaptiveWirdScreen> createState() => _AdaptiveWirdScreenState();
}

class _AdaptiveWirdScreenState extends State<AdaptiveWirdScreen> {
  final _service = ContentService();
  late Future<List<ContentItem>> _itemsFuture;
  int _selectedMinutes = 2;
  final Set<int> _completedIds = {};

  @override
  void initState() {
    super.initState();
    _itemsFuture = _service.fetchAllContent();
  }

  String _getGreeting() {
    final hour = DateTime.now().hour;
    if (hour < 12) return 'صباح الطمأنينة والبركة';
    if (hour < 18) return 'طاب يومك بذكر الله';
    return 'مساء السكينة والرضا';
  }

  List<ContentItem> _buildAdaptiveWird(List<ContentItem> items) {
    final int maxSeconds = _selectedMinutes * 60;
    final List<ContentItem> selected = [];
    int totalSeconds = 0;

    for (final item in items) {
      if (totalSeconds + item.estimatedSeconds <= maxSeconds ||
          selected.isEmpty) {
        selected.add(item);
        totalSeconds += item.estimatedSeconds;
      }
    }
    return selected;
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return FutureBuilder<List<ContentItem>>(
      future: _itemsFuture,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }
        if (snapshot.hasError) {
          return Center(child: Text('حدث خطأ في التحميل: ${snapshot.error}'));
        }

        final wirdItems = _buildAdaptiveWird(snapshot.data ?? []);
        final doneCount = wirdItems
            .where((e) => _completedIds.contains(e.id))
            .length;
        final progress = wirdItems.isEmpty ? 0.0 : doneCount / wirdItems.length;

        return ListView(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 110),
          children: [
            _buildHeroBanner(progress, doneCount, wirdItems.length),
            const SizedBox(height: 18),
            _buildTimeSelector(isDark),
            const SizedBox(height: 22),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'وردك المقترح الآن',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: isDark ? Colors.white : AppTheme.emeraldDark,
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 5,
                  ),
                  decoration: BoxDecoration(
                    color: AppTheme.emerald.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    '${wirdItems.length} أذكار',
                    style: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                      color: AppTheme.emerald,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            if (wirdItems.isEmpty)
              const Padding(
                padding: EdgeInsets.all(24),
                child: Center(child: Text('لا توجد عناصر متاحة حالياً.')),
              )
            else
              ...wirdItems.map((item) => _buildWirdCard(item, isDark)),
          ],
        );
      },
    );
  }

  Widget _buildHeroBanner(double progress, int done, int total) {
    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(28),
        gradient: const LinearGradient(
          colors: [Color(0xFF0F3D30), Color(0xFF1B5E4B), Color(0xFF287A62)],
          begin: Alignment.topRight,
          end: Alignment.bottomLeft,
        ),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF1B5E4B).withValues(alpha: 0.35),
            blurRadius: 22,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(28),
        child: Stack(
          children: [
            Positioned.fill(
              child: CustomPaint(painter: _IslamicPatternPainter()),
            ),
            Padding(
              padding: const EdgeInsets.all(22),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.white.withValues(alpha: 0.14),
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: const Text(
                            'رفيق الورد اليومي',
                            style: TextStyle(
                              color: AppTheme.goldAccent,
                              fontSize: 11,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                        const SizedBox(height: 12),
                        Text(
                          _getGreeting(),
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                            height: 1.3,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          done == total && total > 0
                              ? 'ما شاء الله، أتممت وردك!'
                              : 'أنجزت $done من $total في هذه الجلسة',
                          style: TextStyle(
                            color: Colors.white.withValues(alpha: 0.85),
                            fontSize: 13,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 14),
                  SizedBox(
                    width: 82,
                    height: 82,
                    child: TweenAnimationBuilder<double>(
                      tween: Tween(begin: 0, end: progress),
                      duration: const Duration(milliseconds: 500),
                      builder: (context, value, _) {
                        return Stack(
                          alignment: Alignment.center,
                          children: [
                            SizedBox(
                              width: 82,
                              height: 82,
                              child: CircularProgressIndicator(
                                value: value,
                                strokeWidth: 7,
                                backgroundColor: Colors.white.withValues(
                                  alpha: 0.18,
                                ),
                                valueColor: const AlwaysStoppedAnimation(
                                  AppTheme.goldAccent,
                                ),
                                strokeCap: StrokeCap.round,
                              ),
                            ),
                            Text(
                              '${(value * 100).round()}%',
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 17,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        );
                      },
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTimeSelector(bool isDark) {
    final options = [
      {'mins': 1, 'label': 'دقيقة'},
      {'mins': 2, 'label': 'دقيقتين'},
      {'mins': 5, 'label': '5 دقائق'},
      {'mins': 10, 'label': '10 دقائق'},
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'معك كام دقيقة فاضية دلوقتي؟',
          style: TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w600,
            color: isDark ? Colors.white70 : Colors.grey.shade800,
          ),
        ),
        const SizedBox(height: 10),
        Row(
          children: options.map((opt) {
            final mins = opt['mins'] as int;
            final label = opt['label'] as String;
            final active = _selectedMinutes == mins;
            return Expanded(
              child: GestureDetector(
                onTap: () => setState(() => _selectedMinutes = mins),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 220),
                  margin: const EdgeInsets.symmetric(horizontal: 4),
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  decoration: BoxDecoration(
                    gradient: active
                        ? const LinearGradient(
                            colors: [Color(0xFFD8B76E), Color(0xFFB88E3F)],
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                          )
                        : null,
                    color: active
                        ? null
                        : (isDark ? const Color(0xFF1E2623) : Colors.white),
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(
                      color: active
                          ? Colors.transparent
                          : AppTheme.emerald.withValues(alpha: 0.15),
                    ),
                    boxShadow: active
                        ? [
                            BoxShadow(
                              color: AppTheme.goldAccent.withValues(
                                alpha: 0.35,
                              ),
                              blurRadius: 10,
                              offset: const Offset(0, 4),
                            ),
                          ]
                        : null,
                  ),
                  child: Text(
                    label,
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.bold,
                      color: active
                          ? const Color(0xFF103227)
                          : (isDark ? Colors.white70 : AppTheme.emerald),
                    ),
                  ),
                ),
              ),
            );
          }).toList(),
        ),
      ],
    );
  }

  Widget _buildWirdCard(ContentItem item, bool isDark) {
    final isDone = _completedIds.contains(item.id);

    return GestureDetector(
      onTap: () {
        setState(() {
          if (isDone) {
            _completedIds.remove(item.id);
          } else {
            _completedIds.add(item.id);
          }
        });
      },
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 250),
        margin: const EdgeInsets.only(bottom: 14),
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(
          color: isDone
              ? AppTheme.emerald.withValues(alpha: isDark ? 0.25 : 0.08)
              : (isDark ? const Color(0xFF1B2220) : Colors.white),
          borderRadius: BorderRadius.circular(22),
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
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  width: 36,
                  height: 36,
                  decoration: BoxDecoration(
                    color: isDone
                        ? AppTheme.goldAccent
                        : AppTheme.emerald.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(
                    isDone ? Icons.check_rounded : Icons.auto_awesome_rounded,
                    color: isDone ? const Color(0xFF103227) : AppTheme.emerald,
                    size: 20,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    item.title,
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: isDark ? Colors.white : AppTheme.emeraldDark,
                      decoration: isDone ? TextDecoration.lineThrough : null,
                    ),
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: AppTheme.goldAccent.withValues(alpha: 0.15),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    '${item.estimatedSeconds} ث',
                    style: const TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF9C7A32),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),
            Text(
              item.bodyText,
              style: TextStyle(
                fontSize: 17,
                height: 1.85,
                color: isDark
                    ? Colors.white.withValues(alpha: 0.92)
                    : const Color(0xFF22302B),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _IslamicPatternPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Colors.white.withValues(alpha: 0.06)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.2;

    const double step = 64;
    for (double x = -step; x < size.width + step; x += step) {
      for (double y = -step; y < size.height + step; y += step) {
        _drawEightPointStar(canvas, Offset(x, y), 20, paint);
      }
    }
  }

  void _drawEightPointStar(
    Canvas canvas,
    Offset center,
    double r,
    Paint paint,
  ) {
    final path = Path();
    for (int i = 0; i < 8; i++) {
      final angle = (i * math.pi) / 4;
      final point = Offset(
        center.dx + r * math.cos(angle),
        center.dy + r * math.sin(angle),
      );
      if (i == 0) {
        path.moveTo(point.dx, point.dy);
      } else {
        path.lineTo(point.dx, point.dy);
      }
    }
    path.close();
    canvas.drawPath(path, paint);

    canvas.save();
    canvas.translate(center.dx, center.dy);
    canvas.rotate(math.pi / 4);
    canvas.drawRect(
      Rect.fromCenter(center: Offset.zero, width: r * 1.15, height: r * 1.15),
      paint,
    );
    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
