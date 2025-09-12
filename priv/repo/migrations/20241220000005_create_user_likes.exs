defmodule Dreamapi.Repo.Migrations.CreateUserLikes do
  use Ecto.Migration

  def change do
    create table(:user_likes) do
      add :user_id, references(:users, on_delete: :delete_all), null: false
      add :model_id, references(:models, on_delete: :delete_all), null: false

      timestamps(type: :utc_datetime)
    end

    create unique_index(:user_likes, [:user_id, :model_id], name: :user_likes_user_model_unique_index)
    create index(:user_likes, [:user_id])
    create index(:user_likes, [:model_id])
  end
end
