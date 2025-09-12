defmodule Dreamapi.Repo.Migrations.CreateUserBookmarks do
  use Ecto.Migration

  def change do
    create table(:user_bookmarks) do
      add :user_id, references(:users, on_delete: :delete_all), null: false
      add :model_id, references(:models, on_delete: :delete_all), null: false

      timestamps(type: :utc_datetime)
    end

    create unique_index(:user_bookmarks, [:user_id, :model_id], name: :user_bookmarks_user_model_unique_index)
    create index(:user_bookmarks, [:user_id])
    create index(:user_bookmarks, [:model_id])
  end
end
