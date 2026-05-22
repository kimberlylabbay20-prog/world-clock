class CityClock {
  final String id;
  final String name;
  final String country;
  final String timezone;
  final String flag;
  final double utcOffset;

  CityClock({
    required this.id,
    required this.name,
    required this.country,
    required this.timezone,
    required this.flag,
    required this.utcOffset,
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'country': country,
        'timezone': timezone,
        'flag': flag,
        'utcOffset': utcOffset,
      };

  factory CityClock.fromJson(Map<String, dynamic> json) => CityClock(
        id: json['id'],
        name: json['name'],
        country: json['country'],
        timezone: json['timezone'],
        flag: json['flag'],
        utcOffset: (json['utcOffset'] as num).toDouble(),
      );

  static List<CityClock> get defaults => [
        CityClock(
            id: 'mnl',
            name: 'Manila',
            country: 'Philippines',
            timezone: 'Asia/Manila',
            flag: '🇵🇭',
            utcOffset: 8),
        CityClock(
            id: 'tyo',
            name: 'Tokyo',
            country: 'Japan',
            timezone: 'Asia/Tokyo',
            flag: '🇯🇵',
            utcOffset: 9),
        CityClock(
            id: 'nyc',
            name: 'New York',
            country: 'United States',
            timezone: 'America/New_York',
            flag: '🇺🇸',
            utcOffset: -5),
        CityClock(
            id: 'lon',
            name: 'London',
            country: 'United Kingdom',
            timezone: 'Europe/London',
            flag: '🇬🇧',
            utcOffset: 0),
        CityClock(
            id: 'sel',
            name: 'Seoul',
            country: 'South Korea',
            timezone: 'Asia/Seoul',
            flag: '🇰🇷',
            utcOffset: 9),
        CityClock(
            id: 'par',
            name: 'Paris',
            country: 'France',
            timezone: 'Europe/Paris',
            flag: '🇫🇷',
            utcOffset: 1),
        CityClock(
            id: 'dxb',
            name: 'Dubai',
            country: 'UAE',
            timezone: 'Asia/Dubai',
            flag: '🇦🇪',
            utcOffset: 4),
        CityClock(
            id: 'syd',
            name: 'Sydney',
            country: 'Australia',
            timezone: 'Australia/Sydney',
            flag: '🇦🇺',
            utcOffset: 11),
        CityClock(
            id: 'sin',
            name: 'Singapore',
            country: 'Singapore',
            timezone: 'Asia/Singapore',
            flag: '🇸🇬',
            utcOffset: 8),
        CityClock(
            id: 'ber',
            name: 'Berlin',
            country: 'Germany',
            timezone: 'Europe/Berlin',
            flag: '🇩🇪',
            utcOffset: 1),
        CityClock(
            id: 'mos',
            name: 'Moscow',
            country: 'Russia',
            timezone: 'Europe/Moscow',
            flag: '🇷🇺',
            utcOffset: 3),
        CityClock(
            id: 'tor',
            name: 'Toronto',
            country: 'Canada',
            timezone: 'America/Toronto',
            flag: '🇨🇦',
            utcOffset: -5),
      ];
}
