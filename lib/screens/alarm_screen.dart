import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../themes/app_theme.dart';
import '../services/alarm_service.dart';
import '../models/alarm.dart';
import '../widgets/glass_card.dart';

class AlarmScreen extends StatefulWidget {
  const AlarmScreen({super.key});

  @override
  State<AlarmScreen> createState() => _AlarmScreenState();
}

class _AlarmScreenState extends State<AlarmScreen> {
  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final alarmService = context.watch<AlarmService>();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Alarms'),
        actions: [
          IconButton(
            icon: Icon(Icons.add, color: isDark ? AppColors.textDark : AppColors.textPrimary),
            onPressed: () => _showAddAlarmDialog(context, alarmService, isDark),
          ),
        ],
      ),
      body: alarmService.alarms.isEmpty
          ? Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.alarm_off, size: 64, color: isDark ? AppColors.textDarkSecondary : AppColors.textSecondary),
                  const SizedBox(height: 16),
                  Text(
                    'No alarms set',
                    style: TextStyle(color: isDark ? AppColors.textDarkSecondary : AppColors.textSecondary, fontSize: 16),
                  ),
                ],
              ),
            )
          : Column(
              children: [
                if (alarmService.isRinging)
                  Container(
                    margin: const EdgeInsets.all(20),
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(16),
                      gradient: LinearGradient(
                        colors: [
                          AppColors.accentOrange,
                          AppColors.accentOrange.withValues(alpha: 0.7),
                        ],
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: AppColors.accentOrange.withValues(alpha: 0.3),
                          blurRadius: 20,
                        ),
                      ],
                    ),
                    child: Row(
                      children: [
                        const Icon(Icons.notifications_active, color: Colors.white, size: 28),
                        const SizedBox(width: 12),
                        const Expanded(
                          child: Text(
                            'Alarm is ringing!',
                            style: TextStyle(color: Colors.white, fontWeight: FontWeight.w600, fontSize: 16),
                          ),
                        ),
                        TextButton(
                          onPressed: () => alarmService.stopRinging(),
                          style: TextButton.styleFrom(
                            backgroundColor: Colors.white.withValues(alpha: 0.2),
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                          ),
                          child: const Text('STOP', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                        ),
                      ],
                    ),
                  ),
                Expanded(
                  child: ListView.builder(
                    padding: const EdgeInsets.fromLTRB(20, 8, 20, 100),
                    itemCount: alarmService.alarms.length,
                    itemBuilder: (context, index) {
                      final alarm = alarmService.alarms[index];
                      return _AlarmCard(
                        alarm: alarm,
                        isDark: isDark,
                        onToggle: () => alarmService.toggleAlarm(alarm.id),
                        onDelete: () => alarmService.removeAlarm(alarm.id),
                      );
                    },
                  ),
                ),
              ],
            ),
    );
  }

  void _showAddAlarmDialog(BuildContext context, AlarmService alarmService, bool isDark) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (ctx) => _AddAlarmSheet(
        isDark: isDark,
        onAdd: (alarm) {
          alarmService.addAlarm(alarm);
          Navigator.pop(ctx);
        },
      ),
    );
  }
}

class _AlarmCard extends StatelessWidget {
  final Alarm alarm;
  final bool isDark;
  final VoidCallback onToggle;
  final VoidCallback onDelete;

