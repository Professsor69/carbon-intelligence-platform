"""phase3_ghg_accounting_engine

Revision ID: c3d4e5f6a7b8
Revises: f2b1c3d4e5f6
Create Date: 2026-10-31 02:30:00.000000

"""
from typing import Sequence, Union
from alembic import op
import sqlalchemy as sa


# revision identifiers, used by Alembic.
revision: str = 'c3d4e5f6a7b8'
down_revision: Union[str, Sequence[str], None] = 'f2b1c3d4e5f6'
branch_labels: Union[str, Sequence[str], None] = None
depends_on: Union[str, Sequence[str], None] = None


def upgrade() -> None:
    """Create emissions_ledger and calculation_runs tables; expand activity_records."""
    # 1. Expand activity_records with market-based instrument attributes
    with op.batch_alter_table('activity_records', schema=None) as batch_op:
        batch_op.add_column(sa.Column('market_based_instrument', sa.String(length=100), nullable=True))
        batch_op.add_column(sa.Column('contract_emission_factor', sa.Float(), nullable=True))

    # 2. Create emissions_ledger table
    op.create_table(
        'emissions_ledger',
        sa.Column('id', sa.String(length=36), nullable=False),
        sa.Column('organization_id', sa.String(length=36), nullable=False),
        sa.Column('unit_id', sa.String(length=36), nullable=True),
        sa.Column('activity_record_id', sa.String(length=36), nullable=True),
        sa.Column('scope', sa.String(length=30), nullable=False),
        sa.Column('category', sa.String(length=80), nullable=False),
        sa.Column('subcategory', sa.String(length=100), nullable=True),
        sa.Column('original_quantity', sa.Float(), nullable=False),
        sa.Column('original_unit', sa.String(length=30), nullable=False),
        sa.Column('normalized_quantity', sa.Float(), nullable=False),
        sa.Column('normalized_unit', sa.String(length=30), nullable=False),
        sa.Column('emission_factor_id', sa.String(length=36), nullable=True),
        sa.Column('emission_factor_version', sa.String(length=30), nullable=False),
        sa.Column('emission_factor_value', sa.Float(), nullable=False),
        sa.Column('factor_source', sa.String(length=255), nullable=True),
        sa.Column('factor_geography', sa.String(length=50), nullable=True),
        sa.Column('gwp_version', sa.String(length=20), nullable=False, server_default='AR6'),
        sa.Column('co2_kg', sa.Float(), nullable=True),
        sa.Column('ch4_kg', sa.Float(), nullable=True),
        sa.Column('n2o_kg', sa.Float(), nullable=True),
        sa.Column('gas_emissions', sa.JSON(), nullable=True),
        sa.Column('emissions_kg_co2e', sa.Float(), nullable=False),
        sa.Column('emissions_tco2e', sa.Float(), nullable=False),
        sa.Column('calculation_method', sa.String(length=50), nullable=False, server_default='AVERAGE_DATA'),
        sa.Column('market_based_instrument', sa.String(length=100), nullable=True),
        sa.Column('market_based_evidence_url', sa.String(length=500), nullable=True),
        sa.Column('reporting_period', sa.String(length=20), nullable=False),
        sa.Column('activity_date', sa.Date(), nullable=False),
        sa.Column('calculated_at', sa.DateTime(timezone=True), nullable=False),
        sa.Column('is_verified', sa.Boolean(), nullable=False, server_default=sa.true()),
        sa.Column('is_official_inventory', sa.Boolean(), nullable=False, server_default=sa.true()),
        sa.Column('is_superseded', sa.Boolean(), nullable=False, server_default=sa.false()),
        sa.Column('superseded_by_id', sa.String(length=36), nullable=True),
        sa.Column('recalculation_reason', sa.Text(), nullable=True),
        sa.Column('calculation_provenance', sa.JSON(), nullable=True),
        sa.Column('created_by', sa.String(length=36), nullable=True),
        sa.Column('created_at', sa.DateTime(timezone=True), nullable=False),
        sa.Column('updated_at', sa.DateTime(timezone=True), nullable=False),
        sa.ForeignKeyConstraint(['organization_id'], ['organizations.id'], ondelete='CASCADE'),
        sa.ForeignKeyConstraint(['unit_id'], ['organization_units.id'], ondelete='SET NULL'),
        sa.ForeignKeyConstraint(['activity_record_id'], ['activity_records.id'], ondelete='SET NULL'),
        sa.ForeignKeyConstraint(['emission_factor_id'], ['emission_factors.id'], ondelete='SET NULL'),
        sa.ForeignKeyConstraint(['created_by'], ['users.id'], ondelete='SET NULL'),
        sa.PrimaryKeyConstraint('id')
    )
    op.create_index('ix_emissions_ledger_id', 'emissions_ledger', ['id'], unique=False)
    op.create_index('ix_emissions_ledger_organization_id', 'emissions_ledger', ['organization_id'], unique=False)
    op.create_index('ix_emissions_ledger_scope', 'emissions_ledger', ['scope'], unique=False)
    op.create_index('ix_emissions_ledger_category', 'emissions_ledger', ['category'], unique=False)
    op.create_index('ix_emissions_ledger_reporting_period', 'emissions_ledger', ['reporting_period'], unique=False)
    op.create_index('ix_emissions_ledger_activity_date', 'emissions_ledger', ['activity_date'], unique=False)
    op.create_index('ix_ledger_org_scope_period', 'emissions_ledger', ['organization_id', 'scope', 'reporting_period'], unique=False)
    op.create_index('ix_ledger_org_official_active', 'emissions_ledger', ['organization_id', 'is_official_inventory', 'is_superseded'], unique=False)
    op.create_index('ix_ledger_org_date', 'emissions_ledger', ['organization_id', 'activity_date'], unique=False)

    # 3. Create calculation_runs table
    op.create_table(
        'calculation_runs',
        sa.Column('id', sa.String(length=36), nullable=False),
        sa.Column('organization_id', sa.String(length=36), nullable=False),
        sa.Column('reporting_period', sa.String(length=20), nullable=False),
        sa.Column('scope', sa.String(length=30), nullable=False, server_default='ALL'),
        sa.Column('consolidation_method', sa.String(length=50), nullable=False, server_default='OPERATIONAL_CONTROL'),
        sa.Column('gwp_version', sa.String(length=20), nullable=False, server_default='AR6'),
        sa.Column('total_activities_processed', sa.Numeric(precision=10, scale=0), nullable=False, server_default='0'),
        sa.Column('total_emissions_tco2e', sa.Float(), nullable=False, server_default='0.0'),
        sa.Column('scope1_tco2e', sa.Float(), nullable=False, server_default='0.0'),
        sa.Column('scope2_location_tco2e', sa.Float(), nullable=False, server_default='0.0'),
        sa.Column('scope2_market_tco2e', sa.Float(), nullable=False, server_default='0.0'),
        sa.Column('scope3_tco2e', sa.Float(), nullable=False, server_default='0.0'),
        sa.Column('status', sa.String(length=30), nullable=False, server_default='SUCCESS'),
        sa.Column('warnings', sa.JSON(), nullable=True),
        sa.Column('execution_notes', sa.Text(), nullable=True),
        sa.Column('executed_by', sa.String(length=36), nullable=True),
        sa.Column('created_at', sa.DateTime(timezone=True), nullable=False),
        sa.Column('updated_at', sa.DateTime(timezone=True), nullable=False),
        sa.ForeignKeyConstraint(['organization_id'], ['organizations.id'], ondelete='CASCADE'),
        sa.ForeignKeyConstraint(['executed_by'], ['users.id'], ondelete='SET NULL'),
        sa.PrimaryKeyConstraint('id')
    )
    op.create_index('ix_calculation_runs_id', 'calculation_runs', ['id'], unique=False)
    op.create_index('ix_calculation_runs_organization_id', 'calculation_runs', ['organization_id'], unique=False)
    op.create_index('ix_calculation_runs_reporting_period', 'calculation_runs', ['reporting_period'], unique=False)


def downgrade() -> None:
    """Drop calculation_runs and emissions_ledger; revert activity_records."""
    op.drop_table('calculation_runs')
    op.drop_table('emissions_ledger')
    with op.batch_alter_table('activity_records', schema=None) as batch_op:
        batch_op.drop_column('contract_emission_factor')
        batch_op.drop_column('market_based_instrument')
