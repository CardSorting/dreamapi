defmodule Dreamapi.Repo.Migrations.CreateModelVersions do
  use Ecto.Migration

  def change do
    create table(:model_versions) do
      add :version, :string, null: false # e.g., "1.0.0", "latest", "beta"
      add :description, :text
      add :changelog, :text
      add :is_stable, :boolean, default: true, null: false
      add :is_latest, :boolean, default: false, null: false
      add :download_count, :integer, default: 0, null: false
      add :release_date, :utc_datetime
      add :compatibility_info, :map, default: %{} # Framework versions, requirements, etc.
      add :model_size, :bigint # Total size of all files in this version
      add :is_active, :boolean, default: true, null: false
      add :created_by, :string # User identifier
      
      add :model_id, references(:models, on_delete: :delete_all), null: false

      timestamps(type: :utc_datetime)
    end

    create unique_index(:model_versions, [:model_id, :version])
    create index(:model_versions, [:model_id])
    create index(:model_versions, [:is_latest])
    create index(:model_versions, [:is_stable])
    create index(:model_versions, [:is_active])
    create index(:model_versions, [:download_count])
    create index(:model_versions, [:release_date])
  end
end