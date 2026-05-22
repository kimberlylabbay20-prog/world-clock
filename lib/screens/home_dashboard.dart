import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../themes/app_theme.dart';
import '../services/time_service.dart';
import '../services/alarm_service.dart';
import '../widgets/glass_card.dart';
import '../widgets/app_shell.dart';

class HomeDashboard extends StatelessWidget {
  const HomeDashboard({super.key});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final timeService = context.watch<TimeService>();
    final alarmService = context.watch<AlarmService>();
    final now = timeService.now;
    final localTime = DateTime.now();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Dashboard'),
        actions: [
          if (alarmService.isRinging)
            IconButton(
              icon: Icon(Icons.notifications_active, color: AppColors.accentOrange),
              onPressed: () {
                alarmService.stopRinging();
              },
            ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildGreeting(context, now, isDark),
            const SizedBox(height: 24),
            _buildLocalClock(context, localTime, isDark),
            const SizedBox(height: 24),
            _buildQuickActions(context, isDark),
            const SizedBox(height: 24),
            _buildWorldClocksPreview(context, timeService, isDark),
            const SizedBox(height: 24),
            _buildUpcomingAlarms(context, alarmService, isDark),
          ],
        ),
      ),
    );
  }

  Widget _buildGreeting(BuildContext context, DateTime now, bool isDark) {
    final hour = now.hour;
    String greeting;
    IconData icon;
    if (hour < 12) {
      greeting = 'Good Morning';
      icon = Icons.wb_sunny_outlined;
    } else if (hour < 17) {
      greeting = 'Good Afternoon';
      icon = Icons.wb_cloudy_outlined;
    } else {
      greeting = 'Good Evening';
      icon = Icons.nightlight_round;
    }

    return Row(
      children: [
        Icon(icon, color: AppColors.accent, size: 28),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                greeting,
                style: TextStyle(
                  color: isDark ? AppColors.textDarkSecondary : AppColors.textSecondary,
                  fontSize: 14,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                'World Dashboard',
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  color: isDark ? AppColors.textDark : AppColors.textPrimary,
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildLocalClock(BuildContext context, DateTime now, bool isDark) {
    return GlassCard(
      glowColor: AppColors.accent,
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Your Location',
                    style: TextStyle(
                      color: isDark ? AppColors.textDarkSecondary : AppColors.textSecondary,
                      fontSize: 13,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Local Time',
                    style: TextStyle(
                      color: isDark ? AppColors.textDark : AppColors.textPrimary,
                      fontSize: 18,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  color: AppColors.accent.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: AppColors.accent.withValues(alpha: 0.2)),
                ),
                child: Text(
                  'UTC${now.timeZoneOffset.isNegative ? "" : "+"}${now.timeZoneOffset.inHours}',
                  style: const TextStyle(
                    color: AppColors.accent,
                    fontWeight: FontWeight.w600,
                    fontSize: 12,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                '${now.hourOf12}',
                style: TextStyle(
                  color: isDark ? AppColors.textDark : AppColors.textPrimary,
                  fontSize: 64,
                  fontWeight: FontWeight.w200,
                  height: 1,
                ),
              ),
              const SizedBox(width: 8),
              Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: Text(
                  ':${now.minute.toString().padLeft(2, '0')}',
                  style: TextStyle(
                    color: AppColors.accent,
                    fontSize: 40,
                    fontWeight: FontWeight.w300,
                    height: 1,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Padding(
                padding: const EdgeInsets.only(bottom: 14),
                child: Text(
                  now.period,
                  style: TextStyle(
                    color: isDark ? AppColors.textDarkSecondary : AppColors.textSecondary,
                    fontSize: 18,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
              const Spacer(),
              Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: Text(
                  now.secondsString,
                  style: TextStyle(
                    color: isDark ? AppColors.textDarkSecondary.withValues(alpha: 0.6) : AppColors.textSecondary.withValues(alpha: 0.6),
                    fontSize: 16,
                    fontWeight: FontWeight.w300,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            now.dateString,
            style: TextStyle(
              color: isDark ? AppColors.textDarkSecondary : AppColors.textSecondary,
              fontSize: 14,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildQuickActions(BuildContext context, bool isDark) {
    final actions = [
      _ActionItem('World Clock', Icons.public, AppColors.accent, 0),
      _ActionItem('Alarms', Icons.alarm, AppColors.accentOrange, 1),
      _ActionItem('Stopwatch', Icons.timer, AppColors.accentGreen, 2),
      _ActionItem('Calendar', Icons.calendar_month, AppColors.primaryLight, 3),
      _ActionItem('Currency', Icons.currency_exchange, AppColors.accentPink, 4),
      _ActionItem('Globe', Icons.language, AppColors.primary, 5),
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Quick Access',
          style: TextStyle(
            color: isDark ? AppColors.textDark : AppColors.textPrimary,
            fontSize: 18,
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 16),
        Wrap(
          spacing: 12,
          runSpacing: 12,
          children: actions.map((a) {
            return _QuickActionCard(action: a, isDark: isDark, onTap: () {
              final shell = context.findAncestorStateOfType<AppShellState>();
              shell?.switchTab(a.index);
            });
          }).toList(),
        ),
      ],
    );
  }

  Widget _buildWorldClocksPreview(BuildContext context, TimeService timeService, bool isDark) {
    final previewCities = timeService.cities.take(4).toList();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'World Clocks',
              style: TextStyle(
                color: isDark ? AppColors.textDark : AppColors.textPrimary,
                fontSize: 18,
                fontWeight: FontWeight.w600,
              ),
            ),
            TextButton(
              onPressed: () {
                final shell = context.findAncestorStateOfType<AppShellState>();
                shell?.switchTab(0);
              },
              child: const Text('View All', style: TextStyle(color: AppColors.accent)),
            ),
          ],
        ),
        const SizedBox(height: 12),
        ...previewCities.map((city) {
          final cityTime = timeService.getTimeForCity(city);
          return Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: GlassCard(
              padding: const EdgeInsets.all(14),
              child: Row(
                children: [
                  Text(city.flag, style: const TextStyle(fontSize: 24)),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          city.name,
                          style: TextStyle(
                            color: isDark ? AppColors.textDark : AppColors.textPrimary,
                            fontWeight: FontWeight.w600,
                            fontSize: 15,
                          ),
                        ),
                        Text(
                          city.country,
                          style: TextStyle(
                            color: isDark ? AppColors.textDarkSecondary : AppColors.textSecondary,
                            fontSize: 12,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Text(
                    timeService.formatTime(cityTime, showSeconds: false),
                    style: TextStyle(
                      color: AppColors.accent,
                      fontSize: 20,
                      fontWeight: FontWeight.w300,
                      letterSpacing: 1,
                    ),
                  ),
                ],
              ),
            ),
          );
        }),
      ],
    );
  }

  Widget _buildUpcomingAlarms(BuildContext context, AlarmService alarmService, bool isDark) {
    final upcoming = alarmService.upcomingAlarms.take(3).toList();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Upcoming Alarms',
          style: TextStyle(
            color: isDark ? AppColors.textDark : AppColors.textPrimary,
            fontSize: 18,
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 12),
        ...(upcoming.isEmpty
            ? [
                GlassCard(
                  padding: const EdgeInsets.all(20),
                  child: Row(
                    children: [
                      Icon(Icons.alarm_off, color: isDark ? AppColors.textDarkSecondary : AppColors.textSecondary),
                      const SizedBox(width: 12),
                      Text(
                        'No upcoming alarms',
                        style: TextStyle(
                          color: isDark ? AppColors.textDarkSecondary : AppColors.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
              ]
            : upcoming.map((alarm) => Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: GlassCard(
                    padding: const EdgeInsets.all(14),
                    child: Row(
                      children: [
                        Icon(Icons.alarm, color: AppColors.accentOrange, size: 22),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                '${alarm.displayHour}:${alarm.minute.toString().padLeft(2, '0')} ${alarm.period}',
                                style: TextStyle(
                                  color: isDark ? AppColors.textDark : AppColors.textPrimary,
                                  fontWeight: FontWeight.w600,
                                  fontSize: 16,
                                ),
                              ),
                              Text(
                                alarm.label,
                                style: TextStyle(
                                  color: isDark ? AppColors.textDarkSecondary : AppColors.textSecondary,
                                  fontSize: 12,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                )).toList()),
      ],
    );
  }
}

class _ActionItem {
  final String label;
  final IconData icon;
  final Color color;
  final int index;
  const _ActionItem(this.label, this.icon, this.color, this.index);
}

class _QuickActionCard extends StatelessWidget {
  final _ActionItem action;
  final bool isDark;
  final VoidCallback onTap;

  const _QuickActionCard({required this.action, required this.isDark, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: (MediaQuery.of(context).size.width - 52) / 3,
        padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 12),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(20),
          color: (isDark ? AppColors.darkCard : AppColors.lightCard).withValues(alpha: 0.8),
          border: Border.all(
            color: (isDark ? AppColors.darkBorder : AppColors.lightBorder).withValues(alpha: 0.3),
          ),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 48,
              height: 48,
              decoration: BoxDecoration(
                color: action.color.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(14),
              ),
              child: Icon(action.icon, color: action.color, size: 24),
            ),
            const SizedBox(height: 10),
            Text(
              action.label,
              textAlign: TextAlign.center,
              style: TextStyle(
                color: isDark ? AppColors.textDark : AppColors.textPrimary,
                fontSize: 12,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

extension _DateTimeExt on DateTime {
  int get hourOf12 => hour == 0 ? 12 : hour > 12 ? hour - 12 : hour;
  String get period => hour >= 12 ? 'PM' : 'AM';
  String get secondsString => second.toString().padLeft(2, '0');
  String get dateString {
    final months = ['January', 'February', 'March', 'April', 'May', 'June', 'July', 'August', 'September', 'October', 'November', 'December'];
    final days = ['Monday', 'Tuesday', 'Wednesday', 'Thursday', 'Friday', 'Saturday', 'Sunday'];
    return '${days[weekday - 1]}, ${months[month - 1]} $day, $year';
  }
}
