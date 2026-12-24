/// Persisted theme preference.
enum AppThemeChoice {
  system,
  light,
  dark;

  String get storageKey {
    switch (this) {
      case AppThemeChoice.system:
        return 'system';
      case AppThemeChoice.light:
        return 'light';
      case AppThemeChoice.dark:
        return 'dark';
    }
  }

  String get label {
    switch (this) {
      case AppThemeChoice.system:
        return 'System';
      case AppThemeChoice.light:
        return 'Light';
      case AppThemeChoice.dark:
        return 'Dark';
    }
  }

  static AppThemeChoice fromStorageKey(String? raw) {
    switch (raw) {
      case 'light':
        return AppThemeChoice.light;
      case 'dark':
        return AppThemeChoice.dark;
      default:
        return AppThemeChoice.system;
    }
  }

  static AppThemeChoice? tryParseStrict(Object? raw) {
    if (raw is! String) return null;
    for (final value in AppThemeChoice.values) {
      if (value.storageKey == raw) return value;
    }
    return null;
  }
}

/// Persisted display unit for pet weights (canonical storage is always kg).
enum WeightUnit {
  kg,
  lb;

  static const double _kgPerLb = 0.45359237;
  static const double _lbPerKg = 1 / _kgPerLb;

  String get storageKey => this == WeightUnit.lb ? 'lb' : 'kg';
  String get symbol => this == WeightUnit.lb ? 'lb' : 'kg';
  String get label => this == WeightUnit.lb ? 'Pounds (lb)' : 'Kilograms (kg)';

  static WeightUnit fromStorageKey(String? raw) {
    return raw == 'lb' ? WeightUnit.lb : WeightUnit.kg;
  }

  static WeightUnit? tryParseStrict(Object? raw) {
    if (raw == 'kg') return WeightUnit.kg;
    if (raw == 'lb') return WeightUnit.lb;
    return null;
  }

  static double kgToLb(double kg) => kg * _lbPerKg;
  static double lbToKg(double lb) => lb * _kgPerLb;

  double fromKg(double kg) => this == WeightUnit.lb ? kgToLb(kg) : kg;
  double toKg(double value) => this == WeightUnit.lb ? lbToKg(value) : value;

  String format(double kg, {int decimals = 1, bool includeUnit = true}) {
    final converted = fromKg(kg);
    final valueStr = _trimTrailingZero(converted.toStringAsFixed(decimals));
    return includeUnit ? '$valueStr $symbol' : valueStr;
  }

  String formatDelta(double deltaKg, {int decimals = 2}) {
    final converted = fromKg(deltaKg);
    if (converted.abs() < 0.005) return '0 $symbol';
    final sign = converted > 0 ? '+' : '';
    final valueStr = _trimTrailingZero(converted.toStringAsFixed(decimals));
    return '$sign$valueStr $symbol';
  }

  static String _trimTrailingZero(String s) {
    if (!s.contains('.')) return s;
    var result = s;
    while (result.endsWith('0')) {
      result = result.substring(0, result.length - 1);
    }
    if (result.endsWith('.')) {
      result = result.substring(0, result.length - 1);
    }
    return result;
  }
}
