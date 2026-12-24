import 'package:flutter_test/flutter_test.dart';
import 'package:pawlog/domain/logic/csv_writer.dart';

void main() {
  group('CsvWriter.escapeField', () {
    test('returns empty string for null', () {
      expect(CsvWriter.escapeField(null), '');
    });

    test('returns empty string for empty string', () {
      expect(CsvWriter.escapeField(''), '');
    });

    test('leaves plain ASCII text unquoted', () {
      expect(CsvWriter.escapeField('Luna'), 'Luna');
    });

    test('leaves text with spaces unquoted', () {
      expect(CsvWriter.escapeField('Golden Retriever'), 'Golden Retriever');
    });

    test('quotes field containing comma', () {
      expect(CsvWriter.escapeField('food, water'), '"food, water"');
    });

    test('quotes field containing double quote and doubles it', () {
      expect(CsvWriter.escapeField('Good "boy"'), '"Good ""boy"""');
    });

    test('quotes single double quote correctly', () {
      expect(CsvWriter.escapeField('"'), '""""');
    });

    test('quotes field containing multiple consecutive quotes', () {
      expect(CsvWriter.escapeField('a""b'), '"a""""b"');
    });

    test('quotes field containing LF newline', () {
      expect(CsvWriter.escapeField('line1\nline2'), '"line1\nline2"');
    });

    test('quotes field containing CRLF newline', () {
      expect(CsvWriter.escapeField('line1\r\nline2'), '"line1\r\nline2"');
    });

    test('quotes field containing standalone CR', () {
      expect(CsvWriter.escapeField('line1\rline2'), '"line1\rline2"');
    });

    test('quotes field combining comma, quotes, and newlines', () {
      expect(
        CsvWriter.escapeField('Vet said: "rest, walk less"\nFollow up'),
        '"Vet said: ""rest, walk less""\nFollow up"',
      );
    });

    test('leaves accented unicode text unquoted', () {
      expect(CsvWriter.escapeField('Café résumé naïve'), 'Café résumé naïve');
    });

    test('leaves CJK unicode text unquoted', () {
      expect(CsvWriter.escapeField('ポチ散歩記録'), 'ポチ散歩記録');
    });

    test('leaves emoji unicode text unquoted', () {
      expect(CsvWriter.escapeField('Good dog 🐾'), 'Good dog 🐾');
    });

    test('quotes unicode text containing comma or quote', () {
      expect(CsvWriter.escapeField('犬, "元気" 🐾'), '"犬, ""元気"" 🐾"');
    });

    test('preserves leading and trailing whitespace without quoting', () {
      expect(CsvWriter.escapeField('  spaced  '), '  spaced  ');
    });

    test('leaves tabs unquoted', () {
      expect(CsvWriter.escapeField('a\tb'), 'a\tb');
    });
  });

  group('CsvWriter.row', () {
    test('returns empty string for empty list', () {
      expect(CsvWriter.row(const []), '');
    });

    test('formats single value without comma', () {
      expect(CsvWriter.row(const ['Milo']), 'Milo');
    });

    test('formats null entries as empty cells', () {
      expect(CsvWriter.row(const ['a', null, 'b', null]), 'a,,b,');
    });

    test('formats mixed primitive and domain types', () {
      final dt = DateTime.utc(2026, 5, 1, 8, 30);
      expect(
        CsvWriter.row([1, 'Milo', 12.5, true, false, dt, null]),
        '1,Milo,12.5,yes,no,2026-05-01T08:30:00.000Z,',
      );
    });

    test('escapes fields inside a row', () {
      expect(
        CsvWriter.row(const ['a,b', 'c"d', 'e\nf']),
        '"a,b","c""d","e\nf"',
      );
    });
  });

  group('CsvWriter.document', () {
    test('returns header line terminated with CRLF when rows are empty', () {
      expect(
        CsvWriter.document(headers: const ['ID', 'Name'], rows: const []),
        'ID,Name\r\n',
      );
    });

    test('joins header and multiple rows with CRLF and trailing CRLF', () {
      final csv = CsvWriter.document(
        headers: const ['ID', 'Name'],
        rows: const [
          [1, 'Bella'],
          [2, 'Max'],
        ],
      );
      expect(csv, 'ID,Name\r\n1,Bella\r\n2,Max\r\n');
    });

    test('preserves LF inside quoted fields while using CRLF between rows', () {
      final csv = CsvWriter.document(
        headers: const ['Pet', 'Notes'],
        rows: const [
          ['Milo', 'Morning walk\nEvening nap'],
          ['Luna', 'All good'],
        ],
      );
      expect(
        csv,
        'Pet,Notes\r\nMilo,"Morning walk\nEvening nap"\r\nLuna,All good\r\n',
      );
    });

    test('handles unicode headers and values accurately', () {
      final csv = CsvWriter.document(
        headers: const ['名前', 'メモ'],
        rows: const [
          ['ハチ', '元気 🐶'],
        ],
      );
      expect(csv, '名前,メモ\r\nハチ,元気 🐶\r\n');
    });
  });

  group('CsvWriter.formatDate & formatDateTime', () {
    test('formatDate returns empty string for null', () {
      expect(CsvWriter.formatDate(null), '');
    });

    test('formatDate zero-pads month, day, and year', () {
      expect(CsvWriter.formatDate(DateTime(2026, 3, 7)), '2026-03-07');
      expect(CsvWriter.formatDate(DateTime(42, 1, 2)), '0042-01-02');
    });

    test('formatDateTime returns empty string for null', () {
      expect(CsvWriter.formatDateTime(null), '');
    });

    test('formatDateTime formats UTC timestamp as ISO 8601', () {
      final dt = DateTime.utc(2026, 12, 26, 14, 5, 9);
      expect(CsvWriter.formatDateTime(dt), '2026-12-26T14:05:09.000Z');
    });
  });

  group('CsvWriter.formatNumber', () {
    test('returns empty string for null, NaN, and infinities', () {
      expect(CsvWriter.formatNumber(null), '');
      expect(CsvWriter.formatNumber(double.nan), '');
      expect(CsvWriter.formatNumber(double.infinity), '');
      expect(CsvWriter.formatNumber(double.negativeInfinity), '');
    });

    test('trims trailing fractional zeros and decimal point', () {
      expect(CsvWriter.formatNumber(12.0), '12');
      expect(CsvWriter.formatNumber(12.5000), '12.5');
      expect(CsvWriter.formatNumber(100.0), '100');
      expect(CsvWriter.formatNumber(-3.2500), '-3.25');
    });

    test('normalizes negative zero and sub-precision negative values', () {
      expect(CsvWriter.formatNumber(-0.0), '0');
      expect(CsvWriter.formatNumber(-0.0000001), '0');
    });

    test('cleans floating-point representation noise', () {
      expect(CsvWriter.formatNumber(0.1 + 0.2), '0.3');
    });

    test('respects custom maxDecimals including zero', () {
      expect(CsvWriter.formatNumber(3.14159, maxDecimals: 2), '3.14');
      expect(CsvWriter.formatNumber(3.7, maxDecimals: 0), '4');
      expect(CsvWriter.formatNumber(-0.2, maxDecimals: 0), '0');
    });
  });

  group('CsvWriter.boolText', () {
    test('formats true as yes and false as no', () {
      expect(CsvWriter.boolText(true), 'yes');
      expect(CsvWriter.boolText(false), 'no');
    });
  });
}
