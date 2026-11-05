class ActivityRecordModel {
  final String id;
  final String organizationId;
  final String? unitId;
  final String? organizationUnitName;
  final String category;
  final String? activityType;
  final String activityDate;
  final String? reportingPeriod;
  final double quantity;
  final String unit;
  final double normalizedQuantity;
  final String normalizedUnit;
  final String? sourceSupplier;
  final String? importBatchId;
  final String dataSource;
  final String? supportingEvidenceUrl;
  final String? supportingEvidenceFilename;
  final String reviewStatus;
  final String? notes;
  final String? createdAt;
  final String? updatedAt;

  ActivityRecordModel({
    required this.id,
    required this.organizationId,
    this.unitId,
    this.organizationUnitName,
    required this.category,
    this.activityType,
    required this.activityDate,
    this.reportingPeriod,
    required this.quantity,
    required this.unit,
    required this.normalizedQuantity,
    required this.normalizedUnit,
    this.sourceSupplier,
    this.importBatchId,
    this.dataSource = 'MANUAL',
    this.supportingEvidenceUrl,
    this.supportingEvidenceFilename,
    this.reviewStatus = 'PENDING_REVIEW',
    this.notes,
    this.createdAt,
    this.updatedAt,
  });

  factory ActivityRecordModel.fromJson(Map<String, dynamic> json) {
    return ActivityRecordModel(
      id: json['id'] as String? ?? '',
      organizationId: json['organization_id'] as String? ?? '',
      unitId: json['unit_id'] as String?,
      organizationUnitName: json['organization_unit_name'] as String?,
      category: json['category'] as String? ?? 'ELECTRICITY',
      activityType: json['activity_type'] as String?,
      activityDate: json['activity_date']?.toString() ?? '',
      reportingPeriod: json['reporting_period'] as String?,
      quantity: (json['quantity'] as num?)?.toDouble() ?? 0.0,
      unit: json['unit'] as String? ?? '',
      normalizedQuantity: (json['normalized_quantity'] as num?)?.toDouble() ?? 0.0,
      normalizedUnit: json['normalized_unit'] as String? ?? '',
      sourceSupplier: json['source_supplier'] as String?,
      importBatchId: json['import_batch_id'] as String?,
      dataSource: json['data_source'] as String? ?? 'MANUAL',
      supportingEvidenceUrl: json['supporting_evidence_url'] as String?,
      supportingEvidenceFilename: json['supporting_evidence_filename'] as String?,
      reviewStatus: json['review_status'] as String? ?? 'PENDING_REVIEW',
      notes: json['notes'] as String?,
      createdAt: json['created_at']?.toString(),
      updatedAt: json['updated_at']?.toString(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'organization_id': organizationId,
      if (unitId != null) 'unit_id': unitId,
      'category': category,
      if (activityType != null) 'activity_type': activityType,
      'activity_date': activityDate,
      if (reportingPeriod != null) 'reporting_period': reportingPeriod,
      'quantity': quantity,
      'unit': unit,
      if (sourceSupplier != null) 'source_supplier': sourceSupplier,
      if (supportingEvidenceUrl != null) 'supporting_evidence_url': supportingEvidenceUrl,
      if (supportingEvidenceFilename != null) 'supporting_evidence_filename': supportingEvidenceFilename,
      'review_status': reviewStatus,
      if (notes != null) 'notes': notes,
    };
  }
}
