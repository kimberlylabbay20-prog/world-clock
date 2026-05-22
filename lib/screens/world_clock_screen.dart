import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../themes/app_theme.dart';
import '../services/time_service.dart';
import '../models/city_clock.dart';
import '../widgets/glass_card.dart';

class WorldClockScreen extends StatefulWidget {
  const WorldClockScreen({super.key});

  @override
  State<WorldClockScreen> createState() => _WorldClockScreenState();
}

class _WorldClockScreenState extends State<WorldClockScreen> {
  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final timeService = context.watch<TimeService>();

    return Scaffold(
      appBar: AppBar(
        title: const Text('World Clock'),
        actions: [
          IconButton(
            icon: Icon(Icons.add, color: isDark ? AppColors.textDark : AppColors.textPrimary),
            onPressed: () => _showAddCityDialog(context, timeService, isDark),
          ),
        ],
      ),
      body: timeService.cities.isEmpty
          ? Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.public_off, size: 64, color: isDark ? AppColors.textDarkSecondary : AppColors.textSecondary),
                  const SizedBox(height: 16),
                  Text(
                    'No cities added yet',
                    style: TextStyle(color: isDark ? AppColors.textDarkSecondary : AppColors.textSecondary, fontSize: 16),
                  ),
                  const SizedBox(height: 8),
                  TextButton.icon(
                    onPressed: () => _showAddCityDialog(context, timeService, isDark),
                    icon: const Icon(Icons.add_location),
                    label: const Text('Add a city'),
                  ),
                ],
              ),
            )
          : ReorderableListView.builder(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 100),
              itemCount: timeService.cities.length,
              onReorder: timeService.reorderCities,
              itemBuilder: (context, index) {
                final city = timeService.cities[index];
                final cityTime = timeService.getTimeForCity(city);
                return _CityClockCard(
                  key: ValueKey(city.id),
                  city: city,
                  time: cityTime,
                  timeService: timeService,
                  isDark: isDark,
                  onDelete: () => timeService.removeCity(city.id),
                );
              },
            ),
    );
  }

  void _showAddCityDialog(BuildContext context, TimeService timeService, bool isDark) {
    final availableCities = CityClock.defaults.where((c) => !timeService.hasCity(c.id)).toList();
    if (availableCities.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('All cities have been added')),
      );
      return;
    }

    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (ctx) => _AddCitySheet(
        cities: availableCities,
        isDark: isDark,
        onAdd: (city) {
          timeService.addCity(city);
          Navigator.pop(ctx);
        },
      ),
    );
  }
}

class _CityClockCard extends StatelessWidget {
  final CityClock city;
  final DateTime? time;
  final TimeService timeService;
  final bool isDark;
  final VoidCallback onDelete;

  const _CityClockCard({
    super.key,
    required this.city,
    required this.time,
    required this.timeService,
    required this.isDark,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    final hour = time?.hour ?? 0;
    final isNight = hour >= 19 || hour < 6;

    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: GlassCard(
        glowColor: isNight ? AppColors.primary : AppColors.accent,
        child: Row(
          children: [
            Container(
              width: 4,
              height: 80,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(2),
                gradient: LinearGradient(
                  colors: [
                    isNight ? AppColors.primary : AppColors.accent,
                    (isNight ? AppColors.primary : AppColors.accent).withValues(alpha: 0.3),
                  ],
                ),
              ),
            ),
            const SizedBox(width: 16),
            Container(
              width: 48,
              height: 48,
              decoration: BoxDecoration(
                color: (isNight ? AppColors.primary : AppColors.accent).withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(14),
              ),
              child: Center(
                child: Text(city.flag, style: const TextStyle(fontSize: 24)),
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    city.name,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: isDark ? AppColors.textDark : AppColors.textPrimary,
                      fontWeight: FontWeight.w600,
                      fontSize: 16,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    city.country,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: isDark ? AppColors.textDarkSecondary : AppColors.textSecondary,
                      fontSize: 12,
                    ),
                  ),
                ],
              ),
            ),
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  timeService.formatTime(time, showSeconds: false),
                  style: TextStyle(
                    color: isNight ? AppColors.primary : AppColors.accent,
                    fontSize: 24,
                    fontWeight: FontWeight.w300,
                    letterSpacing: 1,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  timeService.formatDay(time),
                  style: TextStyle(
                    color: isDark ? AppColors.textDarkSecondary : AppColors.textSecondary,
                    fontSize: 11,
                  ),
                ),
              ],
            ),
            const SizedBox(width: 8),
            GestureDetector(
              onTap: onDelete,
              child: Container(
                padding: const EdgeInsets.all(8),
                child: Icon(
                  Icons.remove_circle_outline,
                  color: isDark ? AppColors.textDarkSecondary : AppColors.textSecondary,
                  size: 18,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _AddCitySheet extends StatelessWidget {
  final List<CityClock> cities;
  final bool isDark;
  final Function(CityClock) onAdd;

  const _AddCitySheet({
    required this.cities,
    required this.isDark,
    required this.onAdd,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      height: MediaQuery.of(context).size.height * 0.6,
      decoration: BoxDecoration(
        color: isDark ? AppColors.darkCard : AppColors.lightCard,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
      ),
      child: Column(
        children: [
          Container(
            margin: const EdgeInsets.only(top: 12),
            width: 40,
            height: 4,
            decoration: BoxDecoration(
              color: isDark ? AppColors.darkBorder : AppColors.lightBorder,
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(20),
            child: Row(
              children: [
                Text(
                  'Add City',
                  style: TextStyle(
                    color: isDark ? AppColors.textDark : AppColors.textPrimary,
                    fontSize: 20,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            child: ListView.separated(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              itemCount: cities.length,
              separatorBuilder: (_, _) => Divider(
                color: isDark ? AppColors.darkBorder : AppColors.lightBorder,
                height: 1,
              ),
              itemBuilder: (context, index) {
                final city = cities[index];
                return ListTile(
                  contentPadding: const EdgeInsets.symmetric(horizontal: 4, vertical: 4),
                  leading: Container(
                    width: 44,
                    height: 44,
                    decoration: BoxDecoration(
                      color: AppColors.accent.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Center(child: Text(city.flag, style: const TextStyle(fontSize: 22))),
                  ),
                  title: Text(
                    city.name,
                    style: TextStyle(
                      color: isDark ? AppColors.textDark : AppColors.textPrimary,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  subtitle: Text(
                    city.country,
                    style: TextStyle(color: isDark ? AppColors.textDarkSecondary : AppColors.textSecondary, fontSize: 12),
                  ),
                  trailing: Icon(Icons.add_circle_outline, color: AppColors.accent),
                  onTap: () => onAdd(city),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
