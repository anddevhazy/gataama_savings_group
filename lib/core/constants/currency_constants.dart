class Currency {
  final String code;
  final String name;
  final String symbol;
  final String flag;
  final bool isDefault;

  const Currency({
    required this.code,
    required this.name,
    required this.symbol,
    required this.flag,
    this.isDefault = false,
  });

  // Add format method for currency instances
  String format(double amount) {
    return '$symbol ${amount.toStringAsFixed(2)}';
  }
}

class CurrencyConstants {
  // Default primary currency
  static const Currency ugandanShilling = Currency(
    code: 'UGX',
    name: 'Ugandan Shilling',
    symbol: 'USh',
    flag: '🇺🇬',
    isDefault: true,
  );

  // All supported global currencies sorted alphabetically by region
  static const List<Currency> allCurrencies = [
    // Primary currency (Uganda)
    ugandanShilling,

    // Africa
    Currency(code: 'KES', name: 'Kenyan Shilling', symbol: 'KSh', flag: '🇰🇪'),
    Currency(
      code: 'TZS',
      name: 'Tanzanian Shilling',
      symbol: 'TSh',
      flag: '🇹🇿',
    ),
    Currency(code: 'RWF', name: 'Rwandan Franc', symbol: 'FRw', flag: '🇷🇼'),
    Currency(
      code: 'ZAR',
      name: 'South African Rand',
      symbol: 'R',
      flag: '🇿🇦',
    ),
    Currency(code: 'NGN', name: 'Nigerian Naira', symbol: '₦', flag: '🇳🇬'),
    Currency(code: 'GHS', name: 'Ghanaian Cedi', symbol: 'GH₵', flag: '🇬🇭'),
    Currency(code: 'EGP', name: 'Egyptian Pound', symbol: 'E£', flag: '🇪🇬'),

    // Americas
    Currency(code: 'USD', name: 'US Dollar', symbol: '\$', flag: '🇺🇸'),
    Currency(code: 'CAD', name: 'Canadian Dollar', symbol: 'C\$', flag: '🇨🇦'),
    Currency(code: 'BRL', name: 'Brazilian Real', symbol: 'R\$', flag: '🇧🇷'),
    Currency(code: 'ARS', name: 'Argentine Peso', symbol: 'AR\$', flag: '🇦🇷'),
    Currency(code: 'MXN', name: 'Mexican Peso', symbol: 'MX\$', flag: '🇲🇽'),

    // Europe
    Currency(code: 'EUR', name: 'Euro', symbol: '€', flag: '🇪🇺'),
    Currency(code: 'GBP', name: 'British Pound', symbol: '£', flag: '🇬🇧'),
    Currency(code: 'CHF', name: 'Swiss Franc', symbol: 'CHF', flag: '🇨🇭'),
    Currency(code: 'SEK', name: 'Swedish Krona', symbol: 'kr', flag: '🇸🇪'),
    Currency(code: 'NOK', name: 'Norwegian Krone', symbol: 'kr', flag: '🇳🇴'),
    Currency(code: 'DKK', name: 'Danish Krone', symbol: 'kr', flag: '🇩🇰'),
    Currency(code: 'PLN', name: 'Polish Zloty', symbol: 'zł', flag: '🇵🇱'),
    Currency(code: 'RUB', name: 'Russian Ruble', symbol: '₽', flag: '🇷🇺'),
    Currency(code: 'TRY', name: 'Turkish Lira', symbol: '₺', flag: '🇹🇷'),

    // Asia
    Currency(code: 'CNY', name: 'Chinese Yuan', symbol: '¥', flag: '🇨🇳'),
    Currency(code: 'JPY', name: 'Japanese Yen', symbol: '¥', flag: '🇯🇵'),
    Currency(code: 'INR', name: 'Indian Rupee', symbol: '₹', flag: '🇮🇳'),
    Currency(code: 'KRW', name: 'South Korean Won', symbol: '₩', flag: '🇰🇷'),
    Currency(
      code: 'SGD',
      name: 'Singapore Dollar',
      symbol: 'S\$',
      flag: '🇸🇬',
    ),
    Currency(
      code: 'HKD',
      name: 'Hong Kong Dollar',
      symbol: 'HK\$',
      flag: '🇭🇰',
    ),
    Currency(code: 'THB', name: 'Thai Baht', symbol: '฿', flag: '🇹🇭'),
    Currency(
      code: 'MYR',
      name: 'Malaysian Ringgit',
      symbol: 'RM',
      flag: '🇲🇾',
    ),
    Currency(
      code: 'IDR',
      name: 'Indonesian Rupiah',
      symbol: 'Rp',
      flag: '🇮🇩',
    ),
    Currency(code: 'PHP', name: 'Philippine Peso', symbol: '₱', flag: '🇵🇭'),
    Currency(code: 'PKR', name: 'Pakistani Rupee', symbol: '₨', flag: '🇵🇰'),
    Currency(code: 'BDT', name: 'Bangladeshi Taka', symbol: '৳', flag: '🇧🇩'),
    Currency(code: 'VND', name: 'Vietnamese Dong', symbol: '₫', flag: '🇻🇳'),
    Currency(code: 'AED', name: 'UAE Dirham', symbol: 'د.إ', flag: '🇦🇪'),
    Currency(code: 'SAR', name: 'Saudi Riyal', symbol: 'SR', flag: '🇸🇦'),
    Currency(code: 'ILS', name: 'Israeli Shekel', symbol: '₪', flag: '🇮🇱'),

    // Oceania
    Currency(
      code: 'AUD',
      name: 'Australian Dollar',
      symbol: 'A\$',
      flag: '🇦🇺',
    ),
    Currency(
      code: 'NZD',
      name: 'New Zealand Dollar',
      symbol: 'NZ\$',
      flag: '🇳🇿',
    ),
  ];

