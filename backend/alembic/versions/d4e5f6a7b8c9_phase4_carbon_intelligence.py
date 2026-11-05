"""phase4_carbon_intelligence

Revision ID: d4e5f6a7b8c9
Revises: c3d4e5f6a7b8
Create Date: 2026-11-04 12:30:00.000000

"""
from typing import Sequence, Union
from alembic import op
import sqlalchemy as sa


# revision identifiers, used by Alembic.
revision: str = 'd4e5f6a7b8c9'
down_revision: Union[str, Sequence[str], None] = 'c3d4e5f6a7b8'
branch_labels: Union[str, Sequence[str], None] = None
depends_on: Union[str, Sequence[str], None] = None


def upgrade() -> None:
    """Create emissions_forecasts, emissions_anomalies, and reduction_recommendations tables."""
    # 1. emissions_forecasts
    op.create_table(
        'emissions_forecasts',
        sa.Column('id', sa.String(length=36), nullable=False),
        sa.Column('organization_id', sa.String(length=36), nullable=False),
        sa.Column('unit_id', sa.String(length=36), nullable=True),
        sa.Column('scope', sa.String(length=30), nullable=True),
        sa.Column('forecast_period', sa.String(length=20), nullable=False),
        sa.Column('predicted_tco2e', sa.Float(), nullable=False),
        sa.Column('lower_bound_80', sa.Float(), nullable=True),
        sa.Column('upper_bound_80', sa.Float(), nullable=True),
        sa.Column('lower_bound_95', sa.Float(), nullable=True),
        sa.Column('upper_bound_95', sa.Float(), nullable=True),
        sa.Column('model_type', sa.String(length=50), nullable=False),
        sa.Column('model_version', sa.String(length=30), nullable=False, server_default='1.0.0'),
        sa.Column('training_start_period', sa.String(length=20), nullable=True),
        sa.Column('training_end_period', sa.String(length=20), nullable=True),
        sa.Column('data_points_count', sa.Integer(), nullable=False, server_default='0'),
        sa.Column('evaluation_metrics', sa.JSON(), nullable=True),
        sa.Column('data_sufficiency', sa.String(length=30), nullable=False, server_default='SUFFICIENT'),
        sa.Column('model_reliability', sa.String(length=30), nullable=False, server_default='HIGH'),
        sa.Column('is_active', sa.Boolean(), nullable=False, server_default='true'),
        sa.Column('created_at', sa.DateTime(timezone=True), nullable=True),
        sa.Column('updated_at', sa.DateTime(timezone=True), nullable=True),
        sa.ForeignKeyConstraint(['organization_id'], ['organizations.id'], ondelete='CASCADE'),
        sa.ForeignKeyConstraint(['unit_id'], ['organization_units.id'], ondelete='SET NULL'),
        sa.PrimaryKeyConstraint('id')
    )
    op.create_index('idx_forecast_org_period', 'emissions_forecasts', ['organization_id', 'forecast_period'])
    op.create_index('ix_emissions_forecasts_organization_id', 'emissions_forecasts', ['organization_id'])
    op.create_index('ix_emissions_forecasts_unit_id', 'emissions_forecasts', ['unit_id'])
    op.create_index('ix_emissions_forecasts_scope', 'emissions_forecasts', ['scope'])
    op.create_index('ix_emissions_forecasts_forecast_period', 'emissions_forecasts', ['forecast_period'])

    # 2. emissions_anomalies
    op.create_table(
        'emissions_anomalies',
        sa.Column('id', sa.String(length=36), nullable=False),
        sa.Column('organization_id', sa.String(length=36), nullable=False),
        sa.Column('unit_id', sa.String(length=36), nullable=True),
        sa.Column('activity_record_id', sa.String(length=36), nullable=True),
        sa.Column('ledger_entry_id', sa.String(length=36), nullable=True),
        sa.Column('scope', sa.String(length=30), nullable=False),
        sa.Column('category', sa.String(length=80), nullable=True),
        sa.Column('reporting_period', sa.String(length=20), nullable=False),
        sa.Column('observed_value', sa.Float(), nullable=False),
        sa.Column('expected_baseline', sa.Float(), nullable=False),
        sa.Column('deviation_percentage', sa.Float(), nullable=False),
        sa.Column('detection_method', sa.String(length=50), nullable=False),
        sa.Column('severity', sa.String(length=20), nullable=False),
        sa.Column('metric_name', sa.String(length=100), nullable=False, server_default='emissions_tco2e'),
        sa.Column('explanation', sa.Text(), nullable=False),
        sa.Column('status', sa.String(length=30), nullable=False, server_default='DETECTED'),
        sa.Column('metadata_json', sa.JSON(), nullable=True),
        sa.Column('created_at', sa.DateTime(timezone=True), nullable=True),
        sa.Column('updated_at', sa.DateTime(timezone=True), nullable=True),
        sa.ForeignKeyConstraint(['organization_id'], ['organizations.id'], ondelete='CASCADE'),
        sa.ForeignKeyConstraint(['unit_id'], ['organization_units.id'], ondelete='SET NULL'),
        sa.ForeignKeyConstraint(['activity_record_id'], ['activity_records.id'], ondelete='SET NULL'),
        sa.ForeignKeyConstraint(['ledger_entry_id'], ['emissions_ledger.id'], ondelete='SET NULL'),
        sa.PrimaryKeyConstraint('id')
    )
    op.create_index('idx_anomaly_org_period', 'emissions_anomalies', ['organization_id', 'reporting_period'])
    op.create_index('ix_emissions_anomalies_organization_id', 'emissions_anomalies', ['organization_id'])
    op.create_index('ix_emissions_anomalies_unit_id', 'emissions_anomalies', ['unit_id'])
    op.create_index('ix_emissions_anomalies_scope', 'emissions_anomalies', ['scope'])
    op.create_index('ix_emissions_anomalies_reporting_period', 'emissions_anomalies', ['reporting_period'])

    # 3. reduction_recommendations
    op.create_table(
        'reduction_recommendations',
        sa.Column('id', sa.String(length=36), nullable=False),
        sa.Column('organization_id', sa.String(length=36), nullable=False),
        sa.Column('unit_id', sa.String(length=36), nullable=True),
        sa.Column('scope', sa.String(length=30), nullable=False),
        sa.Column('category', sa.String(length=80), nullable=True),
        sa.Column('opportunity_type', sa.String(length=60), nullable=False),
        sa.Column('title', sa.String(length=200), nullable=False),
        sa.Column('description', sa.Text(), nullable=False),
        sa.Column('interventions', sa.JSON(), nullable=True),
        sa.Column('estimated_reduction_tco2e', sa.Float(), nullable=False),
        sa.Column('reduction_percentage', sa.Float(), nullable=False),
        sa.Column('calculation_basis', sa.Text(), nullable=False),
        sa.Column('assumptions', sa.Text(), nullable=False),
        sa.Column('implementation_complexity', sa.String(length=20), nullable=False, server_default='MEDIUM'),
        sa.Column('priority', sa.String(length=20), nullable=False, server_default='MEDIUM'),
        sa.Column('is_ai_generated', sa.Boolean(), nullable=False, server_default='false'),
        sa.Column('ai_explanation', sa.Text(), nullable=True),
        sa.Column('supporting_ledger_ids', sa.JSON(), nullable=True),
        sa.Column('supporting_activity_ids', sa.JSON(), nullable=True),
        sa.Column('status', sa.String(length=30), nullable=False, server_default='PROPOSED'),
        sa.Column('created_at', sa.DateTime(timezone=True), nullable=True),
        sa.Column('updated_at', sa.DateTime(timezone=True), nullable=True),
        sa.ForeignKeyConstraint(['organization_id'], ['organizations.id'], ondelete='CASCADE'),
        sa.ForeignKeyConstraint(['unit_id'], ['organization_units.id'], ondelete='SET NULL'),
        sa.PrimaryKeyConstraint('id')
    )
    op.create_index('idx_recommendation_org_scope', 'reduction_recommendations', ['organization_id', 'scope'])
    op.create_index('ix_reduction_recommendations_organization_id', 'reduction_recommendations', ['organization_id'])
    op.create_index('ix_reduction_recommendations_unit_id', 'reduction_recommendations', ['unit_id'])
    op.create_index('ix_reduction_recommendations_scope', 'reduction_recommendations', ['scope'])


def downgrade() -> None:
    """Drop reduction_recommendations, emissions_anomalies, and emissions_forecasts tables."""
    op.drop_table('reduction_recommendations')
    op.drop_table('emissions_anomalies')
    op.drop_table('emissions_forecasts')
