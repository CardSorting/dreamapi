defmodule Dreamapi.Models.Download do
  use Ecto.Schema
  import Ecto.Changeset

  schema "downloads" do
    field :user_identifier, :string
    field :user_agent, :string
    field :ip_address, :string
    field :country, :string
    field :download_type, :string
    field :file_size, :integer
    field :download_speed, :integer
    field :download_duration, :integer
    field :is_complete, :boolean, default: true
    field :error_message, :string
    field :referrer, :string

    belongs_to :model, Dreamapi.Models.Model
    belongs_to :model_version, Dreamapi.Models.ModelVersion
    belongs_to :model_file, Dreamapi.Models.ModelFile

    timestamps(type: :utc_datetime)
  end

  @doc false
  def changeset(download, attrs) do
    download
    |> cast(attrs, [
      :user_identifier, :user_agent, :ip_address, :country, :download_type,
      :file_size, :download_speed, :download_duration, :is_complete,
      :error_message, :referrer, :model_id, :model_version_id, :model_file_id
    ])
    |> validate_required([:download_type, :model_id])
    |> validate_inclusion(:download_type, ["model", "config", "example", "all", "single_file"])
    |> validate_number(:file_size, greater_than_or_equal_to: 0)
    |> validate_number(:download_speed, greater_than_or_equal_to: 0)
    |> validate_number(:download_duration, greater_than_or_equal_to: 0)
    |> foreign_key_constraint(:model_id)
    |> foreign_key_constraint(:model_version_id)
    |> foreign_key_constraint(:model_file_id)
  end

  @doc """
  Format download speed in human readable format.
  """
  def format_download_speed(speed) when is_integer(speed) do
    cond do
      speed >= 1_000_000 -> "#{Float.round(speed / 1_000_000, 1)} MB/s"
      speed >= 1_000 -> "#{Float.round(speed / 1_000, 1)} KB/s"
      true -> "#{speed} B/s"
    end
  end

  @doc """
  Format download duration in human readable format.
  """
  def format_download_duration(duration) when is_integer(duration) do
    cond do
      duration >= 60_000 -> "#{Float.round(duration / 60_000, 1)} min"
      duration >= 1_000 -> "#{Float.round(duration / 1_000, 1)} sec"
      true -> "#{duration} ms"
    end
  end

  @doc """
  Check if download was successful.
  """
  def successful?(%__MODULE__{is_complete: true, error_message: nil}), do: true
  def successful?(%__MODULE__{is_complete: true, error_message: ""}), do: true
  def successful?(_), do: false

  @doc """
  Get download type badge color.
  """
  def download_type_badge_color("model"), do: "blue"
  def download_type_badge_color("config"), do: "green"
  def download_type_badge_color("example"), do: "yellow"
  def download_type_badge_color("all"), do: "purple"
  def download_type_badge_color("single_file"), do: "gray"
  def download_type_badge_color(_), do: "gray"
end
