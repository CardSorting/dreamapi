defmodule Dreamapi.Models.Model do
  use Ecto.Schema
  import Ecto.Changeset

  schema "models" do
    field :external_id, :string  # The ID used in the API (e.g., "dalle-3")
    field :name, :string
    field :slug, :string  # URL-friendly identifier (e.g., "dall-e-3")
    field :kind, :string  # "Text-to-Image", "Image-to-Image", etc.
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

    belongs_to :provider, Dreamapi.Models.Provider

    has_many :model_usages, Dreamapi.Models.ModelUsage
    has_many :user_likes, Dreamapi.Models.UserLike
    has_many :user_bookmarks, Dreamapi.Models.UserBookmark
    has_many :user_ratings, Dreamapi.Models.UserRating

    timestamps(type: :utc_datetime)
  end

  @doc false
  def changeset(model, attrs) do
    model
    |> cast(attrs, [
      :external_id, :name, :slug, :kind, :notes, :usage_count, :likes, :bookmarks, 
      :rating, :last_used, :is_active, :sort_order, :weekly_usage, :monthly_usage,
      :usage_trend, :avg_daily_usage, :peak_usage_hour, :user_retention, :provider_id
    ])
    |> validate_required([:external_id, :name, :provider_id])
    |> validate_length(:external_id, min: 1, max: 50)
    |> validate_length(:name, min: 1, max: 100)
    |> validate_length(:slug, min: 1, max: 100)
    |> validate_length(:kind, min: 1, max: 50)
    |> validate_length(:notes, max: 500)
    |> validate_inclusion(:usage_trend, ["rising", "falling", "stable"])
    |> validate_number(:usage_count, greater_than_or_equal_to: 0)
    |> validate_number(:likes, greater_than_or_equal_to: 0)
    |> validate_number(:bookmarks, greater_than_or_equal_to: 0)
    |> validate_number(:rating, greater_than_or_equal_to: 0.0, less_than_or_equal_to: 5.0)
    |> validate_number(:weekly_usage, greater_than_or_equal_to: 0)
    |> validate_number(:monthly_usage, greater_than_or_equal_to: 0)
    |> validate_number(:avg_daily_usage, greater_than_or_equal_to: 0)
    |> validate_number(:peak_usage_hour, greater_than_or_equal_to: 0, less_than: 24)
    |> validate_number(:user_retention, greater_than_or_equal_to: 0.0, less_than_or_equal_to: 1.0)
    |> unique_constraint(:external_id)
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
end
