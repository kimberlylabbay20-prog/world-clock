class Currency {
  final String code;
  final String name;
  final String symbol;
  final String flag;
  double rate;

  Currency({
    required this.code,
    required this.name,
    required this.symbol,
    required this.flag,
    this.rate = 1.0,
  });

  static List<Currency> get populars => [
        Currency(code: 'USD', name: 'US Dollar', symbol: '\$', flag: '🇺🇸', rate: 1.0),
        Currency(code: 'PHP', name: 'Philippine Peso', symbol: '₱', flag: '🇵🇭', rate: 58.5),
        Currency(code: 'EUR', name: 'Euro', symbol: '€', flag: '🇪🇺', rate: 0.92),
        Currency(code: 'JPY', name: 'Japanese Yen', symbol: '¥', flag: '🇯🇵', rate: 155.0),
        Currency(code: 'KRW', name: 'South Korean Won', symbol: '₩', flag: '🇰🇷', rate: 1380.0),
        Currency(code: 'GBP', name: 'British Pound', symbol: '£', flag: '🇬🇧', rate: 0.79),
        Currency(code: 'AUD', name: 'Australian Dollar', symbol: 'A\$', flag: '🇦🇺', rate: 1.55),
        Currency(code: 'CAD', name: 'Canadian Dollar', symbol: 'C\$', flag: '🇨🇦', rate: 1.38),
        Currency(code: 'SGD', name: 'Singapore Dollar', symbol: 'S\$', flag: '🇸🇬', rate: 1.35),
        Currency(code: 'CNY', name: 'Chinese Yuan', symbol: '¥', flag: '🇨🇳', rate: 7.24),
        Currency(code: 'CHF', name: 'Swiss Franc', symbol: 'Fr', flag: '🇨🇭', rate: 0.88),
        Currency(code: 'AED', name: 'UAE Dirham', symbol: 'د.إ', flag: '🇦🇪', rate: 3.67),
        Currency(code: 'INR', name: 'Indian Rupee', symbol: '₹', flag: '🇮🇳', rate: 83.5),
        Currency(code: 'MXN', name: 'Mexican Peso', symbol: 'Mex\$', flag: '🇲🇽', rate: 18.2),
        Currency(code: 'BRL', name: 'Brazilian Real', symbol: 'R\$', flag: '🇧🇷', rate: 5.1),
      ];
}
