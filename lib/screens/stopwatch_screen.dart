import 'dart:async';
import 'package:flutter/material.dart';
import '../themes/app_theme.dart';
import '../widgets/glass_card.dart';

class StopwatchScreen extends StatefulWidget {
  const StopwatchScreen({super.key});

  @override
  State<StopwatchScreen> createState() => _StopwatchScreenState();
}

class _StopwatchScreenState extends State<StopwatchScreen> with SingleTickerProviderStateMixin {
  Timer? _timer;
  Duration _elapsed = Duration.zero;
  bool _running = false;
  final List<Duration> _laps = [];
  late AnimationController _pulseController;
  late Animation<double> _pulse;

  @override
  void initState() {
    super.initState();
    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 800),
    );
    _pulse = Tween<double>(begin: 0.95, end: 1.05).animate(
      CurvedAnimation(parent: _pulseController, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
    _timer?.cancel();
    _pulseController.dispose();
    super.dispose();
  }

  void _start() {
    if (_running) return;
    _running = true;
    final start = DateTime.now();
    _timer = Timer.periodic(const Duration(milliseconds: 10), (_) {
      setState(() {
        _elapsed = DateTime.now().difference(start) + _elapsed;
      });
    });
    _pulseController.repeat(reverse: true);
  }

  void _pause() {
    _running = false;
    _timer?.cancel();
    _pulseController.stop();
    _pulseController.reset();
  }

  void _reset() {
    _pause();
    setState(() {
      _elapsed = Duration.zero;
      _laps.clear();
    });
  }

  void _lap() {
    if (!_running) return;
    setState(() {
      _laps.insert(0, _elapsed);
    });
  }

  String _format(Duration d) {
    final hours = d.inHours.toString().padLeft(2, '0');
    final minutes = d.inMinutes.remainder(60).toString().padLeft(2, '0');
    final seconds = d.inSeconds.remainder(60).toString().padLeft(2, '0');
    final ms = (d.inMilliseconds.remainder(1000) ~/ 10).toString().padLeft(2, '0');
    return '$hours:$minutes:$seconds.$ms';
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;


    return Scaffold(
      appBar: AppBar(title: const Text('Stopwatch')),
      body: Column(
        children: [
          const Spacer(flex: 2),
          // Timer Display
          AnimatedBuilder(
            animation: _pulseController,
            builder: (context, _) {
              return Transform.scale(
                scale: _pulse.value,
                child: GlassCard(
                  glowColor: _running ? AppColors.accentGreen : AppColors.accent,
                  margin: const EdgeInsets.symmetric(horizontal: 20),
                  child: Column(
                    children: [
                      if (_running)
                        Container(
                          margin: const EdgeInsets.only(bottom: 8),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Container(
                                width: 8,
                                height: 8,
                                decoration: BoxDecoration(
                                  color: AppColors.accentGreen,
                                  shape: BoxShape.circle,
                                  boxShadow: [
                                    BoxShadow(
                                      color: AppColors.accentGreen.withValues(alpha: 0.5),
                                      blurRadius: 8,
                                    ),
                                  ],
                                ),
                              ),
                              const SizedBox(width: 8),
                              Text(
                                'RUNNING',
                                style: TextStyle(
                                  color: AppColors.accentGreen,
                                  fontSize: 11,
                                  fontWeight: FontWeight.w600,
                                  letterSpacing: 2,
                                ),
                              ),
                            ],
                          ),
                        ),
                      FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Text(
                          _format(_elapsed),
                          style: TextStyle(
                            color: isDark ? AppColors.textDark : AppColors.textPrimary,
                            fontSize: 56,
                            fontWeight: FontWeight.w200,
                            letterSpacing: 2,
                            fontFamily: 'monospace',
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
          const Spacer(),
          // Controls
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              _ControlButton(
                icon: Icons.restart_alt,
                label: 'Reset',
                color: AppColors.accentOrange,
                onPressed: _reset,
                isDark: isDark,
              ),
              const SizedBox(width: 24),
              _ControlButton(
                icon: _running ? Icons.pause : Icons.play_arrow,
                label: _running ? 'Pause' : 'Start',
                color: _running ? AppColors.accentOrange : AppColors.accentGreen,
                size: 72,
                onPressed: _running ? _pause : _start,
                isDark: isDark,
              ),
              const SizedBox(width: 24),
              _ControlButton(
                icon: Icons.flag,
                label: 'Lap',
                color: AppColors.accent,
                onPressed: _lap,
                isDark: isDark,
              ),
            ],
          ),
          const Spacer(),
          // Laps
          if (_laps.isNotEmpty)
            Expanded(
              flex: 3,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    child: Text(
                      'Laps (${_laps.length})',
                      style: TextStyle(
                        color: isDark ? AppColors.textDark : AppColors.textPrimary,
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  const SizedBox(height: 8),
                  Expanded(
                    child: ListView.builder(
                      padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
                      itemCount: _laps.length,
                      itemBuilder: (context, index) {
                        final lap = _laps[index];
                        return Padding(
                          padding: const EdgeInsets.only(bottom: 6),
                          child: GlassCard(
                            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text(
                                  'Lap ${index + 1}',
                                  style: TextStyle(
                                    color: isDark ? AppColors.textDark : AppColors.textPrimary,
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                                Text(
                                  _format(lap),
                                  style: TextStyle(
                                    color: AppColors.accent,
                                    fontWeight: FontWeight.w300,
                                    fontFamily: 'monospace',
                                    fontSize: 16,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                ],
              ),
            )
          else
            const Spacer(flex: 2),
        ],
      ),
    );
  }
}

class _ControlButton extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color color;
  final double size;
  final VoidCallback onPressed;
  final bool isDark;

  const _ControlButton({
    required this.icon,
    required this.label,
    required this.color,
    this.size = 56,
    required this.onPressed,
    required this.isDark,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onPressed,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: size,
            height: size,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: color.withValues(alpha: 0.1),
              border: Border.all(color: color.withValues(alpha: 0.3), width: 1.5),
            ),
            child: Icon(icon, color: color, size: size * 0.45),
          ),
          const SizedBox(height: 6),
          Text(
            label,
            style: TextStyle(
              color: isDark ? AppColors.textDarkSecondary : AppColors.textSecondary,
              fontSize: 11,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }
}
