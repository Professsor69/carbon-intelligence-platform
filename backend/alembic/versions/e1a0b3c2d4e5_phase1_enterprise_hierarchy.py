"""phase1_enterprise_hierarchy

Revision ID: e1a0b3c2d4e5
Revises: 4d2eeda98b7c
Create Date: 2026-10-31 01:10:00.000000

"""
from typing import Sequence, Union
from alembic import op
import sqlalchemy as sa


# revision identifiers, used by Alembic.
revision: str = 'e1a0b3c2d4e5'
down_revision: Union[str, Sequence[str], None] = '4d2eeda98b7c'
branch_labels: Union[str, Sequence[str], None] = None
depends_on: Union[str, Sequence[str], None] = None


def upgrade() -> None:
    """Upgrade schema for enterprise organization units, hierarchy, and scoped RBAC."""
    # 1. Create organization_units table
    op.create_table(
        'organization_units',
        sa.Column('organization_id', sa.String(length=36), nullable=False),
        sa.Column('parent_id', sa.String(length=36), nullable=True),
        sa.Column('name', sa.String(length=255), nullable=False),
        sa.Column('code', sa.String(length=100), nullable=True),
        sa.Column('unit_type', sa.String(length=50), nullable=False),
        sa.Column('hierarchy_level', sa.Integer(), nullable=False, default=1),
        sa.Column('country', sa.String(length=100), nullable=True),
        sa.Column('city', sa.String(length=100), nullable=True),
        sa.Column('description', sa.Text(), nullable=True),
        sa.Column('metadata_json', sa.Text(), nullable=True),
        sa.Column('id', sa.String(length=36), nullable=False),
        sa.Column('created_at', sa.DateTime(timezone=True), nullable=False),
        sa.Column('updated_at', sa.DateTime(timezone=True), nullable=False),
        sa.ForeignKeyConstraint(['organization_id'], ['organizations.id'], ondelete='CASCADE'),
        sa.ForeignKeyConstraint(['parent_id'], ['organization_units.id'], ondelete='CASCADE'),
        sa.PrimaryKeyConstraint('id')
    )
    op.create_index(op.f('ix_organization_units_id'), 'organization_units', ['id'], unique=False)
    op.create_index(op.f('ix_organization_units_organization_id'), 'organization_units', ['organization_id'], unique=False)
    op.create_index(op.f('ix_organization_units_parent_id'), 'organization_units', ['parent_id'], unique=False)
    op.create_index('ix_org_units_parent', 'organization_units', ['organization_id', 'parent_id'], unique=False)
    op.create_index('ix_org_units_org_type', 'organization_units', ['organization_id', 'unit_type'], unique=False)

    # 2. Add columns to organizations
    with op.batch_alter_table('organizations') as batch_op:
        batch_op.add_column(sa.Column('structure_type', sa.String(length=50), nullable=False, server_default='SIMPLE'))
        batch_op.add_column(sa.Column('consolidation_method', sa.String(length=50), nullable=False, server_default='OPERATIONAL_CONTROL'))
        batch_op.add_column(sa.Column('reporting_currency', sa.String(length=10), nullable=False, server_default='INR'))
        batch_op.add_column(sa.Column('reporting_year_start', sa.String(length=10), nullable=False, server_default='04-01'))

    # 3. Add columns to organization_members
    with op.batch_alter_table('organization_members') as batch_op:
        batch_op.add_column(sa.Column('scoped_unit_id', sa.String(length=36), nullable=True))
        batch_op.add_column(sa.Column('invited_by', sa.String(length=36), nullable=True))
        batch_op.create_foreign_key('fk_org_members_scoped_unit', 'organization_units', ['scoped_unit_id'], ['id'], ondelete='SET NULL')
        batch_op.create_foreign_key('fk_org_members_invited_by', 'users', ['invited_by'], ['id'], ondelete='SET NULL')
        batch_op.create_index('ix_organization_members_scoped_unit_id', ['scoped_unit_id'], unique=False)

    # 4. Create personal_initiatives table if not exists
    op.create_table(
        'personal_initiatives',
        sa.Column('user_id', sa.String(length=36), nullable=False),
        sa.Column('title', sa.String(length=255), nullable=False),
        sa.Column('description', sa.Text(), nullable=True),
        sa.Column('start_date', sa.Date(), nullable=False),
        sa.Column('category', sa.String(length=50), nullable=False, default='transportation'),
        sa.Column('recommendation_key', sa.String(length=120), nullable=True),
        sa.Column('target_reduction_percentage', sa.Float(), nullable=False, default=20.0),
        sa.Column('status', sa.String(length=30), nullable=False, default='active'),
        sa.Column('baseline_daily_kg_co2e', sa.Float(), nullable=True),
        sa.Column('post_daily_kg_co2e', sa.Float(), nullable=True),
        sa.Column('estimated_daily_saving_kg', sa.Float(), nullable=True),
        sa.Column('estimated_annual_saving_kg', sa.Float(), nullable=True),
        sa.Column('percentage_reduction', sa.Float(), nullable=True),
        sa.Column('attribution_confidence', sa.Float(), nullable=True),
        sa.Column('metadata_json', sa.JSON(), nullable=True),
        sa.Column('id', sa.String(length=36), nullable=False),
        sa.Column('created_at', sa.DateTime(timezone=True), nullable=False),
        sa.Column('updated_at', sa.DateTime(timezone=True), nullable=False),
        sa.ForeignKeyConstraint(['user_id'], ['users.id'], ondelete='CASCADE'),
        sa.PrimaryKeyConstraint('id')
    )
    op.create_index(op.f('ix_personal_initiatives_id'), 'personal_initiatives', ['id'], unique=False)
    op.create_index(op.f('ix_personal_initiatives_user_id'), 'personal_initiatives', ['user_id'], unique=False)
    op.create_index(op.f('ix_personal_initiatives_start_date'), 'personal_initiatives', ['start_date'], unique=False)
    op.create_index('ix_personal_initiatives_recommendation_key', 'personal_initiatives', ['recommendation_key'], unique=False)
    op.create_index('ix_personal_initiatives_user_date', 'personal_initiatives', ['user_id', 'start_date'], unique=False)
    op.create_index('ix_personal_initiatives_user_status', 'personal_initiatives', ['user_id', 'status'], unique=False)


def downgrade() -> None:
    """Downgrade schema."""
    op.drop_table('personal_initiatives')
    with op.batch_alter_table('organization_members') as batch_op:
        batch_op.drop_constraint('fk_org_members_invited_by', type_='foreignkey')
        batch_op.drop_constraint('fk_org_members_scoped_unit', type_='foreignkey')
        batch_op.drop_index('ix_organization_members_scoped_unit_id')
        batch_op.drop_column('invited_by')
        batch_op.drop_column('scoped_unit_id')

    with op.batch_alter_table('organizations') as batch_op:
        batch_op.drop_column('reporting_year_start')
        batch_op.drop_column('reporting_currency')
        batch_op.drop_column('consolidation_method')
        batch_op.drop_column('structure_type')

    op.drop_table('organization_units')
