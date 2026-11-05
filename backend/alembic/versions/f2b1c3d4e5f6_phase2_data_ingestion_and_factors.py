"""phase2_data_ingestion_and_factors

Revision ID: f2b1c3d4e5f6
Revises: e1a0b3c2d4e5
Create Date: 2026-10-31 01:50:00.000000

"""
from typing import Sequence, Union
from alembic import op
import sqlalchemy as sa


# revision identifiers, used by Alembic.
revision: str = 'f2b1c3d4e5f6'
down_revision: Union[str, Sequence[str], None] = 'e1a0b3c2d4e5'
branch_labels: Union[str, Sequence[str], None] = None
depends_on: Union[str, Sequence[str], None] = None


def upgrade() -> None:
    """Create import_batches and activity_records tables; expand emission_factors."""
    # 1. Create import_batches table
    op.create_table(
        'import_batches',
        sa.Column('id', sa.String(length=36), nullable=False),
        sa.Column('organization_id', sa.String(length=36), nullable=False),
        sa.Column('created_by', sa.String(length=36), nullable=True),
        sa.Column('filename', sa.String(length=255), nullable=False),
        sa.Column('file_type', sa.String(length=20), nullable=False),
        sa.Column('file_size_bytes', sa.Integer(), nullable=True),
        sa.Column('storage_path', sa.String(length=500), nullable=True),
        sa.Column('status', sa.String(length=30), nullable=False, server_default='PENDING'),
        sa.Column('total_rows', sa.Integer(), nullable=False, server_default='0'),
        sa.Column('valid_rows', sa.Integer(), nullable=False, server_default='0'),
        sa.Column('error_rows', sa.Integer(), nullable=False, server_default='0'),
        sa.Column('duplicate_rows', sa.Integer(), nullable=False, server_default='0'),
        sa.Column('column_mapping', sa.JSON(), nullable=True),
        sa.Column('preview_data', sa.JSON(), nullable=True),
        sa.Column('validation_errors', sa.JSON(), nullable=True),
        sa.Column('summary', sa.JSON(), nullable=True),
        sa.Column('committed_at', sa.DateTime(timezone=True), nullable=True),
        sa.Column('created_at', sa.DateTime(timezone=True), nullable=False),
        sa.Column('updated_at', sa.DateTime(timezone=True), nullable=False),
        sa.ForeignKeyConstraint(['organization_id'], ['organizations.id'], ondelete='CASCADE'),
        sa.ForeignKeyConstraint(['created_by'], ['users.id'], ondelete='SET NULL'),
        sa.PrimaryKeyConstraint('id')
    )
    op.create_index('ix_import_batches_id', 'import_batches', ['id'], unique=False)
    op.create_index('ix_import_batches_organization_id', 'import_batches', ['organization_id'], unique=False)
    op.create_index('ix_import_batches_status', 'import_batches', ['status'], unique=False)
    op.create_index('ix_import_batches_org_status', 'import_batches', ['organization_id', 'status'], unique=False)

    # 2. Create activity_records table
    op.create_table(
        'activity_records',
        sa.Column('id', sa.String(length=36), nullable=False),
        sa.Column('organization_id', sa.String(length=36), nullable=False),
        sa.Column('unit_id', sa.String(length=36), nullable=True),
        sa.Column('category', sa.String(length=50), nullable=False),
        sa.Column('activity_type', sa.String(length=100), nullable=True),
        sa.Column('activity_date', sa.Date(), nullable=False),
        sa.Column('reporting_period', sa.String(length=20), nullable=True),
        sa.Column('quantity', sa.Float(), nullable=False),
        sa.Column('unit', sa.String(length=30), nullable=False),
        sa.Column('normalized_quantity', sa.Float(), nullable=False),
        sa.Column('normalized_unit', sa.String(length=30), nullable=False),
        sa.Column('source_supplier', sa.String(length=255), nullable=True),
        sa.Column('import_batch_id', sa.String(length=36), nullable=True),
        sa.Column('data_source', sa.String(length=50), nullable=False, server_default='MANUAL'),
        sa.Column('supporting_evidence_url', sa.String(length=500), nullable=True),
        sa.Column('supporting_evidence_filename', sa.String(length=255), nullable=True),
        sa.Column('review_status', sa.String(length=30), nullable=False, server_default='PENDING_REVIEW'),
        sa.Column('notes', sa.Text(), nullable=True),
        sa.Column('record_metadata', sa.JSON(), nullable=True),
        sa.Column('created_by', sa.String(length=36), nullable=True),
        sa.Column('created_at', sa.DateTime(timezone=True), nullable=False),
        sa.Column('updated_at', sa.DateTime(timezone=True), nullable=False),
        sa.ForeignKeyConstraint(['organization_id'], ['organizations.id'], ondelete='CASCADE'),
        sa.ForeignKeyConstraint(['unit_id'], ['organization_units.id'], ondelete='SET NULL'),
        sa.ForeignKeyConstraint(['import_batch_id'], ['import_batches.id'], ondelete='SET NULL'),
        sa.ForeignKeyConstraint(['created_by'], ['users.id'], ondelete='SET NULL'),
        sa.PrimaryKeyConstraint('id')
    )
    op.create_index('ix_activity_records_id', 'activity_records', ['id'], unique=False)
    op.create_index('ix_activity_records_organization_id', 'activity_records', ['organization_id'], unique=False)
    op.create_index('ix_activity_records_unit_id', 'activity_records', ['unit_id'], unique=False)
    op.create_index('ix_activity_records_category', 'activity_records', ['category'], unique=False)
    op.create_index('ix_activity_records_activity_date', 'activity_records', ['activity_date'], unique=False)
    op.create_index('ix_activity_records_review_status', 'activity_records', ['review_status'], unique=False)
    op.create_index('ix_activity_records_org_cat_date', 'activity_records', ['organization_id', 'category', 'activity_date'], unique=False)
    op.create_index('ix_activity_records_org_review', 'activity_records', ['organization_id', 'review_status'], unique=False)

    # 3. Add enterprise fields to emission_factors table
    with op.batch_alter_table('emission_factors', schema=None) as batch_op:
        batch_op.add_column(sa.Column('name', sa.String(length=150), nullable=True))
        batch_op.add_column(sa.Column('geography', sa.String(length=50), nullable=False, server_default='GLOBAL'))
        batch_op.add_column(sa.Column('applicable_activity', sa.String(length=150), nullable=True))
        batch_op.add_column(sa.Column('gas_coverage', sa.JSON(), nullable=True))
        batch_op.add_column(sa.Column('source_organization', sa.String(length=100), nullable=True))
        batch_op.add_column(sa.Column('source_reference', sa.String(length=255), nullable=True))
        batch_op.add_column(sa.Column('publication_year', sa.Integer(), nullable=True))
        batch_op.add_column(sa.Column('version', sa.String(length=20), nullable=False, server_default='1.0'))
        batch_op.add_column(sa.Column('is_current_version', sa.Boolean(), nullable=False, server_default='1'))
        batch_op.add_column(sa.Column('effective_from', sa.Date(), nullable=True))
        batch_op.add_column(sa.Column('effective_to', sa.Date(), nullable=True))
        batch_op.add_column(sa.Column('approval_status', sa.String(length=30), nullable=False, server_default='APPROVED'))
        batch_op.add_column(sa.Column('organization_id', sa.String(length=36), nullable=True))
        batch_op.add_column(sa.Column('created_by', sa.String(length=36), nullable=True))
        batch_op.create_index('ix_emission_factors_name', ['name'], unique=False)
        batch_op.create_index('ix_emission_factors_geography', ['geography'], unique=False)
        batch_op.create_index('ix_emission_factors_approval_status', ['approval_status'], unique=False)
        batch_op.create_foreign_key('fk_emission_factors_organization_id', 'organizations', ['organization_id'], ['id'], ondelete='CASCADE')
        batch_op.create_foreign_key('fk_emission_factors_created_by', 'users', ['created_by'], ['id'], ondelete='SET NULL')


