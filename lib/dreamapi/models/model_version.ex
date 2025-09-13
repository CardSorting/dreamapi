defmodule Dreamapi.Models.ModelVersion do
  use Ecto.Schema
  import Ecto.Changeset

  schema "model_versions" do
    field :version, :string
    field :description, :string
    field :changelog, :string
    field :is_stable, :boolean, default: true
    field :is_latest, :boolean, default: false
    field :download_count, :integer, default: 0
    field :release_date, :utc_datetime
    field :compatibility_info, :map, default: %{}
    field :model_size, :integer
    field :is_active, :boolean, default: true
    field :created_by, :string

    belongs_to :model, Dreamapi.Models.Model

    has_many :model_files, Dreamapi.Models.ModelFile
    has_many :downloads, Dreamapi.Models.Download

    timestamps(type: :utc_datetime)
  end

  @doc false
  def changeset(model_version, attrs) do
    model_version
    |> cast(attrs, [
      :version, :description, :changelog, :is_stable, :is_latest, 
      :download_count, :release_date, :compatibility_info, :model_size,
      :is_active, :created_by, :model_id
    ])
    |> validate_required([:version, :model_id])
    |> validate_length(:version, min: 1, max: 50)
    |> validate_length(:description, max: 1000)
    |> validate_length(:changelog, max: 5000)
    |> validate_number(:download_count, greater_than_or_equal_to: 0)
    |> validate_number(:model_size, greater_than_or_equal_to: 0)
    |> unique_constraint([:model_id, :version])
    |> foreign_key_constraint(:model_id)
  end

  @doc """
  Format model size in human readable format.
  """
  def format_model_size(nil), do: "N/A"
  def format_model_size(size) when is_integer(size) do
    cond do
      size >= 1_000_000_000 -> "#{Float.round(size / 1_000_000_000, 1)} GB"
      size >= 1_000_000 -> "#{Float.round(size / 1_000_000, 1)} MB"
      size >= 1_000 -> "#{Float.round(size / 1_000, 1)} KB"
      true -> "#{size} B"
    end
  end

  @doc """
  Check if this is a stable release.
  """
  def stable?(%__MODULE__{is_stable: true}), do: true
  def stable?(_), do: false

  @doc """
  Check if this is the latest version.
  """
  def latest?(%__MODULE__{is_latest: true}), do: true
  def latest?(_), do: false

  @doc """
  Get version badge color based on stability.
  """
  def version_badge_color(%__MODULE__{is_stable: true}), do: "green"
  def version_badge_color(%__MODULE__{version: version}) when is_binary(version) do
    cond do
      String.contains?(version, "beta") -> "yellow"
      String.contains?(version, "alpha") -> "red"
      String.contains?(version, "rc") -> "blue"
      true -> "gray"
    end
  end
  def version_badge_color(_), do: "gray"

  @doc """
  Get compatibility requirements as a list.
  """
  def compatibility_requirements(%__MODULE__{compatibility_info: info}) when is_map(info) do
    info
    |> Map.get("requirements", [])
    |> List.wrap()
  end
  def compatibility_requirements(_), do: []
end
