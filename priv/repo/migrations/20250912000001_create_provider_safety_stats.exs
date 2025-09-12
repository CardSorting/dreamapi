defmodule Dreamapi.Repo.Migrations.CreateProviderSafetyStats do
  use Ecto.Migration

  def change do
    create table(:provider_safety_stats) do
      add :provider_id, references(:providers, on_delete: :restrict), null: false
      add :window_days, :integer, null: false, default: 30
      add :total_requests, :integer, null: false, default: 0
      add :successful_requests, :integer, null: false, default: 0
      add :failed_requests, :integer, null: false, default: 0
      add :success_rate, :decimal, precision: 4, scale: 3, null: false, default: 0
      add :avg_generation_time_ms, :integer, null: false, default: 0
      add :last_incident_at, :utc_datetime
      add :calculated_at, :utc_datetime, null: false
      timestamps(type: :utc_datetime)
    end

    create index(:provider_safety_stats, [:provider_id])
    create unique_index(:provider_safety_stats, [:provider_id, :window_days])
  end
end


