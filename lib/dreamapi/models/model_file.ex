defmodule Dreamapi.Models.ModelFile do
  use Ecto.Schema
  import Ecto.Changeset

  schema "model_files" do
    field :filename, :string
    field :original_filename, :string
    field :file_path, :string
    field :file_size, :integer
    field :mime_type, :string
    field :checksum, :string
    field :file_type, :string
    field :is_primary, :boolean, default: false
    field :download_count, :integer, default: 0
    field :is_active, :boolean, default: true
    field :uploaded_by, :string
    field :metadata, :map, default: %{}

    belongs_to :model, Dreamapi.Models.Model
    belongs_to :model_version, Dreamapi.Models.ModelVersion

    has_many :downloads, Dreamapi.Models.Download

    timestamps(type: :utc_datetime)
  end

  @doc false
  def changeset(model_file, attrs) do
    model_file
    |> cast(attrs, [
      :filename, :original_filename, :file_path, :file_size, :mime_type, 
      :checksum, :file_type, :is_primary, :download_count, :is_active,
      :uploaded_by, :metadata, :model_id, :model_version_id
    ])
    |> validate_required([
      :filename, :original_filename, :file_path, :file_size, :mime_type,
      :checksum, :file_type, :model_id, :model_version_id
    ])
    |> validate_length(:filename, min: 1, max: 255)
    |> validate_length(:original_filename, min: 1, max: 255)
    |> validate_inclusion(:file_type, ["model", "config", "readme", "example", "weights", "tokenizer", "vocab"])
    |> validate_number(:file_size, greater_than: 0)
    |> validate_number(:download_count, greater_than_or_equal_to: 0)
    |> unique_constraint(:filename)
    |> foreign_key_constraint(:model_id)
    |> foreign_key_constraint(:model_version_id)
  end

  @doc """
  Get the file extension from the filename.
  """
  def file_extension(filename) when is_binary(filename) do
    filename
    |> String.split(".")
    |> List.last()
    |> String.downcase()
  end

  @doc """
  Format file size in human readable format.
  """
  def format_file_size(nil), do: "N/A"
  def format_file_size(size) when is_integer(size) do
    cond do
      size >= 1_000_000_000 -> "#{Float.round(size / 1_000_000_000, 1)} GB"
      size >= 1_000_000 -> "#{Float.round(size / 1_000_000, 1)} MB"
      size >= 1_000 -> "#{Float.round(size / 1_000, 1)} KB"
      true -> "#{size} B"
    end
  end

  @doc """
  Check if file is a model file (weights, safetensors, etc.)
  """
  def is_model_file?(%__MODULE__{file_type: "model"}), do: true
  def is_model_file?(%__MODULE__{file_type: "weights"}), do: true
  def is_model_file?(_), do: false

  @doc """
  Get download URL for the file.
  """
  def download_url(%__MODULE__{filename: filename}) do
    "/api/models/download/#{filename}"
  end
end
