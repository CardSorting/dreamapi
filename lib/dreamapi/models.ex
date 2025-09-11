defmodule Dreamapi.Models do
  @moduledoc """
  Shared in-memory model catalog for placeholder UI and routing.
  """

  defmodule Model do
    @enforce_keys [:id, :name, :provider, :kind]
    defstruct [
      :id, 
      :name, 
      :provider, 
      :kind, 
      :notes,
      usage_count: 0,
      likes: 0,
      bookmarks: 0,
      rating: 0.0,
      last_used: nil,
      # Usage-based metrics only
      weekly_usage: 0,  # usage in last 7 days
      monthly_usage: 0,  # usage in last 30 days
      usage_trend: :stable,  # :rising, :falling, :stable
      avg_daily_usage: 0,  # average daily usage
      peak_usage_hour: nil,  # hour of day with most usage
      user_retention: 0.0  # percentage of users who use it again
    ]
  end

  @spec list_models() :: [Model.t()]
  def list_models do
    [
      %Model{
        id: "dalle-3", 
        name: "DALL·E 3", 
        provider: "OpenAI", 
        kind: "Text-to-Image", 
        notes: "Balanced quality · 1024×1024",
        usage_count: 15420,
        likes: 892,
        bookmarks: 234,
        rating: 4.8,
        last_used: ~U[2024-01-15 14:30:00Z],
        weekly_usage: 2840,
        monthly_usage: 11200,
        usage_trend: :rising,
        avg_daily_usage: 420,
        peak_usage_hour: 14,
        user_retention: 0.78
      },
      %Model{
        id: "flux-schnell", 
        name: "Flux 1 Schnell", 
        provider: "Black Forest Labs", 
        kind: "Text-to-Image", 
        notes: "Fast generation · 1024×1024",
        usage_count: 12850,
        likes: 756,
        bookmarks: 198,
        rating: 4.6,
        last_used: ~U[2024-01-15 13:45:00Z],
        weekly_usage: 2150,
        monthly_usage: 8900,
        usage_trend: :rising,
        avg_daily_usage: 350,
        peak_usage_hour: 16,
        user_retention: 0.72
      },
      %Model{
        id: "sdxl-1.0", 
        name: "SDXL 1.0", 
        provider: "Stability", 
        kind: "Text-to-Image", 
        notes: "Detailed outputs · 1024×1024",
        usage_count: 9870,
        likes: 634,
        bookmarks: 156,
        rating: 4.4,
        last_used: ~U[2024-01-15 12:20:00Z],
        weekly_usage: 1650,
        monthly_usage: 6800,
        usage_trend: :stable,
        avg_daily_usage: 280,
        peak_usage_hour: 15,
        user_retention: 0.68
      },
      %Model{
        id: "gpt-image-1", 
        name: "GPT-Image-1", 
        provider: "OpenAI", 
        kind: "Text-to-Image", 
        notes: "High quality · 1024×1024",
        usage_count: 7650,
        likes: 423,
        bookmarks: 112,
        rating: 4.2,
        last_used: ~U[2024-01-15 11:15:00Z],
        weekly_usage: 1280,
        monthly_usage: 5200,
        usage_trend: :falling,
        avg_daily_usage: 210,
        peak_usage_hour: 13,
        user_retention: 0.65
      },
      %Model{
        id: "playground-v2.5", 
        name: "Playground v2.5", 
        provider: "Playground", 
        kind: "Text-to-Image", 
        notes: "Artistic style",
        usage_count: 5430,
        likes: 298,
        bookmarks: 87,
        rating: 4.0,
        last_used: ~U[2024-01-15 10:30:00Z],
        weekly_usage: 920,
        monthly_usage: 3800,
        usage_trend: :stable,
        avg_daily_usage: 150,
        peak_usage_hour: 17,
        user_retention: 0.58
      },
      %Model{
        id: "kandinsky-2.2", 
        name: "Kandinsky 2.2", 
        provider: "Sber AI", 
        kind: "Text-to-Image", 
        notes: "Creative composition",
        usage_count: 3210,
        likes: 187,
        bookmarks: 54,
        rating: 3.8,
        last_used: ~U[2024-01-15 09:45:00Z],
        weekly_usage: 540,
        monthly_usage: 2200,
        usage_trend: :falling,
        avg_daily_usage: 90,
        peak_usage_hour: 12,
        user_retention: 0.45
      }
    ]
  end

  @spec get_model(String.t()) :: Model.t() | nil
  def get_model(id) do
    Enum.find(list_models(), &(&1.id == id))
  end

  @doc """
  Calculate a composite ranking score for a model based on usage metrics.
  Higher score means better ranking.
  """
  @spec calculate_ranking_score(Model.t()) :: float()
  def calculate_ranking_score(model) do
    # Usage-focused scoring system
    total_usage_score = model.usage_count * 0.4
    weekly_usage_score = model.weekly_usage * 0.3
    retention_score = model.user_retention * 1000 * 0.2
    engagement_score = (model.likes + model.bookmarks) * 0.1
    
    # Trend bonus/penalty
    trend_multiplier = case model.usage_trend do
      :rising -> 1.1
      :falling -> 0.9
      :stable -> 1.0
    end
    
    (total_usage_score + weekly_usage_score + retention_score + engagement_score) * trend_multiplier
  end

  @doc """
  Get models sorted by ranking score (highest first).
  """
  @spec list_models_by_ranking() :: [Model.t()]
  def list_models_by_ranking do
    list_models()
    |> Enum.sort_by(&calculate_ranking_score/1, :desc)
  end

  @doc """
  Get models sorted by usage count (highest first).
  """
  @spec list_models_by_usage() :: [Model.t()]
  def list_models_by_usage do
    list_models()
    |> Enum.sort_by(& &1.usage_count, :desc)
  end

  @doc """
  Get models sorted by rating (highest first).
  """
  @spec list_models_by_rating() :: [Model.t()]
  def list_models_by_rating do
    list_models()
    |> Enum.sort_by(& &1.rating, :desc)
  end

  @doc """
  Get models sorted by popularity (likes + bookmarks, highest first).
  """
  @spec list_models_by_popularity() :: [Model.t()]
  def list_models_by_popularity do
    list_models()
    |> Enum.sort_by(&(&1.likes + &1.bookmarks), :desc)
  end

  @doc """
  Get models sorted by weekly usage (highest first).
  """
  @spec list_models_by_weekly_usage() :: [Model.t()]
  def list_models_by_weekly_usage do
    list_models()
    |> Enum.sort_by(& &1.weekly_usage, :desc)
  end

  @doc """
  Get models sorted by user retention (highest first).
  """
  @spec list_models_by_retention() :: [Model.t()]
  def list_models_by_retention do
    list_models()
    |> Enum.sort_by(& &1.user_retention, :desc)
  end

  @doc """
  Get trending models (rising usage trend).
  """
  @spec get_trending_models() :: [Model.t()]
  def get_trending_models do
    list_models()
    |> Enum.filter(&(&1.usage_trend == :rising))
    |> Enum.sort_by(& &1.weekly_usage, :desc)
  end

  @doc """
  Get the top N models by ranking.
  """
  @spec get_top_models(integer()) :: [Model.t()]
  def get_top_models(n \\ 3) do
    list_models_by_ranking()
    |> Enum.take(n)
  end

  @doc """
  Get ranking position of a model (1-based).
  """
  @spec get_model_rank(String.t()) :: integer() | nil
  def get_model_rank(model_id) do
    ranked_models = list_models_by_ranking()
    
    case Enum.find_index(ranked_models, &(&1.id == model_id)) do
      nil -> nil
      index -> index + 1
    end
  end
end
