import 'dart:convert';

/// File format supported by PawLog data exports.
enum ExportFormat {
  csv,
  json;

  String get storageKey {
    switch (this) {
      case ExportFormat.csv:
        return 'csv';
      case ExportFormat.json:
        return 'json';
    }
  }

  String get label {
    switch (this) {
      case ExportFormat.csv:
        return 'CSV';
      case ExportFormat.json:
        return 'JSON';
    }
  }

  String get extension {
    switch (this) {
      case ExportFormat.csv:
        return 'csv';
      case ExportFormat.json:
        return 'json';
    }
  }

  static ExportFormat fromStorageKey(String? raw) {
    switch (raw) {
      case 'csv':
        return ExportFormat.csv;
      case 'json':
        return ExportFormat.json;
      default:
        return ExportFormat.csv;
    }
  }

  static ExportFormat? tryParseStrict(Object? raw) {
    if (raw is! String) return null;
    for (final value in ExportFormat.values) {
      if (value.storageKey == raw) return value;
    }
    return null;
  }
}

/// Immutable representation of a single generated export file.
class ExportFile {
  const ExportFile({
    required this.name,
    required this.content,
    required this.format,
    required this.rowCount,
  });

  final String name;
  final String content;
  final ExportFormat format;
  final int rowCount;

  /// Size of [content] when encoded as UTF-8 bytes.
  int get sizeBytes => utf8.encode(content).length;
}

/// Immutable collection of export files produced in a single export run.
class ExportBundle {
  const ExportBundle({
    required this.generatedAt,
    required this.files,
  });

  final DateTime generatedAt;
  final List<ExportFile> files;

  int get totalRows => files.fold<int>(0, (sum, file) => sum + file.rowCount);

  int get totalBytes => files.fold<int>(0, (sum, file) => sum + file.sizeBytes);

  List<String> get fileNames =>
      files.map((file) => file.name).toList(growable: false);
}

/// User-selectable table inclusion flags for a multi-file export.
class ExportOptions {
  const ExportOptions({
    this.includePets = true,
    this.includeCareLogs = true,
    this.includeWeights = true,
    this.includeVetRecords = true,
    this.includeMedications = true,
    this.includeMeals = true,
    this.includeWalks = true,
    this.includeCosts = true,
    this.includeGrooming = true,
    this.includeTraining = true,
    this.includeSymptoms = true,
    this.includeDocuments = true,
    this.includeVetAppointments = true,
  });

  final bool includePets;
  final bool includeCareLogs;
  final bool includeWeights;
  final bool includeVetRecords;
  final bool includeMedications;
  final bool includeMeals;
  final bool includeWalks;
  final bool includeCosts;
  final bool includeGrooming;
  final bool includeTraining;
  final bool includeSymptoms;
  final bool includeDocuments;
  final bool includeVetAppointments;

  /// Number of export tables currently enabled.
  int get selectedCount {
    var count = 0;
    if (includePets) count++;
    if (includeCareLogs) count++;
    if (includeWeights) count++;
    if (includeVetRecords) count++;
    if (includeMedications) count++;
    if (includeMeals) count++;
    if (includeWalks) count++;
    if (includeCosts) count++;
    if (includeGrooming) count++;
    if (includeTraining) count++;
    if (includeSymptoms) count++;
    if (includeDocuments) count++;
    if (includeVetAppointments) count++;
    return count;
  }

  ExportOptions copyWith({
    bool? includePets,
    bool? includeCareLogs,
    bool? includeWeights,
    bool? includeVetRecords,
    bool? includeMedications,
    bool? includeMeals,
    bool? includeWalks,
    bool? includeCosts,
    bool? includeGrooming,
    bool? includeTraining,
    bool? includeSymptoms,
    bool? includeDocuments,
    bool? includeVetAppointments,
  }) {
    return ExportOptions(
      includePets: includePets ?? this.includePets,
      includeCareLogs: includeCareLogs ?? this.includeCareLogs,
      includeWeights: includeWeights ?? this.includeWeights,
      includeVetRecords: includeVetRecords ?? this.includeVetRecords,
      includeMedications: includeMedications ?? this.includeMedications,
      includeMeals: includeMeals ?? this.includeMeals,
      includeWalks: includeWalks ?? this.includeWalks,
      includeCosts: includeCosts ?? this.includeCosts,
      includeGrooming: includeGrooming ?? this.includeGrooming,
      includeTraining: includeTraining ?? this.includeTraining,
      includeSymptoms: includeSymptoms ?? this.includeSymptoms,
      includeDocuments: includeDocuments ?? this.includeDocuments,
      includeVetAppointments:
          includeVetAppointments ?? this.includeVetAppointments,
    );
  }
}
