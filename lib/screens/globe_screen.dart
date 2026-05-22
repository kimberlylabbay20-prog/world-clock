import 'dart:math';
import 'package:flutter/material.dart';
import '../themes/app_theme.dart';

class GlobeScreen extends StatefulWidget {
  const GlobeScreen({super.key});

  @override
  State<GlobeScreen> createState() => _GlobeScreenState();
}

class _GlobeScreenState extends State<GlobeScreen> with SingleTickerProviderStateMixin {
  late AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 30),
    )..repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Scaffold(
      appBar: AppBar(title: const Text('Interactive Globe')),
      body: AnimatedBuilder(
        animation: _controller,
        builder: (context, _) {
          return Stack(
            children: [
              // Background particles
              ...List.generate(30, (i) {
                final x = sin(i * 1.7 + _controller.value * 2) * 0.4 + 0.5;
                final y = cos(i * 1.3 + _controller.value * 1.5) * 0.4 + 0.5;
                final size = 1.5 + sin(i * 2.1 + _controller.value * 3) * 1.0;
                final opacity = 0.1 + sin(i * 0.9 + _controller.value * 2) * 0.1;
                return Positioned(
                  left: MediaQuery.of(context).size.width * x - size,
                  top: MediaQuery.of(context).size.height * y * 0.6 + 100,
                  child: Container(
                    width: size,
                    height: size,
                    decoration: BoxDecoration(
                      color: AppColors.accent.withValues(alpha: opacity),
                      shape: BoxShape.circle,
                      boxShadow: [
                        BoxShadow(
                          color: AppColors.accent.withValues(alpha: opacity * 0.5),
                          blurRadius: 4,
                        ),
                      ],
                    ),
                  ),
                );
              }),
              // Glow behind globe
              Center(
                child: Container(
                  width: 340,
                  height: 340,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    boxShadow: [
                      BoxShadow(
                        color: AppColors.accent.withValues(alpha: 0.08),
                        blurRadius: 80,
                        spreadRadius: 20,
                      ),
                    ],
                  ),
                ),
              ),
              // Globe
              Center(
                child: CustomPaint(
                  size: const Size(300, 300),
                  painter: GlobePainter(
                    rotation: _controller.value * 2 * pi,
                    isDark: isDark,
                  ),
                ),
              ),
              // City markers
              ..._buildCityMarkers(context),
              // Bottom info
              Positioned(
                bottom: 40,
                left: 0,
                right: 0,
                child: Column(
                  children: [
                    Text(
                      '🌍',
                      style: TextStyle(fontSize: 32),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Interactive World Globe',
                      style: TextStyle(
                        color: isDark ? AppColors.textDarkSecondary : AppColors.textSecondary,
                        fontSize: 14,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Tap a city to view timezone info',
                      style: TextStyle(
                        color: isDark
                            ? AppColors.textDarkSecondary.withValues(alpha: 0.6)
                            : AppColors.textSecondary.withValues(alpha: 0.6),
                        fontSize: 12,
                      ),
                    ),
                    const SizedBox(height: 20),
                    _buildTimezoneBar(context),
                  ],
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _buildTimezoneBar(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 20),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(16),
        color: (isDark ? AppColors.darkCard : AppColors.lightCard).withValues(alpha: 0.8),
        border: Border.all(
          color: (isDark ? AppColors.darkBorder : AppColors.lightBorder).withValues(alpha: 0.3),
        ),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: [
          _timezoneChip('GMT-8', 'LA', isDark),
          _timezoneChip('GMT+0', 'LON', isDark),
          _timezoneChip('GMT+8', 'MNL', isDark),
          _timezoneChip('GMT+9', 'TYO', isDark),
        ],
      ),
    );
  }

  Widget _timezoneChip(String tz, String abbr, bool isDark) {
    return Column(
      children: [
        Text(
          tz,
          style: TextStyle(
            color: AppColors.accent,
            fontSize: 11,
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 2),
        Text(
          abbr,
          style: TextStyle(
            color: isDark ? AppColors.textDarkSecondary : AppColors.textSecondary,
            fontSize: 10,
          ),
        ),
      ],
    );
  }

  List<Widget> _buildCityMarkers(BuildContext context) {
    final cities = [
      const _CityMarker('Manila', '🇵🇭', 0.75, 0.42),
      const _CityMarker('Tokyo', '🇯🇵', 0.85, 0.38),
      const _CityMarker('New York', '🇺🇸', 0.25, 0.32),
      const _CityMarker('London', '🇬🇧', 0.48, 0.28),
      const _CityMarker('Seoul', '🇰🇷', 0.83, 0.36),
      const _CityMarker('Paris', '🇫🇷', 0.47, 0.32),
      const _CityMarker('Dubai', '🇦🇪', 0.62, 0.40),
      const _CityMarker('Sydney', '🇦🇺', 0.88, 0.60),
      const _CityMarker('Singapore', '🇸🇬', 0.72, 0.45),
    ];

    return cities.map((city) {
      final x = (city.x - 0.5) * 220 + MediaQuery.of(context).size.width / 2 - 150;
      final y = (city.y - 0.5) * 180 + MediaQuery.of(context).size.height / 2 - 100;
      final pulse = sin(_controller.value * 2 * pi + cities.indexOf(city).toDouble()) * 0.3 + 0.7;

      return Positioned(
        left: x + 140,
        top: y + 80,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 8 * pulse,
              height: 8 * pulse,
              decoration: BoxDecoration(
                color: AppColors.accent.withValues(alpha: 0.8),
                shape: BoxShape.circle,
                boxShadow: [
                  BoxShadow(
                    color: AppColors.accent.withValues(alpha: 0.5 * pulse),
                    blurRadius: 8 * pulse,
                    spreadRadius: 2 * pulse,
                  ),
                ],
              ),
            ),
            Text(
              city.flag,
              style: const TextStyle(fontSize: 10),
            ),
          ],
        ),
      );
    }).toList();
  }
}

class _CityMarker {
  final String name;
  final String flag;
  final double x;
  final double y;
  const _CityMarker(this.name, this.flag, this.x, this.y);
}

class GlobePainter extends CustomPainter {
  final double rotation;
  final bool isDark;

  GlobePainter({required this.rotation, required this.isDark});

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.width / 2 - 10;

    _drawGlobeBase(canvas, center, radius);
    _drawGrid(canvas, center, radius, rotation);
    _drawContinents(canvas, center, radius, rotation);
    _drawGlow(canvas, center, radius);
  }

  void _drawGlobeBase(Canvas canvas, Offset center, double radius) {
    final paint = Paint()
      ..shader = RadialGradient(
        colors: [
          const Color(0xFF1A237E).withValues(alpha: 0.6),
          const Color(0xFF0D47A1).withValues(alpha: 0.4),
          const Color(0xFF01579B).withValues(alpha: 0.2),
          Colors.transparent,
        ],
        stops: const [0.0, 0.5, 0.8, 1.0],
      ).createShader(Rect.fromCircle(center: center, radius: radius));
    canvas.drawCircle(center, radius, paint);

    final borderPaint = Paint()
      ..color = AppColors.accent.withValues(alpha: 0.3)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5;
    canvas.drawCircle(center, radius, borderPaint);

    final innerGlow = Paint()
      ..shader = RadialGradient(
        colors: [
          AppColors.accent.withValues(alpha: 0.05),
          Colors.transparent,
        ],
      ).createShader(Rect.fromCircle(center: center, radius: radius * 0.9));
    canvas.drawCircle(center, radius * 0.9, innerGlow);
  }

  void _drawGrid(Canvas canvas, Offset center, double radius, double rotation) {
    final gridPaint = Paint()
      ..color = AppColors.accent.withValues(alpha: 0.12)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 0.5;

    // Longitude lines
    canvas.save();
    canvas.translate(center.dx, center.dy);
    for (int i = 0; i < 12; i++) {
      final angle = (i * pi / 6) + rotation;
      canvas.save();
      canvas.rotate(angle);
      canvas.drawOval(
        Rect.fromCenter(center: Offset.zero, width: radius * 2 * 0.7, height: radius * 2 * 0.4),
        gridPaint,
      );
      canvas.restore();
    }
    canvas.restore();

    // Equator
    final equatorPaint = Paint()
      ..color = AppColors.accent.withValues(alpha: 0.2)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 0.8;
    canvas.save();
    canvas.translate(center.dx, center.dy);
    canvas.rotate(rotation);
    canvas.drawOval(
      Rect.fromCenter(center: Offset.zero, width: radius * 2 * 0.7, height: radius * 2 * 0.3),
      equatorPaint,
    );
    canvas.restore();

    // Latitude lines
    for (int i = -3; i <= 3; i++) {
      if (i == 0) continue;
      final y = center.dy + (i * radius * 0.2);
      canvas.drawOval(
        Rect.fromCenter(
          center: Offset(center.dx, y),
          width: sqrt(pow(radius, 2) - pow((y - center.dy), 2)) * 2,
          height: 2,
        ),
        gridPaint,
      );
    }
  }

  void _drawContinents(Canvas canvas, Offset center, double radius, double rotation) {
    final continentPaint = Paint()
      ..color = AppColors.accent.withValues(alpha: 0.15)
      ..style = PaintingStyle.fill;

    final continentBorder = Paint()
      ..color = AppColors.accent.withValues(alpha: 0.3)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.0;

    // Simplified continent shapes
    final continents = [
      // North America
      [
        Offset(0.25, 0.20), Offset(0.30, 0.18), Offset(0.35, 0.20),
        Offset(0.33, 0.28), Offset(0.28, 0.30), Offset(0.22, 0.27),
      ],
      // South America
      [
        Offset(0.30, 0.38), Offset(0.35, 0.36), Offset(0.37, 0.42),
        Offset(0.34, 0.50), Offset(0.30, 0.48), Offset(0.28, 0.42),
      ],
      // Europe
      [
        Offset(0.48, 0.22), Offset(0.52, 0.20), Offset(0.55, 0.23),
        Offset(0.53, 0.28), Offset(0.49, 0.27),
      ],
      // Africa
      [
        Offset(0.48, 0.32), Offset(0.55, 0.30), Offset(0.57, 0.38),
        Offset(0.54, 0.48), Offset(0.48, 0.46), Offset(0.46, 0.38),
      ],
      // Asia
      [
        Offset(0.55, 0.18), Offset(0.65, 0.15), Offset(0.75, 0.18),
        Offset(0.78, 0.25), Offset(0.72, 0.32), Offset(0.60, 0.30),
        Offset(0.55, 0.28),
      ],
      // Australia
      [
        Offset(0.78, 0.50), Offset(0.85, 0.48), Offset(0.87, 0.54),
        Offset(0.80, 0.56),
      ],
    ];

    for (final continent in continents) {
      final path = Path();
      for (int i = 0; i < continent.length; i++) {
        final rotated = _rotatePoint(continent[i], rotation);
        final x = center.dx + (rotated.dx - 0.5) * radius * 1.3;
        final y = center.dy + (rotated.dy - 0.5) * radius * 1.0;
        final point = Offset(x, y);
        if (i == 0) {
          path.moveTo(point.dx, point.dy);
        } else {
          path.quadraticBezierTo(
            (x + center.dx) / 2,
            (y + center.dy) / 2,
            point.dx,
            point.dy,
          );
        }
      }
      path.close();

      final dist = (center - continent[0]).distance;
      if (dist < radius * 1.5) {
        canvas.save();
        canvas.clipPath(Path()..addOval(Rect.fromCircle(center: center, radius: radius)));
        canvas.drawPath(path, continentPaint);
        canvas.drawPath(path, continentBorder);
        canvas.restore();
      }
    }
  }

  Offset _rotatePoint(Offset point, double angle) {
    final cx = 0.5, cy = 0.5;
    final dx = point.dx - cx;
    final dy = point.dy - cy;
    final cosA = cos(angle);
    final sinA = sin(angle);
    return Offset(
      cx + dx * cosA - dy * sinA,
      cy + dx * sinA + dy * cosA,
    );
  }

  void _drawGlow(Canvas canvas, Offset center, double radius) {
    final glowPaint = Paint()
      ..shader = RadialGradient(
        colors: [
          AppColors.accent.withValues(alpha: 0.06),
          Colors.transparent,
        ],
        stops: const [0.4, 1.0],
      ).createShader(Rect.fromCircle(center: center, radius: radius * 1.3));
    canvas.drawCircle(center, radius * 1.3, glowPaint);

    // Light reflection
    final reflectionPaint = Paint()
      ..shader = RadialGradient(
        colors: [
          Colors.white.withValues(alpha: 0.08),
          Colors.transparent,
        ],
      ).createShader(Rect.fromCircle(center: Offset(center.dx - radius * 0.3, center.dy - radius * 0.3), radius: radius * 0.4));
    canvas.drawCircle(Offset(center.dx - radius * 0.3, center.dy - radius * 0.3), radius * 0.4, reflectionPaint);
  }

  @override
  bool shouldRepaint(covariant GlobePainter oldDelegate) => true;
}
