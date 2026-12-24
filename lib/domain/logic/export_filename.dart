/// Helpers for generating consistent, filesystem-safe export filenames.
abstract final class ExportFilename {
  /// Returns `pawlog-<table>-YYYYMMDD.csv` with [table] sanitized.
  static String forTable(String table, DateTime date) {
    final safeTable = sanitize(table);
    return 'pawlog-$safeTable-${_dateStamp(date)}.csv';
  }

  /// Returns `pawlog-backup-YYYYMMDD-HHmm.json` for [date].
  static String backupFilename(DateTime date) {
    final hour = date.hour.toString().padLeft(2, '0');
    final minute = date.minute.toString().padLeft(2, '0');
    return 'pawlog-backup-${_dateStamp(date)}-$hour$minute.json';
  }

  /// Converts [raw] into a lowercase, ASCII, filesystem-safe filename segment.
  ///
  /// Non-alphanumeric characters (other than `-` and `_`) are replaced with
  /// `-`, consecutive hyphens are collapsed, and leading or trailing `-`/`_`
  /// separators are trimmed. Falls back to `'export'` when nothing remains.
  static String sanitize(String raw) {
    final normalized = raw
        .trim()
        .toLowerCase()
        .replaceAll(RegExp(r'[^a-z0-9_-]+'), '-')
        .replaceAll(RegExp(r'-+'), '-')
        .replaceAll(RegExp(r'^[-_]+|[-_]+$'), '');
    return normalized.isEmpty ? 'export' : normalized;
  }

  static String _dateStamp(DateTime date) {
    final year = date.year.toString().padLeft(4, '0');
    final month = date.month.toString().padLeft(2, '0');
    final day = date.day.toString().padLeft(2, '0');
    return '$year$month$day';
  }
}
