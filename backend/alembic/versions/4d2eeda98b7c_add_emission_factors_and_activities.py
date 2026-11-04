"""add_emission_factors_and_activities

Revision ID: 4d2eeda98b7c
Revises: f30f99ed1590
Create Date: 2026-09-27 19:02:02.362132

"""
from typing import Sequence, Union

from alembic import op
import sqlalchemy as sa


# revision identifiers, used by Alembic.
revision: str = '4d2eeda98b7c'
down_revision: Union[str, Sequence[str], None] = 'f30f99ed1590'
branch_labels: Union[str, Sequence[str], None] = None
depends_on: Union[str, Sequence[str], None] = None


def upgrade() -> None:
    """Upgrade schema to include emission_factors, personal_activities, and recommendation_logs."""
    op.create_table(
        'emission_factors',
        sa.Column('category', sa.String(length=50), nullable=False),
        sa.Column('activity_type', sa.String(length=50), nullable=False),
        sa.Column('unit', sa.String(length=20), nullable=False),
        sa.Column('factor', sa.Float(), nullable=False),
        sa.Column('factor_unit', sa.String(length=50), nullable=False),
        sa.Column('source', sa.String(length=100), nullable=False),
        sa.Column('region', sa.String(length=50), nullable=False, server_default='GLOBAL'),
        sa.Column('valid_from', sa.DateTime(timezone=True), nullable=False),
        sa.Column('valid_to', sa.DateTime(timezone=True), nullable=True),
        sa.Column('id', sa.String(length=36), nullable=False),
        sa.Column('created_at', sa.DateTime(timezone=True), nullable=False),
        sa.Column('updated_at', sa.DateTime(timezone=True), nullable=False),
        sa.PrimaryKeyConstraint('id'),
    )
    op.create_index(op.f('ix_emission_factors_id'), 'emission_factors', ['id'], unique=False)
    op.create_index(op.f('ix_emission_factors_category'), 'emission_factors', ['category'], unique=False)
    op.create_index(op.f('ix_emission_factors_activity_type'), 'emission_factors', ['activity_type'], unique=False)

    op.create_table(
        'personal_activities',
        sa.Column('user_id', sa.String(length=36), nullable=False),
        sa.Column('activity_date', sa.Date(), nullable=False),
        sa.Column('category', sa.String(length=50), nullable=False),
        sa.Column('activity_type', sa.String(length=50), nullable=False),
        sa.Column('amount', sa.Float(), nullable=False),
        sa.Column('unit', sa.String(length=20), nullable=False),
        sa.Column('emission_factor_id', sa.String(length=36), nullable=True),
        sa.Column('calculated_emissions_kg', sa.Float(), nullable=False),
        sa.Column('activity_metadata', sa.JSON(), nullable=True),
        sa.Column('id', sa.String(length=36), nullable=False),
        sa.Column('created_at', sa.DateTime(timezone=True), nullable=False),
        sa.Column('updated_at', sa.DateTime(timezone=True), nullable=False),
        sa.ForeignKeyConstraint(['emission_factor_id'], ['emission_factors.id'], ondelete='SET NULL'),
        sa.ForeignKeyConstraint(['user_id'], ['users.id'], ondelete='CASCADE'),
        sa.PrimaryKeyConstraint('id'),
    )
    op.create_index(op.f('ix_personal_activities_id'), 'personal_activities', ['id'], unique=False)
    op.create_index(op.f('ix_personal_activities_user_id'), 'personal_activities', ['user_id'], unique=False)
    op.create_index(op.f('ix_personal_activities_activity_date'), 'personal_activities', ['activity_date'], unique=False)
    op.create_index('ix_personal_activities_user_date', 'personal_activities', ['user_id', 'activity_date'], unique=False)

    op.create_table(
        'recommendation_logs',
        sa.Column('user_id', sa.String(length=36), nullable=False),
        sa.Column('recommendation_key', sa.String(length=120), nullable=False),
        sa.Column('recommendation_title', sa.String(length=255), nullable=False),
        sa.Column('category', sa.String(length=80), nullable=True),
        sa.Column('estimated_saving_kg_co2e', sa.Float(), nullable=True),
        sa.Column('status', sa.Enum('APPLIED', 'COMPLETED', 'DISMISSED', name='recommendationstatus'), nullable=False, server_default='APPLIED'),
        sa.Column('applied_at', sa.DateTime(timezone=True), nullable=False),
        sa.Column('notes', sa.Text(), nullable=True),
        sa.Column('id', sa.String(length=36), nullable=False),
        sa.Column('created_at', sa.DateTime(timezone=True), nullable=False),
        sa.Column('updated_at', sa.DateTime(timezone=True), nullable=False),
        sa.ForeignKeyConstraint(['user_id'], ['users.id'], ondelete='CASCADE'),
        sa.PrimaryKeyConstraint('id'),
    )
    op.create_index(op.f('ix_recommendation_logs_id'), 'recommendation_logs', ['id'], unique=False)
    op.create_index('ix_rec_logs_user_id', 'recommendation_logs', ['user_id'], unique=False)
    op.create_index('ix_rec_logs_status', 'recommendation_logs', ['status'], unique=False)
    op.create_index('ix_rec_logs_user_key', 'recommendation_logs', ['user_id', 'recommendation_key'], unique=False)


def downgrade() -> None:
    """Downgrade schema."""
    op.drop_table('recommendation_logs')
    op.drop_table('personal_activities')
    op.drop_table('emission_factors')
