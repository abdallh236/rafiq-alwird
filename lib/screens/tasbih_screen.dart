import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:rafiq_alwird/core/app_theme.dart';

class TasbihScreen extends StatefulWidget {
  const TasbihScreen({super.key});

  @override
  State<TasbihScreen> createState() => _TasbihScreenState();
}

class _TasbihScreenState extends State<TasbihScreen> {
  final _azkar = [
    {'text': 'سُبْحَانَ اللَّهِ', 'subtitle': 'تنزيه لله وتعظيم'},
    {'text': 'الْحَمْدُ لِلَّهِ', 'subtitle': 'تملأ الميزان'},
    {'text': 'اللَّهُ أَكْبَرُ', 'subtitle': 'أعظم من كل شيء'},
    {'text': 'لَا إِلَٰهَ إِلَّا اللَّهُ', 'subtitle': 'أفضل الذكر'},
    {'text': 'أَسْتَغْفِرُ اللَّهَ', 'subtitle': 'باب الفرج والرزق'},
  ];

  int _selectedIndex = 0;
  int _count = 0;
  int _target = 33;
  int _totalSession = 0;
  int _completedRounds = 0;
  bool _isPressed = false;

  void _increment() {
    HapticFeedback.lightImpact();
    setState(() {
      _count++;
      _totalSession++;
      if (_count >= _target) {
        HapticFeedback.mediumImpact();
        _completedRounds++;
        _count = 0;
      }
    });
  }

