defmodule Dreamapi.Repo.Migrations.CreateModelFiles do
  use Ecto.Migration

  def change do
    create table(:model_files) do
      add :filename, :string, null: false
      add :original_filename, :string, null: false
      add :file_path, :string, null: false
      add :file_size, :bigint, null: false
      add :mime_type, :string, null: false
      add :checksum, :string, null: false
      add :file_type, :string, null: false # "model", "config", "readme", "example", "weights"
      add :is_primary, :boolean, default: false, null: false
      add :download_count, :integer, default: 0, null: false
      add :is_active, :boolean, default: true, null: false
      add :uploaded_by, :string # User identifier
      add :metadata, :map, default: %{} # Additional file metadata
      
      add :model_id, references(:models, on_delete: :delete_all), null: false
      add :model_version_id, references(:model_versions, on_delete: :delete_all), null: false

      timestamps(type: :utc_datetime)
    end

    create unique_index(:model_files, [:filename])
    create index(:model_files, [:model_id])
    create index(:model_files, [:model_version_id])
    create index(:model_files, [:file_type])
    create index(:model_files, [:is_primary])
    create index(:model_files, [:is_active])
    create index(:model_files, [:download_count])
    create index(:model_files, [:checksum])
  end
end