defmodule Dreamapi.Repo.Migrations.CreateModels do
  use Ecto.Migration

  def change do
    create table(:models) do
      add :external_id, :string, null: false
      add :name, :string, null: false
      add :kind, :string, null: false
      add :notes, :text
      add :usage_count, :integer, default: 0, null: false
      add :likes, :integer, default: 0, null: false
      add :bookmarks, :integer, default: 0, null: false
      add :rating, :decimal, precision: 3, scale: 2, default: 0.0, null: false
      add :last_used, :utc_datetime
      add :is_active, :boolean, default: true, null: false
      add :sort_order, :integer, default: 0, null: false

      # Usage metrics
      add :weekly_usage, :integer, default: 0, null: false
      add :monthly_usage, :integer, default: 0, null: false
      add :usage_trend, :string, default: "stable", null: false
      add :avg_daily_usage, :integer, default: 0, null: false
      add :peak_usage_hour, :integer
      add :user_retention, :decimal, precision: 3, scale: 2, default: 0.0, null: false

      add :provider_id, references(:providers, on_delete: :restrict), null: false

      timestamps(type: :utc_datetime)
    end

    create unique_index(:models, [:external_id])
    create index(:models, [:provider_id])
    create index(:models, [:is_active])
    create index(:models, [:sort_order])
    create index(:models, [:usage_count])
    create index(:models, [:rating])
    create index(:models, [:usage_trend])
    create index(:models, [:last_used])
  end
end
