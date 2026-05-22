class Alarm {
  final String id;
  final int hour;
  final int minute;
  final String label;
  bool enabled;
  final List<int> days;

  Alarm({
    required this.id,
    required this.hour,
    required this.minute,
    this.label = 'Alarm',
    this.enabled = true,
    this.days = const [],
  });

  String get timeString =>
      '${hour.toString().padLeft(2, '0')}:${minute.toString().padLeft(2, '0')}';

  String get period => hour >= 12 ? 'PM' : 'AM';

  int get displayHour => hour == 0 ? 12 : hour > 12 ? hour - 12 : hour;

  Map<String, dynamic> toJson() => {
        'id': id,
        'hour': hour,
        'minute': minute,
        'label': label,
        'enabled': enabled,
        'days': days,
      };

  factory Alarm.fromJson(Map<String, dynamic> json) => Alarm(
        id: json['id'],
        hour: json['hour'],
        minute: json['minute'],
        label: json['label'] ?? 'Alarm',
        enabled: json['enabled'] ?? true,
        days: List<int>.from(json['days'] ?? []),
      );

  Alarm copyWith({
    String? id,
    int? hour,
    int? minute,
    String? label,
    bool? enabled,
    List<int>? days,
  }) =>
      Alarm(
        id: id ?? this.id,
        hour: hour ?? this.hour,
        minute: minute ?? this.minute,
        label: label ?? this.label,
        enabled: enabled ?? this.enabled,
        days: days ?? this.days,
      );
}
