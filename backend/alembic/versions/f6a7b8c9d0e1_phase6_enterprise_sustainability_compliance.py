"""phase6_enterprise_sustainability_compliance

Revision ID: f6a7b8c9d0e1
Revises: e5f6a7b8c9d0
Create Date: 2026-11-04 14:50:00.000000
"""
from typing import Sequence, Union
from alembic import op
import sqlalchemy as sa

# revision identifiers, used by Alembic.
revision: str = 'f6a7b8c9d0e1'
down_revision: Union[str, None] = 'e5f6a7b8c9d0'
branch_labels: Union[str, Sequence[str], None] = None
depends_on: Union[str, Sequence[str], None] = None


def upgrade() -> None:
    # 1. compliance_frameworks
    op.create_table(
        'compliance_frameworks',
        sa.Column('id', sa.String(length=36), primary_key=True),
        sa.Column('code', sa.String(length=50), nullable=False, unique=True),
        sa.Column('name', sa.String(length=255), nullable=False),
        sa.Column('description', sa.Text(), nullable=True),
        sa.Column('governing_body', sa.String(length=255), nullable=False),
        sa.Column('is_active', sa.Boolean(), nullable=False, server_default='1'),
        sa.Column('created_at', sa.DateTime(), nullable=False),
        sa.Column('updated_at', sa.DateTime(), nullable=False),
    )
    op.create_index('ix_compliance_frameworks_code', 'compliance_frameworks', ['code'])

    # 2. framework_versions
    op.create_table(
        'framework_versions',
        sa.Column('id', sa.String(length=36), primary_key=True),
        sa.Column('framework_code', sa.String(length=50), sa.ForeignKey('compliance_frameworks.code', ondelete='CASCADE'), nullable=False),
        sa.Column('version_code', sa.String(length=50), nullable=False),
        sa.Column('valid_from_year', sa.Integer(), nullable=False),
        sa.Column('valid_to_year', sa.Integer(), nullable=True),
        sa.Column('metadata_json', sa.Text(), nullable=True),
        sa.Column('is_default', sa.Boolean(), nullable=False, server_default='0'),
        sa.Column('created_at', sa.DateTime(), nullable=False),
        sa.Column('updated_at', sa.DateTime(), nullable=False),
        sa.UniqueConstraint('framework_code', 'version_code', name='uq_framework_version'),
    )
    op.create_index('ix_framework_versions_framework_code', 'framework_versions', ['framework_code'])

    # 3. disclosure_templates
    op.create_table(
        'disclosure_templates',
        sa.Column('id', sa.String(length=36), primary_key=True),
        sa.Column('framework_code', sa.String(length=50), nullable=False),
        sa.Column('version_code', sa.String(length=50), nullable=False),
        sa.Column('framework_version_id', sa.String(length=36), sa.ForeignKey('framework_versions.id', ondelete='CASCADE'), nullable=True),
        sa.Column('code', sa.String(length=100), nullable=False),
        sa.Column('title', sa.String(length=255), nullable=False),
        sa.Column('section', sa.String(length=100), nullable=False),
        sa.Column('description', sa.Text(), nullable=True),
        sa.Column('reporting_instructions', sa.Text(), nullable=True),
        sa.Column('data_type', sa.String(length=50), nullable=False),
        sa.Column('unit', sa.String(length=50), nullable=True),
        sa.Column('is_required', sa.Boolean(), nullable=False, server_default='1'),
        sa.Column('iso_category', sa.String(length=50), nullable=True),
        sa.Column('phase_source_hint', sa.String(length=100), nullable=True),
        sa.Column('created_at', sa.DateTime(), nullable=False),
        sa.Column('updated_at', sa.DateTime(), nullable=False),
        sa.UniqueConstraint('framework_code', 'version_code', 'code', name='uq_template_fw_ver_code'),
    )
    op.create_index('ix_disclosure_templates_framework_code', 'disclosure_templates', ['framework_code'])
    op.create_index('ix_disclosure_templates_code', 'disclosure_templates', ['code'])

    # 4. disclosure_records
    op.create_table(
        'disclosure_records',
        sa.Column('id', sa.String(length=36), primary_key=True),
        sa.Column('organization_id', sa.String(length=36), sa.ForeignKey('organizations.id', ondelete='CASCADE'), nullable=False),
        sa.Column('organization_unit_id', sa.String(length=36), sa.ForeignKey('organization_units.id', ondelete='SET NULL'), nullable=True),
        sa.Column('framework_code', sa.String(length=50), nullable=False),
        sa.Column('version_code', sa.String(length=50), nullable=False),
        sa.Column('reporting_year', sa.Integer(), nullable=False),
        sa.Column('template_id', sa.String(length=36), sa.ForeignKey('disclosure_templates.id', ondelete='CASCADE'), nullable=False),
        sa.Column('template_code', sa.String(length=100), nullable=False),
        sa.Column('value_numeric', sa.Float(), nullable=True),
        sa.Column('value_text', sa.Text(), nullable=True),
        sa.Column('value_boolean', sa.Boolean(), nullable=True),
        sa.Column('value_json', sa.Text(), nullable=True),
        sa.Column('unit', sa.String(length=50), nullable=True),
        sa.Column('data_source', sa.String(length=50), nullable=False, server_default='MANUAL_ENTRY'),
        sa.Column('source_reference', sa.Text(), nullable=True),
        sa.Column('calculation_methodology', sa.Text(), nullable=True),
        sa.Column('reporting_notes', sa.Text(), nullable=True),
        sa.Column('review_status', sa.String(length=50), nullable=False, server_default='DRAFT'),
        sa.Column('responsible_owner_id', sa.String(length=36), sa.ForeignKey('users.id', ondelete='SET NULL'), nullable=True),
        sa.Column('reviewer_id', sa.String(length=36), sa.ForeignKey('users.id', ondelete='SET NULL'), nullable=True),
        sa.Column('review_comments', sa.Text(), nullable=True),
        sa.Column('reviewed_at', sa.DateTime(), nullable=True),
        sa.Column('created_at', sa.DateTime(), nullable=False),
        sa.Column('updated_at', sa.DateTime(), nullable=False),
        sa.UniqueConstraint('organization_id', 'framework_code', 'version_code', 'reporting_year', 'template_code', 'organization_unit_id', name='uq_disclosure_entry'),
    )
    op.create_index('ix_disclosure_lookup', 'disclosure_records', ['organization_id', 'framework_code', 'reporting_year'])

    # 5. environmental_data_records
    op.create_table(
        'environmental_data_records',
        sa.Column('id', sa.String(length=36), primary_key=True),
        sa.Column('organization_id', sa.String(length=36), sa.ForeignKey('organizations.id', ondelete='CASCADE'), nullable=False),
        sa.Column('organization_unit_id', sa.String(length=36), sa.ForeignKey('organization_units.id', ondelete='SET NULL'), nullable=True),
        sa.Column('reporting_year', sa.Integer(), nullable=False),
        sa.Column('period_start', sa.Date(), nullable=False),
        sa.Column('period_end', sa.Date(), nullable=False),
        sa.Column('category', sa.String(length=50), nullable=False),
        sa.Column('freshwater_withdrawal_kl', sa.Float(), nullable=True),
        sa.Column('surface_water_kl', sa.Float(), nullable=True),
        sa.Column('groundwater_kl', sa.Float(), nullable=True),
        sa.Column('third_party_water_kl', sa.Float(), nullable=True),
        sa.Column('recycled_water_kl', sa.Float(), nullable=True),
        sa.Column('consumption_kl', sa.Float(), nullable=True),
        sa.Column('discharge_kl', sa.Float(), nullable=True),
        sa.Column('water_intensity', sa.Float(), nullable=True),
        sa.Column('hazardous_waste_mt', sa.Float(), nullable=True),
        sa.Column('non_hazardous_waste_mt', sa.Float(), nullable=True),
        sa.Column('plastic_waste_mt', sa.Float(), nullable=True),
        sa.Column('e_waste_mt', sa.Float(), nullable=True),
        sa.Column('biomedical_waste_mt', sa.Float(), nullable=True),
        sa.Column('construction_demolition_mt', sa.Float(), nullable=True),
        sa.Column('waste_recycled_mt', sa.Float(), nullable=True),
        sa.Column('waste_reused_mt', sa.Float(), nullable=True),
        sa.Column('waste_recovered_mt', sa.Float(), nullable=True),
        sa.Column('waste_disposed_landfill_mt', sa.Float(), nullable=True),
        sa.Column('waste_incinerated_mt', sa.Float(), nullable=True),
        sa.Column('total_electricity_kwh', sa.Float(), nullable=True),
        sa.Column('renewable_electricity_kwh', sa.Float(), nullable=True),
        sa.Column('non_renewable_electricity_kwh', sa.Float(), nullable=True),
        sa.Column('total_fuel_gj', sa.Float(), nullable=True),
        sa.Column('renewable_share_percentage', sa.Float(), nullable=True),
        sa.Column('energy_intensity', sa.Float(), nullable=True),
        sa.Column('unit', sa.String(length=50), nullable=False),
        sa.Column('source_type', sa.String(length=50), nullable=False, server_default='MANUAL_ENTRY'),
        sa.Column('verification_status', sa.String(length=50), nullable=False, server_default='UNVERIFIED'),
        sa.Column('notes', sa.Text(), nullable=True),
        sa.Column('created_at', sa.DateTime(), nullable=False),
        sa.Column('updated_at', sa.DateTime(), nullable=False),
    )
    op.create_index('ix_env_data_lookup', 'environmental_data_records', ['organization_id', 'reporting_year', 'category'])

    # 6. audit_evidence
    op.create_table(
        'audit_evidence',
        sa.Column('id', sa.String(length=36), primary_key=True),
        sa.Column('organization_id', sa.String(length=36), sa.ForeignKey('organizations.id', ondelete='CASCADE'), nullable=False),
        sa.Column('organization_unit_id', sa.String(length=36), sa.ForeignKey('organization_units.id', ondelete='SET NULL'), nullable=True),
        sa.Column('document_type', sa.String(length=50), nullable=False),
        sa.Column('file_name', sa.String(length=255), nullable=False),
        sa.Column('file_size_bytes', sa.Integer(), nullable=False),
        sa.Column('storage_path', sa.String(length=512), nullable=False),
        sa.Column('mime_type', sa.String(length=100), nullable=False),
        sa.Column('sha256_checksum', sa.String(length=64), nullable=False),
        sa.Column('reporting_year', sa.Integer(), nullable=False),
        sa.Column('reporting_period', sa.String(length=50), nullable=False),
        sa.Column('uploaded_by_id', sa.String(length=36), sa.ForeignKey('users.id', ondelete='RESTRICT'), nullable=False),
        sa.Column('uploaded_at', sa.DateTime(), nullable=False),
        sa.Column('review_status', sa.String(length=50), nullable=False, server_default='PENDING_REVIEW'),
        sa.Column('reviewer_id', sa.String(length=36), sa.ForeignKey('users.id', ondelete='SET NULL'), nullable=True),
        sa.Column('reviewed_at', sa.DateTime(), nullable=True),
        sa.Column('review_comments', sa.Text(), nullable=True),
        sa.Column('version', sa.Integer(), nullable=False, server_default='1'),
        sa.Column('supersedes_evidence_id', sa.String(length=36), sa.ForeignKey('audit_evidence.id', ondelete='SET NULL'), nullable=True),
        sa.Column('is_active', sa.Boolean(), nullable=False, server_default='1'),
        sa.Column('created_at', sa.DateTime(), nullable=False),
        sa.Column('updated_at', sa.DateTime(), nullable=False),
    )
    op.create_index('ix_evidence_lookup', 'audit_evidence', ['organization_id', 'reporting_year', 'document_type'])
    op.create_index('ix_audit_evidence_sha256', 'audit_evidence', ['sha256_checksum'])

    # 7. disclosure_evidence_links
    op.create_table(
        'disclosure_evidence_links',
        sa.Column('id', sa.String(length=36), primary_key=True),
        sa.Column('disclosure_id', sa.String(length=36), sa.ForeignKey('disclosure_records.id', ondelete='CASCADE'), nullable=False),
        sa.Column('evidence_id', sa.String(length=36), sa.ForeignKey('audit_evidence.id', ondelete='CASCADE'), nullable=False),
        sa.Column('notes', sa.Text(), nullable=True),
        sa.Column('created_at', sa.DateTime(), nullable=False),
        sa.Column('updated_at', sa.DateTime(), nullable=False),
        sa.UniqueConstraint('disclosure_id', 'evidence_id', name='uq_disclosure_evidence'),
    )

    # 8. reporting_snapshots
    op.create_table(
        'reporting_snapshots',
        sa.Column('id', sa.String(length=36), primary_key=True),
        sa.Column('organization_id', sa.String(length=36), sa.ForeignKey('organizations.id', ondelete='CASCADE'), nullable=False),
        sa.Column('framework_code', sa.String(length=50), nullable=False),
        sa.Column('version_code', sa.String(length=50), nullable=False),
        sa.Column('reporting_year', sa.Integer(), nullable=False),
        sa.Column('version', sa.Integer(), nullable=False, server_default='1'),
        sa.Column('parent_snapshot_id', sa.String(length=36), sa.ForeignKey('reporting_snapshots.id', ondelete='SET NULL'), nullable=True),
        sa.Column('status', sa.String(length=50), nullable=False, server_default='DRAFT'),
        sa.Column('readiness_score', sa.Float(), nullable=False, server_default='0.0'),
        sa.Column('disclosures_count', sa.Integer(), nullable=False, server_default='0'),
        sa.Column('evidence_count', sa.Integer(), nullable=False, server_default='0'),
        sa.Column('snapshot_data_json', sa.Text(), nullable=False),
        sa.Column('submitted_by_id', sa.String(length=36), sa.ForeignKey('users.id', ondelete='SET NULL'), nullable=True),
        sa.Column('submitted_at', sa.DateTime(), nullable=True),
        sa.Column('reviewed_by_id', sa.String(length=36), sa.ForeignKey('users.id', ondelete='SET NULL'), nullable=True),
        sa.Column('reviewed_at', sa.DateTime(), nullable=True),
        sa.Column('approved_by_id', sa.String(length=36), sa.ForeignKey('users.id', ondelete='SET NULL'), nullable=True),
        sa.Column('approved_at', sa.DateTime(), nullable=True),
        sa.Column('reopen_justification', sa.Text(), nullable=True),
        sa.Column('reopened_by_id', sa.String(length=36), sa.ForeignKey('users.id', ondelete='SET NULL'), nullable=True),
        sa.Column('reopened_at', sa.DateTime(), nullable=True),
        sa.Column('created_at', sa.DateTime(), nullable=False),
        sa.Column('updated_at', sa.DateTime(), nullable=False),
        sa.UniqueConstraint('organization_id', 'framework_code', 'reporting_year', 'version', name='uq_org_snapshot_version'),
    )
    op.create_index('ix_snapshot_lookup', 'reporting_snapshots', ['organization_id', 'framework_code', 'reporting_year'])

    # 9. compliance_audit_logs
    op.create_table(
        'compliance_audit_logs',
        sa.Column('id', sa.String(length=36), primary_key=True),
        sa.Column('organization_id', sa.String(length=36), sa.ForeignKey('organizations.id', ondelete='CASCADE'), nullable=False),
        sa.Column('entity_type', sa.String(length=50), nullable=False),
        sa.Column('entity_id', sa.String(length=36), nullable=False),
        sa.Column('action', sa.String(length=50), nullable=False),
        sa.Column('actor_id', sa.String(length=36), sa.ForeignKey('users.id', ondelete='RESTRICT'), nullable=False),
        sa.Column('actor_email', sa.String(length=255), nullable=False),
        sa.Column('actor_role', sa.String(length=50), nullable=False),
        sa.Column('changes_json', sa.Text(), nullable=True),
        sa.Column('timestamp', sa.DateTime(), nullable=False),
        sa.Column('created_at', sa.DateTime(), nullable=False),
        sa.Column('updated_at', sa.DateTime(), nullable=False),
    )
    op.create_index('ix_compliance_audit_lookup', 'compliance_audit_logs', ['organization_id', 'entity_type', 'entity_id'])


def downgrade() -> None:
    op.drop_table('compliance_audit_logs')
    op.drop_table('reporting_snapshots')
    op.drop_table('disclosure_evidence_links')
    op.drop_table('audit_evidence')
    op.drop_table('environmental_data_records')
    op.drop_table('disclosure_records')
    op.drop_table('disclosure_templates')
    op.drop_table('framework_versions')
    op.drop_table('compliance_frameworks')

