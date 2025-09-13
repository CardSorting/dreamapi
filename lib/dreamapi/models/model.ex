defmodule Dreamapi.Models.Model do
  use Ecto.Schema
  import Ecto.Changeset

  schema "models" do
    field :name, :string
    field :slug, :string  # URL-friendly identifier (e.g., "dall-e-3")
    field :notes, :string
    field :usage_count, :integer, default: 0
    field :likes, :integer, default: 0
    field :bookmarks, :integer, default: 0
    field :rating, :decimal, default: 0.0
    field :last_used, :utc_datetime
    field :is_active, :boolean, default: true
    field :sort_order, :integer, default: 0

    # Usage metrics
    field :weekly_usage, :integer, default: 0
    field :monthly_usage, :integer, default: 0
    field :usage_trend, :string, default: "stable"  # "rising", "falling", "stable"
    field :avg_daily_usage, :integer, default: 0
    field :peak_usage_hour, :integer
    field :user_retention, :decimal, default: 0.0

    # Model hosting specific fields
    field :model_type, :string, default: "hosted" # "hosted", "external_api", "hybrid"
    field :framework, :string # "pytorch", "tensorflow", "onnx", "huggingface", etc.
    field :model_format, :string # "safetensors", "bin", "onnx", "pt", etc.
    field :total_size, :integer # Total size of all model files
    field :license, :string # "MIT", "Apache-2.0", "Commercial", etc.
    field :author, :string
    field :repository_url, :string
    field :documentation_url, :string
    field :tags, {:array, :string}, default: []
    field :category, :string # "text-to-image", "image-to-image", "text-generation", etc.
    field :difficulty_level, :string, default: "beginner" # "beginner", "intermediate", "advanced"
    field :hardware_requirements, :map, default: %{} # GPU memory, CPU requirements, etc.
    field :is_public, :boolean, default: true
    field :is_featured, :boolean, default: false
    field :uploaded_by, :string # User identifier
    field :last_updated, :utc_datetime

    belongs_to :provider, Dreamapi.Models.Provider

    has_many :model_usages, Dreamapi.Models.ModelUsage
    has_many :user_likes, Dreamapi.Models.UserLike
    has_many :user_bookmarks, Dreamapi.Models.UserBookmark
    has_many :user_ratings, Dreamapi.Models.UserRating
    has_many :model_versions, Dreamapi.Models.ModelVersion
    has_many :model_files, Dreamapi.Models.ModelFile
    has_many :downloads, Dreamapi.Models.Download

    timestamps(type: :utc_datetime)
  end

  @doc false
  def changeset(model, attrs) do
    model
    |> cast(attrs, [
      :name, :slug, :notes, :usage_count, :likes, :bookmarks, 
      :rating, :last_used, :is_active, :sort_order, :weekly_usage, :monthly_usage,
      :usage_trend, :avg_daily_usage, :peak_usage_hour, :user_retention, :provider_id,
      :model_type, :framework, :model_format, :total_size, :license, :author,
      :repository_url, :documentation_url, :tags, :category, :difficulty_level,
      :hardware_requirements, :is_public, :is_featured, :uploaded_by, :last_updated
    ])
    |> validate_required([:name, :provider_id])
    |> validate_length(:name, min: 1, max: 100)
    |> validate_length(:slug, min: 1, max: 100)
    |> validate_length(:notes, max: 500)
    |> validate_length(:author, max: 100)
    |> validate_length(:license, max: 50)
    |> validate_length(:framework, max: 50)
    |> validate_length(:model_format, max: 50)
    |> validate_length(:category, max: 50)
    |> validate_inclusion(:usage_trend, ["rising", "falling", "stable"])
    |> validate_inclusion(:model_type, ["hosted", "external_api", "hybrid"])
    |> validate_inclusion(:difficulty_level, ["beginner", "intermediate", "advanced"])
    |> validate_number(:usage_count, greater_than_or_equal_to: 0)
    |> validate_number(:likes, greater_than_or_equal_to: 0)
    |> validate_number(:bookmarks, greater_than_or_equal_to: 0)
    |> validate_number(:rating, greater_than_or_equal_to: 0.0, less_than_or_equal_to: 5.0)
    |> validate_number(:weekly_usage, greater_than_or_equal_to: 0)
    |> validate_number(:monthly_usage, greater_than_or_equal_to: 0)
    |> validate_number(:avg_daily_usage, greater_than_or_equal_to: 0)
    |> validate_number(:peak_usage_hour, greater_than_or_equal_to: 0, less_than: 24)
    |> validate_number(:user_retention, greater_than_or_equal_to: 0.0, less_than_or_equal_to: 1.0)
    |> validate_number(:total_size, greater_than_or_equal_to: 0)
    |> validate_format(:repository_url, ~r/^https?:\/\/.+/, message: "must be a valid URL")
    |> validate_format(:documentation_url, ~r/^https?:\/\/.+/, message: "must be a valid URL")
    |> unique_constraint(:slug)
    |> foreign_key_constraint(:provider_id)
  end

  @doc """
  Generate a URL-friendly slug from a model name.
  """
  def generate_slug(name) when is_binary(name) do
    name
    |> String.downcase()
    |> String.replace(~r/[^a-z0-9\s-]/, "")
    |> String.replace(~r/\s+/, "-")
    |> String.replace(~r/-+/, "-")
    |> String.trim("-")
  end

  @doc """
  Calculate a composite ranking score for a model based on usage metrics.
  Higher score means better ranking.
  """
  def calculate_ranking_score(model) do
    # Usage-focused scoring system
    total_usage_score = (model.usage_count || 0) * 0.4
    weekly_usage_score = (model.weekly_usage || 0) * 0.3
    retention_score = Decimal.to_float(model.user_retention || Decimal.new("0.0")) * 1000 * 0.2
    engagement_score = ((model.likes || 0) + (model.bookmarks || 0)) * 0.1
    
    # Trend bonus/penalty
    trend_multiplier = case model.usage_trend do
      "rising" -> 1.1
      "falling" -> 0.9
      "stable" -> 1.0
      _ -> 1.0
    end
    
    (total_usage_score + weekly_usage_score + retention_score + engagement_score) * trend_multiplier
  end

  @doc """
  Format total model size in human readable format.
  """
  def format_total_size(nil), do: "N/A"
  def format_total_size(size) when is_integer(size) do
    cond do
      size >= 1_000_000_000 -> "#{Float.round(size / 1_000_000_000, 1)} GB"
      size >= 1_000_000 -> "#{Float.round(size / 1_000_000, 1)} MB"
      size >= 1_000 -> "#{Float.round(size / 1_000, 1)} KB"
      true -> "#{size} B"
    end
  end

  @doc """
  Check if model is hosted (has files).
  """
  def hosted?(%__MODULE__{model_type: "hosted"}), do: true
  def hosted?(_), do: false

  @doc """
  Get difficulty level badge color.
  """
  def difficulty_badge_color("beginner"), do: "green"
  def difficulty_badge_color("intermediate"), do: "yellow"
  def difficulty_badge_color("advanced"), do: "red"
  def difficulty_badge_color(_), do: "gray"

  @doc """
  Get license badge color.
  """
  def license_badge_color("MIT"), do: "green"
  def license_badge_color("Apache-2.0"), do: "blue"
  def license_badge_color("Commercial"), do: "red"
  def license_badge_color(_), do: "gray"

  @doc """
  Get framework icon.
  """
  def framework_icon("pytorch"), do: "🔥"
  def framework_icon("tensorflow"), do: "🧠"
  def framework_icon("onnx"), do: "⚡"
  def framework_icon("huggingface"), do: "🤗"
  def framework_icon(_), do: "🤖"

  @doc """
  Get category icon.
  """
  def category_icon("text-to-image"), do: "🎨"
  def category_icon("image-to-image"), do: "🖼️"
  def category_icon("text-generation"), do: "📝"
  def category_icon("image-classification"), do: "🔍"
  def category_icon("object-detection"), do: "🎯"
  def category_icon(_), do: "🤖"
end
