"""phase5_decarbonization_strategy

Revision ID: e5f6a7b8c9d0
Revises: d4e5f6a7b8c9
Create Date: 2026-11-04 14:00:00.000000

"""
from typing import Sequence, Union
from alembic import op
import sqlalchemy as sa


# revision identifiers, used by Alembic.
revision: str = 'e5f6a7b8c9d0'
down_revision: Union[str, Sequence[str], None] = 'd4e5f6a7b8c9'
branch_labels: Union[str, Sequence[str], None] = None
depends_on: Union[str, Sequence[str], None] = None


def upgrade() -> None:
    """Create reduction_targets, target_milestones, decarbonization_scenarios, scenario_interventions, scenario_versions tables."""
    # 1. reduction_targets
    op.create_table(
        'reduction_targets',
        sa.Column('id', sa.String(length=36), nullable=False),
        sa.Column('organization_id', sa.String(length=36), nullable=False),
        sa.Column('unit_id', sa.String(length=36), nullable=True),
        sa.Column('name', sa.String(length=255), nullable=False),
        sa.Column('description', sa.Text(), nullable=True),
        sa.Column('scope', sa.String(length=30), nullable=True),
        sa.Column('category', sa.String(length=100), nullable=True),
        sa.Column('target_type', sa.String(length=30), nullable=False, server_default='ABSOLUTE'),
        sa.Column('intensity_metric', sa.String(length=50), nullable=True),
        sa.Column('intensity_unit', sa.String(length=50), nullable=True),
        sa.Column('baseline_year', sa.Integer(), nullable=False),
        sa.Column('baseline_period', sa.String(length=20), nullable=True),
        sa.Column('baseline_value', sa.Float(), nullable=False),
        sa.Column('target_year', sa.Integer(), nullable=False),
        sa.Column('target_period', sa.String(length=20), nullable=True),
        sa.Column('target_reduction_percentage', sa.Float(), nullable=False),
        sa.Column('target_value', sa.Float(), nullable=False),
        sa.Column('pathway_type', sa.String(length=30), nullable=False, server_default='LINEAR'),
        sa.Column('status', sa.String(length=30), nullable=False, server_default='ACTIVE'),
        sa.Column('scope2_method', sa.String(length=30), nullable=False, server_default='LOCATION_BASED'),
        sa.Column('metadata_json', sa.JSON(), nullable=True),
        sa.Column('created_by_user_id', sa.String(length=36), nullable=True),
        sa.Column('created_at', sa.DateTime(timezone=True), nullable=True),
        sa.Column('updated_at', sa.DateTime(timezone=True), nullable=True),
        sa.ForeignKeyConstraint(['organization_id'], ['organizations.id'], ondelete='CASCADE'),
        sa.ForeignKeyConstraint(['unit_id'], ['organization_units.id'], ondelete='SET NULL'),
        sa.ForeignKeyConstraint(['created_by_user_id'], ['users.id'], ondelete='SET NULL'),
        sa.PrimaryKeyConstraint('id')
    )
    op.create_index('idx_reduction_target_org_status', 'reduction_targets', ['organization_id', 'status'])
    op.create_index('idx_reduction_target_org_year', 'reduction_targets', ['organization_id', 'target_year'])
    op.create_index('ix_reduction_targets_organization_id', 'reduction_targets', ['organization_id'])
    op.create_index('ix_reduction_targets_unit_id', 'reduction_targets', ['unit_id'])

    # 2. target_milestones
    op.create_table(
        'target_milestones',
        sa.Column('id', sa.String(length=36), nullable=False),
        sa.Column('target_id', sa.String(length=36), nullable=False),
        sa.Column('milestone_year', sa.Integer(), nullable=False),
        sa.Column('expected_reduction_percentage', sa.Float(), nullable=False),
        sa.Column('target_emissions_tco2e', sa.Float(), nullable=False),
        sa.Column('actual_emissions_tco2e', sa.Float(), nullable=True),
        sa.Column('is_achieved', sa.Boolean(), nullable=False, server_default='false'),
        sa.Column('metadata_json', sa.JSON(), nullable=True),
        sa.Column('created_at', sa.DateTime(timezone=True), nullable=True),
        sa.Column('updated_at', sa.DateTime(timezone=True), nullable=True),
        sa.ForeignKeyConstraint(['target_id'], ['reduction_targets.id'], ondelete='CASCADE'),
        sa.PrimaryKeyConstraint('id')
    )
    op.create_index('idx_milestone_target_year', 'target_milestones', ['target_id', 'milestone_year'], unique=True)
    op.create_index('ix_target_milestones_target_id', 'target_milestones', ['target_id'])

    # 3. decarbonization_scenarios
    op.create_table(
        'decarbonization_scenarios',
        sa.Column('id', sa.String(length=36), nullable=False),
        sa.Column('organization_id', sa.String(length=36), nullable=False),
        sa.Column('unit_id', sa.String(length=36), nullable=True),
        sa.Column('name', sa.String(length=255), nullable=False),
        sa.Column('description', sa.Text(), nullable=True),
        sa.Column('baseline_year', sa.Integer(), nullable=False),
        sa.Column('target_year', sa.Integer(), nullable=False),
        sa.Column('scope2_method', sa.String(length=30), nullable=False, server_default='LOCATION_BASED'),
        sa.Column('status', sa.String(length=30), nullable=False, server_default='ACTIVE'),
        sa.Column('currency', sa.String(length=10), nullable=False, server_default='INR'),
        sa.Column('current_version', sa.Integer(), nullable=False, server_default='1'),
        sa.Column('metadata_json', sa.JSON(), nullable=True),
        sa.Column('created_by_user_id', sa.String(length=36), nullable=True),
        sa.Column('created_at', sa.DateTime(timezone=True), nullable=True),
        sa.Column('updated_at', sa.DateTime(timezone=True), nullable=True),
        sa.ForeignKeyConstraint(['organization_id'], ['organizations.id'], ondelete='CASCADE'),
        sa.ForeignKeyConstraint(['unit_id'], ['organization_units.id'], ondelete='SET NULL'),
        sa.ForeignKeyConstraint(['created_by_user_id'], ['users.id'], ondelete='SET NULL'),
        sa.PrimaryKeyConstraint('id')
    )
    op.create_index('idx_scenario_org_status', 'decarbonization_scenarios', ['organization_id', 'status'])
    op.create_index('ix_decarbonization_scenarios_organization_id', 'decarbonization_scenarios', ['organization_id'])
    op.create_index('ix_decarbonization_scenarios_unit_id', 'decarbonization_scenarios', ['unit_id'])

    # 4. scenario_interventions
    op.create_table(
        'scenario_interventions',
        sa.Column('id', sa.String(length=36), nullable=False),
        sa.Column('scenario_id', sa.String(length=36), nullable=False),
        sa.Column('organization_id', sa.String(length=36), nullable=False),
        sa.Column('unit_id', sa.String(length=36), nullable=True),
        sa.Column('name', sa.String(length=255), nullable=False),
        sa.Column('intervention_type', sa.String(length=50), nullable=False),
        sa.Column('scope', sa.String(length=30), nullable=False),
        sa.Column('category', sa.String(length=100), nullable=False),
        sa.Column('start_year', sa.Integer(), nullable=False),
        sa.Column('completion_year', sa.Integer(), nullable=False),
        sa.Column('baseline_emissions_tco2e', sa.Float(), nullable=False, server_default='0.0'),
        sa.Column('reduction_percentage', sa.Float(), nullable=False),
        sa.Column('annual_reduction_tco2e', sa.Float(), nullable=False, server_default='0.0'),
        sa.Column('cumulative_reduction_tco2e', sa.Float(), nullable=False, server_default='0.0'),
        sa.Column('capex', sa.Float(), nullable=True),
        sa.Column('annual_opex_savings', sa.Float(), nullable=True),
        sa.Column('annual_opex_cost', sa.Float(), nullable=True),
        sa.Column('carbon_price_per_tco2e', sa.Float(), nullable=True),
        sa.Column('discount_rate', sa.Float(), nullable=True),
        sa.Column('payback_period_years', sa.Float(), nullable=True),
        sa.Column('npv', sa.Float(), nullable=True),
        sa.Column('cost_per_tco2e_avoided', sa.Float(), nullable=True),
        sa.Column('is_eligible', sa.Boolean(), nullable=False, server_default='true'),
        sa.Column('eligibility_reason', sa.String(length=255), nullable=True),
        sa.Column('assumptions_json', sa.JSON(), nullable=True),
        sa.Column('created_at', sa.DateTime(timezone=True), nullable=True),
        sa.Column('updated_at', sa.DateTime(timezone=True), nullable=True),
        sa.ForeignKeyConstraint(['scenario_id'], ['decarbonization_scenarios.id'], ondelete='CASCADE'),
        sa.ForeignKeyConstraint(['organization_id'], ['organizations.id'], ondelete='CASCADE'),
        sa.ForeignKeyConstraint(['unit_id'], ['organization_units.id'], ondelete='SET NULL'),
        sa.PrimaryKeyConstraint('id')
    )
    op.create_index('idx_intervention_scenario_scope', 'scenario_interventions', ['scenario_id', 'scope'])
    op.create_index('ix_scenario_interventions_scenario_id', 'scenario_interventions', ['scenario_id'])
    op.create_index('ix_scenario_interventions_organization_id', 'scenario_interventions', ['organization_id'])

    # 5. scenario_versions
    op.create_table(
        'scenario_versions',
        sa.Column('id', sa.String(length=36), nullable=False),
        sa.Column('scenario_id', sa.String(length=36), nullable=False),
        sa.Column('version_number', sa.Integer(), nullable=False),
        sa.Column('name', sa.String(length=255), nullable=False),
        sa.Column('description', sa.Text(), nullable=True),
        sa.Column('snapshot_data', sa.JSON(), nullable=False),
        sa.Column('created_by_user_id', sa.String(length=36), nullable=True),
        sa.Column('created_at', sa.DateTime(timezone=True), nullable=True),
        sa.Column('updated_at', sa.DateTime(timezone=True), nullable=True),
        sa.ForeignKeyConstraint(['scenario_id'], ['decarbonization_scenarios.id'], ondelete='CASCADE'),
        sa.ForeignKeyConstraint(['created_by_user_id'], ['users.id'], ondelete='SET NULL'),
        sa.PrimaryKeyConstraint('id')
    )
    op.create_index('idx_scenario_version_unique', 'scenario_versions', ['scenario_id', 'version_number'], unique=True)
    op.create_index('ix_scenario_versions_scenario_id', 'scenario_versions', ['scenario_id'])


def downgrade() -> None:
    """Drop Phase 5 tables in reverse order."""
    op.drop_table('scenario_versions')
    op.drop_table('scenario_interventions')
    op.drop_table('decarbonization_scenarios')
    op.drop_table('target_milestones')
    op.drop_table('reduction_targets')

