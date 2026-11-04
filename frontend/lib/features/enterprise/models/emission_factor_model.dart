class EmissionFactorModel {
  final String id;
  final String name;
  final String category;
  final String geography;
  final String applicableActivity;
  final String unit;
  final double co2eFactor;
  final String factorUnit;
  final Map<String, dynamic> gasCoverage;
  final String sourceOrganization;
  final String? sourceReference;
  final int publicationYear;
  final String? effectiveFrom;
  final String? effectiveTo;
  final String version;
  final bool isCurrentVersion;
  final String approvalStatus;
  final String? organizationId;
  final String? createdAt;
  final String? updatedAt;

  EmissionFactorModel({
    required this.id,
    required this.name,
    required this.category,
    required this.geography,
    required this.applicableActivity,
    required this.unit,
    required this.co2eFactor,
    required this.factorUnit,
    this.gasCoverage = const {},
    required this.sourceOrganization,
    this.sourceReference,
    required this.publicationYear,
    this.effectiveFrom,
    this.effectiveTo,
    this.version = '1.0',
    this.isCurrentVersion = true,
    this.approvalStatus = 'APPROVED',
    this.organizationId,
    this.createdAt,
    this.updatedAt,
  });

  factory EmissionFactorModel.fromJson(Map<String, dynamic> json) {
    return EmissionFactorModel(
      id: json['id'] as String? ?? '',
      name: json['name'] as String? ?? '',
      category: json['category'] as String? ?? '',
      geography: json['geography'] as String? ?? '',
      applicableActivity: json['applicable_activity'] as String? ?? '',
      unit: json['unit'] as String? ?? '',
      co2eFactor: (json['co2e_factor'] as num?)?.toDouble() ?? 0.0,
      factorUnit: json['factor_unit'] as String? ?? '',
      gasCoverage: json['gas_coverage'] is Map
          ? Map<String, dynamic>.from(json['gas_coverage'] as Map)
          : const {},
      sourceOrganization: json['source_organization'] as String? ?? '',
      sourceReference: json['source_reference'] as String?,
      publicationYear: (json['publication_year'] as num?)?.toInt() ?? 2024,
      effectiveFrom: json['effective_from']?.toString(),
      effectiveTo: json['effective_to']?.toString(),
      version: json['version'] as String? ?? '1.0',
      isCurrentVersion: json['is_current_version'] as bool? ?? true,
      approvalStatus: json['approval_status'] as String? ?? 'APPROVED',
      organizationId: json['organization_id'] as String?,
      createdAt: json['created_at']?.toString(),
      updatedAt: json['updated_at']?.toString(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'name': name,
      'category': category,
      'geography': geography,
      'applicable_activity': applicableActivity,
      'unit': unit,
      'co2e_factor': co2eFactor,
      'factor_unit': factorUnit,
      'gas_coverage': gasCoverage,
      'source_organization': sourceOrganization,
      if (sourceReference != null) 'source_reference': sourceReference,
      'publication_year': publicationYear,
      if (effectiveFrom != null) 'effective_from': effectiveFrom,
      if (effectiveTo != null) 'effective_to': effectiveTo,
      'version': version,
      'approval_status': approvalStatus,
      if (organizationId != null) 'organization_id': organizationId,
    };
  }
}
