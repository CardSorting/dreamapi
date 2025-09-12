defmodule Dreamapi.Repo.Migrations.AddSlugToModels do
  use Ecto.Migration

  def change do
    alter table(:models) do
      add :slug, :string
    end

    create unique_index(:models, [:slug])
  end
end
