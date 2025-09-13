defmodule Dreamapi.Repo.Migrations.CreateDownloads do
  use Ecto.Migration

  def change do
    create table(:downloads) do
      add :user_identifier, :string # IP address, user ID, or session ID
      add :user_agent, :text
      add :ip_address, :string
      add :country, :string
      add :download_type, :string, null: false # "model", "config", "example", "all"
      add :file_size, :bigint
      add :download_speed, :integer # bytes per second
      add :download_duration, :integer # milliseconds
      add :is_complete, :boolean, default: true, null: false
      add :error_message, :text
      add :referrer, :string
      
      add :model_id, references(:models, on_delete: :delete_all), null: false
      add :model_version_id, references(:model_versions, on_delete: :delete_all)
      add :model_file_id, references(:model_files, on_delete: :delete_all)

      timestamps(type: :utc_datetime)
    end

    create index(:downloads, [:model_id])
    create index(:downloads, [:model_version_id])
    create index(:downloads, [:model_file_id])
    create index(:downloads, [:user_identifier])
    create index(:downloads, [:ip_address])
    create index(:downloads, [:country])
    create index(:downloads, [:download_type])
    create index(:downloads, [:is_complete])
    create index(:downloads, [:inserted_at])
  end
end