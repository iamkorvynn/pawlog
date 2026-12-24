/// Pure RFC 4180 CSV formatting and field-escaping helpers for PawLog exports.
abstract final class CsvWriter {
  /// Standard RFC 4180 record terminator.
  static const String lineTerminator = '\r\n';

  /// Escapes a single CSV field according to RFC 4180 quoting rules.
  ///
  /// Null values serialize as an empty string. Fields containing a comma,
  /// double quote, carriage return, or line feed are wrapped in double quotes
  /// with internal double quotes doubled.
  static String escapeField(String? value) {
    if (value == null || value.isEmpty) return '';
    final needsQuoting =
        value.contains(',') ||
        value.contains('"') ||
        value.contains('\r') ||
        value.contains('\n');
    if (!needsQuoting) return value;
    final escaped = value.replaceAll('"', '""');
    return '"$escaped"';
  }

  /// Formats a single CSV record without a trailing line terminator.
  static String row(List<Object?> values) {
    if (values.isEmpty) return '';
    return values.map(_stringifyValue).map(escapeField).join(',');
  }

  /// Builds a complete CRLF-terminated CSV document from [headers] and [rows].
  ///
  /// Every line, including the final record (or the header line when [rows] is
  /// empty), ends with `\r\n`.
  static String document({
    required List<String> headers,
    required List<List<Object?>> rows,
  }) {
    final buffer = StringBuffer()
      ..write(row(headers))
      ..write(lineTerminator);
    for (final record in rows) {
      buffer
        ..write(row(record))
        ..write(lineTerminator);
    }
    return buffer.toString();
  }

  /// Formats [value] as an ISO 8601 calendar date (`YYYY-MM-DD`).
  ///
  /// Returns an empty string when [value] is `null`.
  static String formatDate(DateTime? value) {
    if (value == null) return '';
    final year = value.year.toString().padLeft(4, '0');
    final month = value.month.toString().padLeft(2, '0');
    final day = value.day.toString().padLeft(2, '0');
    return '$year-$month-$day';
  }

  /// Formats [value] as an ISO 8601 timestamp string.
  ///
  /// Returns an empty string when [value] is `null`.
  static String formatDateTime(DateTime? value) {
    if (value == null) return '';
    return value.toIso8601String();
  }

  /// Formats [value] as a decimal string with trailing fractional zeros trimmed.
  ///
  /// Returns an empty string for `null`, `NaN`, or infinite values. Negative
  /// zero is normalized to `'0'`.
  static String formatNumber(double? value, {int maxDecimals = 6}) {
    if (value == null || !value.isFinite) return '';
    if (value == 0) return '0';
    if (maxDecimals <= 0) {
      final rounded = value.toStringAsFixed(0);
      return rounded == '-0' ? '0' : rounded;
    }
    var text = value.toStringAsFixed(maxDecimals);
    if (text.contains('.')) {
      text = text.replaceFirst(RegExp(r'0+$'), '');
      if (text.endsWith('.')) {
        text = text.substring(0, text.length - 1);
      }
    }
    return text == '-0' ? '0' : text;
  }

  /// Formats a boolean as `'yes'` or `'no'`.
  static String boolText(bool value) => value ? 'yes' : 'no';

  static String _stringifyValue(Object? value) {
    if (value == null) return '';
    if (value is String) return value;
    if (value is bool) return boolText(value);
    if (value is DateTime) return formatDateTime(value);
    if (value is double) return formatNumber(value);
    return value.toString();
  }
}