def downgrade() -> None:
    """Revert Phase 2 ingestion tables and emission_factor fields."""
    with op.batch_alter_table('emission_factors', schema=None) as batch_op:
        batch_op.drop_constraint('fk_emission_factors_created_by', type_='foreignkey')
        batch_op.drop_constraint('fk_emission_factors_organization_id', type_='foreignkey')
        batch_op.drop_index('ix_emission_factors_approval_status')
        batch_op.drop_index('ix_emission_factors_geography')
        batch_op.drop_index('ix_emission_factors_name')
        batch_op.drop_column('created_by')
        batch_op.drop_column('organization_id')
        batch_op.drop_column('approval_status')
        batch_op.drop_column('effective_to')
        batch_op.drop_column('effective_from')
        batch_op.drop_column('is_current_version')
        batch_op.drop_column('version')
        batch_op.drop_column('publication_year')
        batch_op.drop_column('source_reference')
        batch_op.drop_column('source_organization')
        batch_op.drop_column('gas_coverage')
        batch_op.drop_column('applicable_activity')
        batch_op.drop_column('geography')
        batch_op.drop_column('name')

    op.drop_index('ix_activity_records_org_review', table_name='activity_records')
    op.drop_index('ix_activity_records_org_cat_date', table_name='activity_records')
    op.drop_index('ix_activity_records_review_status', table_name='activity_records')
    op.drop_index('ix_activity_records_activity_date', table_name='activity_records')
    op.drop_index('ix_activity_records_category', table_name='activity_records')
    op.drop_index('ix_activity_records_unit_id', table_name='activity_records')
    op.drop_index('ix_activity_records_organization_id', table_name='activity_records')
    op.drop_index('ix_activity_records_id', table_name='activity_records')
    op.drop_table('activity_records')

    op.drop_index('ix_import_batches_org_status', table_name='import_batches')
    op.drop_index('ix_import_batches_status', table_name='import_batches')
    op.drop_index('ix_import_batches_organization_id', table_name='import_batches')
    op.drop_index('ix_import_batches_id', table_name='import_batches')
    op.drop_table('import_batches')
