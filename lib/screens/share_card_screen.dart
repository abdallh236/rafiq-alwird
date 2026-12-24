import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:rafiq_alwird/core/app_theme.dart';

class ShareCardScreen extends StatefulWidget {
  final String title;
  final String bodyText;

  const ShareCardScreen({
    super.key,
    required this.title,
    required this.bodyText,
  });

  @override
  State<ShareCardScreen> createState() => _ShareCardScreenState();
}

class _ShareCardScreenState extends State<ShareCardScreen> {
  int _selectedTheme = 0;

  final _themes = [
    {
      'name': 'زمردي',
      'colors': [
        const Color(0xFF0F3D30),
        const Color(0xFF1B5E4B),
        const Color(0xFF287A62),
      ],
      'textColor': Colors.white,
      'accentColor': AppTheme.goldAccent,
    },
    {
      'name': 'ليلي ذهبي',
      'colors': [
        const Color(0xFF121615),
        const Color(0xFF1E2623),
        const Color(0xFF0E1110),
      ],
      'textColor': Colors.white,
      'accentColor': const Color(0xFFE5C478),
    },
    {
      'name': 'رملي هادئ',
      'colors': [
        const Color(0xFFFBF8F1),
        const Color(0xFFF2EBDC),
        const Color(0xFFEAE0CA),
      ],
      'textColor': const Color(0xFF124033),
      'accentColor': const Color(0xFF9C7A32),
    },
  ];

  Future<void> _copyText() async {
    final fullText =
        '${widget.title}\n\n${widget.bodyText}\n\n— تطبيق رفيق الورد';
    await Clipboard.setData(ClipboardData(text: fullText));
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('تم نسخ النص بنجاح ✓'),
        backgroundColor: AppTheme.emerald,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final theme = _themes[_selectedTheme];
    final colors = theme['colors'] as List<Color>;
    final textColor = theme['textColor'] as Color;
    final accentColor = theme['accentColor'] as Color;

    return Scaffold(
      appBar: AppBar(
        title: Text(
          'بطاقة مشاركة',
          style: TextStyle(
            fontWeight: FontWeight.bold,
            color: isDark ? AppTheme.goldAccent : AppTheme.emerald,
          ),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Container(
            constraints: const BoxConstraints(minHeight: 360),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(28),
              gradient: LinearGradient(
                colors: colors,
                begin: Alignment.topRight,
                end: Alignment.bottomLeft,
              ),
              border: Border.all(
                color: accentColor.withValues(alpha: 0.45),
                width: 1.5,
              ),
              boxShadow: [
                BoxShadow(
                  color: colors.first.withValues(alpha: 0.3),
                  blurRadius: 24,
                  offset: const Offset(0, 12),
                ),
              ],
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(28),
              child: Stack(
                children: [
                  Positioned.fill(
                    child: CustomPaint(
                      painter: _CardPatternPainter(
                        color: accentColor.withValues(alpha: 0.09),
                      ),
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 26,
                      vertical: 34,
                    ),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.auto_awesome_rounded,
                          color: accentColor,
                          size: 28,
                        ),
                        const SizedBox(height: 14),
                        Text(
                          widget.title,
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            color: accentColor,
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 22),
                        Text(
                          widget.bodyText,
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            color: textColor,
                            fontSize: 21,
                            height: 2.0,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const SizedBox(height: 28),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 14,
                            vertical: 6,
                          ),
                          decoration: BoxDecoration(
                            color: accentColor.withValues(alpha: 0.16),
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Text(
                            'رفيق الورد',
                            style: TextStyle(
                              color: accentColor,
                              fontSize: 12,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 24),
          Text(
            'اختر تصميم البطاقة',
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.bold,
              color: isDark ? Colors.white70 : AppTheme.emeraldDark,
            ),
          ),
          const SizedBox(height: 12),
          Row(
            children: List.generate(_themes.length, (index) {
              final item = _themes[index];
              final active = index == _selectedTheme;
              final swatch = (item['colors'] as List<Color>)[1];
              return Expanded(
                child: GestureDetector(
                  onTap: () => setState(() => _selectedTheme = index),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 220),
                    margin: const EdgeInsets.symmetric(horizontal: 4),
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    decoration: BoxDecoration(
                      color: isDark ? const Color(0xFF1B2220) : Colors.white,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(
                        color: active
                            ? AppTheme.goldAccent
                            : Colors.grey.withValues(alpha: 0.2),
                        width: active ? 2 : 1,
                      ),
                    ),
                    child: Column(
                      children: [
                        Container(
                          width: 26,
                          height: 26,
                          decoration: BoxDecoration(
                            color: swatch,
                            shape: BoxShape.circle,
                            border: Border.all(
                              color: AppTheme.goldAccent.withValues(alpha: 0.5),
                            ),
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          item['name'] as String,
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.bold,
                            color: isDark ? Colors.white : AppTheme.emeraldDark,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              );
            }),
          ),
          const SizedBox(height: 22),
          ElevatedButton.icon(
            onPressed: _copyText,
            style: ElevatedButton.styleFrom(
              backgroundColor: AppTheme.emerald,
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(vertical: 15),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
            ),
            icon: const Icon(Icons.copy_rounded),
            label: const Text(
              'نسخ النص للمشاركة',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
          ),
        ],
      ),
    );
  }
}

class _CardPatternPainter extends CustomPainter {
  final Color color;

  _CardPatternPainter({required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.1;

    const double step = 70;
    for (double x = -step; x < size.width + step; x += step) {
      for (double y = -step; y < size.height + step; y += step) {
        final center = Offset(x, y);
        final path = Path();
        for (int i = 0; i < 8; i++) {
          final angle = (i * math.pi) / 4;
          final p = Offset(
            center.dx + 20 * math.cos(angle),
            center.dy + 20 * math.sin(angle),
          );
          if (i == 0) {
            path.moveTo(p.dx, p.dy);
          } else {
            path.lineTo(p.dx, p.dy);
          }
        }
        path.close();
        canvas.drawPath(path, paint);
      }
    }
  }

  @override
  bool shouldRepaint(covariant _CardPatternPainter oldDelegate) =>
      oldDelegate.color != color;
}
