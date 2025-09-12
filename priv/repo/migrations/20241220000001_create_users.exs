defmodule Dreamapi.Repo.Migrations.CreateUsers do
  use Ecto.Migration

  def change do
    create table(:users) do
      add :email, :string, null: false
      add :name, :string, null: false
      add :age, :integer

      timestamps(type: :utc_datetime)
    end

    create unique_index(:users, [:email])
  end
end
