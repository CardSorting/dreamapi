defmodule Dreamapi.Repo.Migrations.CreateProviders do
  use Ecto.Migration

  def change do
    create table(:providers) do
      add :name, :string, null: false
      add :description, :text
      add :website_url, :string
      add :api_documentation_url, :string
      add :logo_url, :string
      add :is_active, :boolean, default: true, null: false
      add :sort_order, :integer, default: 0, null: false

      timestamps(type: :utc_datetime)
    end

    create unique_index(:providers, [:name])
    create index(:providers, [:is_active])
    create index(:providers, [:sort_order])
  end
end
