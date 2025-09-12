defmodule Dreamapi.Repo.Migrations.CreateUserRatings do
  use Ecto.Migration

  def change do
    create table(:user_ratings) do
      add :rating, :decimal, precision: 2, scale: 1, null: false
      add :comment, :text

      add :user_id, references(:users, on_delete: :delete_all), null: false
      add :model_id, references(:models, on_delete: :delete_all), null: false

      timestamps(type: :utc_datetime)
    end

    create unique_index(:user_ratings, [:user_id, :model_id], name: :user_ratings_user_model_unique_index)
    create index(:user_ratings, [:user_id])
    create index(:user_ratings, [:model_id])
    create index(:user_ratings, [:rating])
  end
end
