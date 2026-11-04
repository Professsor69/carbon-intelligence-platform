class ImportUploadResponse {
  final String batchId;
  final String fileName;
  final String fileType;
  final int totalRows;
  final List<String> headers;
  final List<Map<String, dynamic>> previewRows;
  final Map<String, String> suggestedMapping;

  ImportUploadResponse({
    required this.batchId,
    required this.fileName,
    required this.fileType,
    required this.totalRows,
    required this.headers,
    required this.previewRows,
    required this.suggestedMapping,
  });

  factory ImportUploadResponse.fromJson(Map<String, dynamic> json) {
    return ImportUploadResponse(
      batchId: json['batch_id'] as String? ?? '',
      fileName: json['file_name'] as String? ?? '',
      fileType: json['file_type'] as String? ?? '',
      totalRows: (json['total_rows'] as num?)?.toInt() ?? 0,
      headers: (json['headers'] as List<dynamic>?)?.map((e) => e.toString()).toList() ?? [],
      previewRows: (json['preview_rows'] as List<dynamic>?)
              ?.map((e) => Map<String, dynamic>.from(e as Map))
              .toList() ??
          [],
      suggestedMapping: (json['suggested_mapping'] as Map<String, dynamic>?)
              ?.map((k, v) => MapEntry(k, v.toString())) ??
          {},
    );
  }
}

class ImportValidationError {
  final dynamic row;
  final String field;
  final String error;
  final String rawValue;

  ImportValidationError({
    required this.row,
    required this.field,
    required this.error,
    required this.rawValue,
  });

  factory ImportValidationError.fromJson(Map<String, dynamic> json) {
    return ImportValidationError(
      row: json['row'] ?? '?',
      field: json['field'] as String? ?? '',
      error: json['error'] as String? ?? '',
      rawValue: json['raw_value']?.toString() ?? '',
    );
  }
}

class ImportDuplicateWarning {
  final dynamic row;
  final String message;
  final String rawValue;

  ImportDuplicateWarning({
    required this.row,
    required this.message,
    required this.rawValue,
  });

  factory ImportDuplicateWarning.fromJson(Map<String, dynamic> json) {
    return ImportDuplicateWarning(
      row: json['row'] ?? '?',
      message: json['message'] as String? ?? '',
      rawValue: json['raw_value']?.toString() ?? '',
    );
  }
}

class IngestionValidationResult {
  final String batchId;
  final String status;
  final int totalRows;
  final int validRowsCount;
  final int errorRowsCount;
  final int duplicateRowsCount;
  final List<ImportValidationError> errors;
  final List<ImportDuplicateWarning> duplicates;
  final List<Map<String, dynamic>> validPreview;

  IngestionValidationResult({
    required this.batchId,
    required this.status,
    required this.totalRows,
    required this.validRowsCount,
    required this.errorRowsCount,
    required this.duplicateRowsCount,
    required this.errors,
    required this.duplicates,
    required this.validPreview,
  });

  factory IngestionValidationResult.fromJson(Map<String, dynamic> json) {
    final summary = json['summary'] as Map<String, dynamic>? ?? {};
    return IngestionValidationResult(
      batchId: json['batch_id'] as String? ?? '',
      status: json['status'] as String? ?? '',
      totalRows: (summary['total_rows'] as num?)?.toInt() ?? 0,
      validRowsCount: (summary['valid_rows_count'] as num?)?.toInt() ?? 0,
      errorRowsCount: (summary['error_rows_count'] as num?)?.toInt() ?? 0,
      duplicateRowsCount: (summary['duplicate_rows_count'] as num?)?.toInt() ?? 0,
      errors: (json['errors'] as List<dynamic>?)
              ?.map((e) => ImportValidationError.fromJson(Map<String, dynamic>.from(e as Map)))
              .toList() ??
          [],
      duplicates: (json['duplicates'] as List<dynamic>?)
              ?.map((e) => ImportDuplicateWarning.fromJson(Map<String, dynamic>.from(e as Map)))
              .toList() ??
          [],
      validPreview: (json['valid_preview'] as List<dynamic>?)
              ?.map((e) => Map<String, dynamic>.from(e as Map))
              .toList() ??
          [],
    );
  }
}

class ImportBatchModel {
  final String id;
  final String organizationId;
  final String? unitId;
  final String fileName;
  final String fileType;
  final String status;
  final int totalRows;
  final int validRows;
  final int errorRows;
  final int duplicateRows;
  final String? createdAt;
  final String? committedAt;

  ImportBatchModel({
    required this.id,
    required this.organizationId,
    this.unitId,
    required this.fileName,
    required this.fileType,
    required this.status,
    required this.totalRows,
    required this.validRows,
    required this.errorRows,
    required this.duplicateRows,
    this.createdAt,
    this.committedAt,
  });

  factory ImportBatchModel.fromJson(Map<String, dynamic> json) {
    return ImportBatchModel(
      id: json['id'] as String? ?? '',
      organizationId: json['organization_id'] as String? ?? '',
      unitId: json['unit_id'] as String?,
      fileName: json['file_name'] as String? ?? '',
      fileType: json['file_type'] as String? ?? '',
      status: json['status'] as String? ?? 'UPLOADED',
      totalRows: (json['total_rows'] as num?)?.toInt() ?? 0,
      validRows: (json['valid_rows'] as num?)?.toInt() ?? 0,
      errorRows: (json['error_rows'] as num?)?.toInt() ?? 0,
      duplicateRows: (json['duplicate_rows'] as num?)?.toInt() ?? 0,
      createdAt: json['created_at']?.toString(),
      committedAt: json['committed_at']?.toString(),
    );
  }
}