  const _AlarmCard({
    required this.alarm,
    required this.isDark,
    required this.onToggle,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: GlassCard(
        glowColor: alarm.enabled ? AppColors.accentOrange : null,
        child: Opacity(
          opacity: alarm.enabled ? 1.0 : 0.5,
          child: Row(
            children: [
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  color: (alarm.enabled ? AppColors.accentOrange : AppColors.textDarkSecondary).withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Icon(
                  alarm.enabled ? Icons.alarm : Icons.alarm_off,
                  color: alarm.enabled ? AppColors.accentOrange : AppColors.textDarkSecondary,
                  size: 24,
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Text(
                          '${alarm.displayHour}:${alarm.minute.toString().padLeft(2, '0')}',
                          style: TextStyle(
                            color: isDark ? AppColors.textDark : AppColors.textPrimary,
                            fontSize: 28,
                            fontWeight: FontWeight.w300,
                          ),
                        ),
                        const SizedBox(width: 4),
                        Padding(
                          padding: const EdgeInsets.only(top: 6),
                          child: Text(
                            alarm.period,
                            style: TextStyle(
                              color: isDark ? AppColors.textDarkSecondary : AppColors.textSecondary,
                              fontSize: 14,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ),
                      ],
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
              Switch(
                value: alarm.enabled,
                onChanged: (_) => onToggle(),
              ),
              GestureDetector(
                onTap: onDelete,
                child: Container(
                  padding: const EdgeInsets.all(8),
                  child: Icon(
                    Icons.delete_outline,
                    color: isDark ? AppColors.textDarkSecondary : AppColors.textSecondary,
                    size: 18,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _AddAlarmSheet extends StatefulWidget {
  final bool isDark;
  final Function(Alarm) onAdd;

  const _AddAlarmSheet({required this.isDark, required this.onAdd});

  @override
  State<_AddAlarmSheet> createState() => _AddAlarmSheetState();
}

class _AddAlarmSheetState extends State<_AddAlarmSheet> {
  int _hour = 8;
  int _minute = 0;
  String _label = '';

  @override
  Widget build(BuildContext context) {
    return Container(
      height: MediaQuery.of(context).size.height * 0.55,
      decoration: BoxDecoration(
        color: widget.isDark ? AppColors.darkCard : AppColors.lightCard,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
      ),
      child: Column(
        children: [
          Container(
            margin: const EdgeInsets.only(top: 12),
            width: 40,
            height: 4,
            decoration: BoxDecoration(
              color: widget.isDark ? AppColors.darkBorder : AppColors.lightBorder,
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 20, 20, 8),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'New Alarm',
                  style: TextStyle(
                    color: widget.isDark ? AppColors.textDark : AppColors.textPrimary,
                    fontSize: 20,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                TextButton(
                  onPressed: () => widget.onAdd(Alarm(
                    id: DateTime.now().millisecondsSinceEpoch.toString(),
                    hour: _hour,
                    minute: _minute,
                    label: _label.isEmpty ? 'Alarm' : _label,
                  )),
                  child: const Text('Save', style: TextStyle(color: AppColors.accent, fontWeight: FontWeight.w600)),
                ),
              ],
            ),
          ),
          Expanded(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                GestureDetector(
                  onTap: () async {
                    final time = await showTimePicker(
                      context: context,
                      initialTime: TimeOfDay(hour: _hour, minute: _minute),
                      builder: (context, child) {
                        return Theme(
                          data: Theme.of(context).copyWith(
                            colorScheme: Theme.of(context).colorScheme.copyWith(
                              primary: AppColors.primary,
                            ),
                          ),
                          child: child!,
                        );
                      },
                    );
                    if (time != null) {
                      setState(() {
                        _hour = time.hour;
                        _minute = time.minute;
                      });
                    }
                  },
                  child: Text(
                    '${_hour.toString().padLeft(2, '0')}:${_minute.toString().padLeft(2, '0')}',
                    style: TextStyle(
                      color: widget.isDark ? AppColors.textDark : AppColors.textPrimary,
                      fontSize: 56,
                      fontWeight: FontWeight.w200,
                      letterSpacing: 4,
                    ),
                  ),
                ),
                const SizedBox(height: 20),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: TextField(
                    decoration: InputDecoration(
                      hintText: 'Label (optional)',
                      hintStyle: TextStyle(
                        color: widget.isDark ? AppColors.textDarkSecondary : AppColors.textSecondary,
                      ),
                      filled: true,
                      fillColor: widget.isDark ? AppColors.darkCard2 : AppColors.lightBg,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(14),
                        borderSide: BorderSide.none,
                      ),
                      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                    ),
                    style: TextStyle(
                      color: widget.isDark ? AppColors.textDark : AppColors.textPrimary,
                    ),
                    onChanged: (v) => _label = v,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
