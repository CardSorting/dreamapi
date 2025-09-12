defmodule Dreamapi.Models.Provider do
  use Ecto.Schema
  import Ecto.Changeset

  schema "providers" do
    field :name, :string
    field :description, :string
    field :website_url, :string
    field :api_documentation_url, :string
    field :logo_url, :string
    field :is_active, :boolean, default: true
    field :sort_order, :integer, default: 0

    has_many :models, Dreamapi.Models.Model

    timestamps(type: :utc_datetime)
  end

  @doc false
  def changeset(provider, attrs) do
    provider
    |> cast(attrs, [:name, :description, :website_url, :api_documentation_url, :logo_url, :is_active, :sort_order])
    |> validate_required([:name])
    |> validate_length(:name, min: 1, max: 100)
    |> validate_length(:description, max: 500)
    |> validate_format(:website_url, ~r/^https?:\/\/.+/, message: "must be a valid URL")
    |> validate_format(:api_documentation_url, ~r/^https?:\/\/.+/, message: "must be a valid URL")
    |> validate_format(:logo_url, ~r/^https?:\/\/.+/, message: "must be a valid URL")
    |> unique_constraint(:name)
  end
end
