defmodule Dreamapi.Repo.Migrations.CreateModelUsages do
  use Ecto.Migration

  def change do
    create table(:model_usages) do
      add :prompt, :text
      add :generation_time_ms, :integer
      add :success, :boolean, default: true, null: false
      add :error_message, :text
      add :user_ip, :string
      add :user_agent, :string

      add :model_id, references(:models, on_delete: :delete_all), null: false
      add :user_id, references(:users, on_delete: :delete_all)

      timestamps(type: :utc_datetime)
    end

    create index(:model_usages, [:model_id])
    create index(:model_usages, [:user_id])
    create index(:model_usages, [:success])
    create index(:model_usages, [:inserted_at])
  end
end