  void _reset() {
    setState(() {
      _count = 0;
    });
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final current = _azkar[_selectedIndex];
    final progress = (_count / _target).clamp(0.0, 1.0);

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 110),
      children: [
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: List.generate(_azkar.length, (index) {
              final active = index == _selectedIndex;
              return GestureDetector(
                onTap: () {
                  setState(() {
                    _selectedIndex = index;
                    _count = 0;
                  });
                },
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 220),
                  margin: const EdgeInsets.only(left: 8),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 10,
                  ),
                  decoration: BoxDecoration(
                    gradient: active
                        ? const LinearGradient(
                            colors: [Color(0xFF0F3D30), Color(0xFF1B5E4B)],
                          )
                        : null,
                    color: active
                        ? null
                        : (isDark ? const Color(0xFF1B2220) : Colors.white),
                    borderRadius: BorderRadius.circular(18),
                    border: Border.all(
                      color: active
                          ? Colors.transparent
                          : AppTheme.emerald.withValues(alpha: 0.14),
                    ),
                  ),
                  child: Text(
                    _azkar[index]['text']!,
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.bold,
                      color: active
                          ? AppTheme.goldAccent
                          : (isDark ? Colors.white70 : AppTheme.emeraldDark),
                    ),
                  ),
                ),
              );
            }),
          ),
        ),
        const SizedBox(height: 22),
        Container(
          padding: const EdgeInsets.all(22),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(28),
            gradient: const LinearGradient(
              colors: [Color(0xFF0F3D30), Color(0xFF1B5E4B), Color(0xFF287A62)],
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
            children: [
              Text(
                current['text']!,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 28,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                current['subtitle']!,
                style: const TextStyle(
                  color: AppTheme.goldAccent,
                  fontSize: 13,
                  fontWeight: FontWeight.w500,
                ),
              ),
              const SizedBox(height: 18),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [33, 99, 100].map((goal) {
                  final active = _target == goal;
                  return GestureDetector(
                    onTap: () {
                      setState(() {
                        _target = goal;
                        _count = 0;
                      });
                    },
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 200),
                      margin: const EdgeInsets.symmetric(horizontal: 6),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 6,
                      ),
                      decoration: BoxDecoration(
                        color: active
                            ? AppTheme.goldAccent
                            : Colors.white.withValues(alpha: 0.14),
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: Text(
                        '$goal',
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          color: active
                              ? const Color(0xFF103227)
                              : Colors.white,
                        ),
                      ),
                    ),
                  );
                }).toList(),
              ),
            ],
          ),
        ),
        const SizedBox(height: 30),
        Center(
          child: GestureDetector(
            onTapDown: (_) => setState(() => _isPressed = true),
            onTapUp: (_) {
              setState(() => _isPressed = false);
              _increment();
            },
            onTapCancel: () => setState(() => _isPressed = false),
            child: AnimatedScale(
              scale: _isPressed ? 0.94 : 1.0,
              duration: const Duration(milliseconds: 110),
              child: SizedBox(
                width: 230,
                height: 230,
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    CustomPaint(
                      size: const Size(230, 230),
                      painter: _TasbihRingPainter(
                        progress: progress,
                        isDark: isDark,
                      ),
                    ),
                    Container(
                      width: 176,
                      height: 176,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: isDark ? const Color(0xFF1B2220) : Colors.white,
                        boxShadow: [
                          BoxShadow(
                            color: AppTheme.emerald.withValues(
                              alpha: isDark ? 0.35 : 0.14,
                            ),
                            blurRadius: 24,
                            offset: const Offset(0, 8),
                          ),
                        ],
                      ),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(
                            '$_count',
                            style: TextStyle(
                              fontSize: 56,
                              fontWeight: FontWeight.bold,
                              color: isDark
                                  ? AppTheme.goldAccent
                                  : AppTheme.emerald,
                            ),
                          ),
                          Text(
                            'من $_target',
                            style: TextStyle(
                              fontSize: 13,
                              color: isDark
                                  ? Colors.white54
                                  : Colors.grey.shade600,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
        const SizedBox(height: 26),
        Row(
          children: [
            Expanded(
              child: _buildStatTile(
                'الإجمالي',
                '$_totalSession',
                Icons.all_inclusive_rounded,
                isDark,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _buildStatTile(
                'الدورات',
                '$_completedRounds',
                Icons.replay_circle_filled_rounded,
                isDark,
              ),
            ),
            const SizedBox(width: 12),
            GestureDetector(
              onTap: _reset,
              child: Container(
                height: 74,
                width: 74,
                decoration: BoxDecoration(
                  color: AppTheme.goldAccent.withValues(alpha: 0.18),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: const Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.refresh_rounded, color: Color(0xFF9C7A32)),
                    SizedBox(height: 4),
                    Text(
                      'تصفير',
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF9C7A32),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildStatTile(
    String label,
    String value,
    IconData icon,
    bool isDark,
  ) {
    return Container(
      height: 74,
      padding: const EdgeInsets.symmetric(horizontal: 14),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF1B2220) : Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppTheme.emerald.withValues(alpha: 0.08)),
      ),
      child: Row(
        children: [
          Icon(icon, color: AppTheme.emerald, size: 22),
          const SizedBox(width: 10),
          Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                value,
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: isDark ? Colors.white : AppTheme.emeraldDark,
                ),
              ),
              Text(
                label,
                style: TextStyle(
                  fontSize: 11,
                  color: isDark ? Colors.white54 : Colors.grey.shade600,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _TasbihRingPainter extends CustomPainter {
  final double progress;
  final bool isDark;

  _TasbihRingPainter({required this.progress, required this.isDark});

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.width / 2 - 10;

    final trackPaint = Paint()
      ..color = AppTheme.emerald.withValues(alpha: isDark ? 0.25 : 0.12)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 12;

    canvas.drawCircle(center, radius, trackPaint);

    final progressPaint = Paint()
      ..shader = const SweepGradient(
        colors: [Color(0xFF1B5E4B), Color(0xFFD8B76E), Color(0xFF287A62)],
      ).createShader(Rect.fromCircle(center: center, radius: radius))
      ..style = PaintingStyle.stroke
      ..strokeWidth = 12
      ..strokeCap = StrokeCap.round;

    canvas.drawArc(
      Rect.fromCircle(center: center, radius: radius),
      -math.pi / 2,
      2 * math.pi * progress,
      false,
      progressPaint,
    );
  }

  @override
  bool shouldRepaint(covariant _TasbihRingPainter oldDelegate) {
    return oldDelegate.progress != progress || oldDelegate.isDark != isDark;
  }
}