  // Get currency by code
  static Currency getCurrencyByCode(String code) {
    return allCurrencies.firstWhere(
      (currency) => currency.code == code,
      orElse: () => ugandanShilling,
    );
  }

  // Get default currency
  static Currency getDefaultCurrency() => ugandanShilling;

  // Format UGX specifically (commonly used method)
  static String formatUGX(double amount) {
    return 'USh ${amount.toStringAsFixed(2).replaceAllMapped(
          RegExp(r'(\d)(?=(\d{3})+(?!\d))'),
          (Match m) => '${m[1]},',
        )}';
  }

  // Format amount with currency
  static String formatAmount(double amount, String currencyCode) {
    final currency = getCurrencyByCode(currencyCode);
    return '${currency.symbol} ${amount.toStringAsFixed(2)}';
  }

  // Get popular currencies for quick selection
  static List<Currency> get popularCurrencies => [
        ugandanShilling, // Primary
        getCurrencyByCode('USD'),
        getCurrencyByCode('EUR'),
        getCurrencyByCode('GBP'),
        getCurrencyByCode('KES'),
        getCurrencyByCode('TZS'),
        getCurrencyByCode('ZAR'),
        getCurrencyByCode('NGN'),
      ];

  // Group currencies by region
  static Map<String, List<Currency>> get currenciesByRegion => {
        'Primary': [ugandanShilling],
        'Africa': allCurrencies
            .where(
              (c) => [
                'UGX',
                'KES',
                'TZS',
                'RWF',
                'ZAR',
                'NGN',
                'GHS',
                'EGP',
              ].contains(c.code),
            )
            .toList(),
        'Americas': allCurrencies
            .where((c) => ['USD', 'CAD', 'BRL', 'ARS', 'MXN'].contains(c.code))
            .toList(),
        'Europe': allCurrencies
            .where(
              (c) => [
                'EUR',
                'GBP',
                'CHF',
                'SEK',
                'NOK',
                'DKK',
                'PLN',
                'RUB',
                'TRY',
              ].contains(c.code),
            )
            .toList(),
        'Asia': allCurrencies
            .where(
              (c) => [
                'CNY',
                'JPY',
                'INR',
                'KRW',
                'SGD',
                'HKD',
                'THB',
                'MYR',
                'IDR',
                'PHP',
                'PKR',
                'BDT',
                'VND',
                'AED',
                'SAR',
                'ILS',
              ].contains(c.code),
            )
            .toList(),
        'Oceania': allCurrencies
            .where((c) => ['AUD', 'NZD'].contains(c.code))
            .toList(),
      };
}
