defmodule Dreamapi.Models do
  @moduledoc """
  The Models context for managing AI models and related functionality.
  """

  import Ecto.Query, warn: false
  alias Dreamapi.Repo

  alias Dreamapi.Models.{Provider, Model, ModelUsage, ProviderSafetyStat, UserLike, UserBookmark, UserRating, ModelVersion, ModelFile, Download}

  # Provider functions

  @doc """
  Returns the list of providers.

  ## Examples

      iex> list_providers()
      [%Provider{}, ...]

  """
  def list_providers do
    Repo.all(from p in Provider, where: p.is_active == true, order_by: [asc: :sort_order, asc: :name])
  end

  @doc """
  Gets a single provider.

  Raises `Ecto.NoResultsError` if the Provider does not exist.

  ## Examples

      iex> get_provider!(123)
      %Provider{}

      iex> get_provider!(456)
      ** (Ecto.NoResultsError)

  """
  def get_provider!(id), do: Repo.get!(Provider, id)

  @doc """
  Creates a provider.

  ## Examples

      iex> create_provider(%{field: value})
      {:ok, %Provider{}}

      iex> create_provider(%{field: bad_value})
      {:error, %Ecto.Changeset{}}

  """
  def create_provider(attrs \\ %{}) do
    %Provider{}
    |> Provider.changeset(attrs)
    |> Repo.insert()
  end

  @doc """
  Creates a provider and raises on error.

  ## Examples

      iex> create_provider!(%{field: value})
      %Provider{}

      iex> create_provider!(%{field: bad_value})
      ** (Ecto.InvalidChangesetError)

  """
  def create_provider!(attrs \\ %{}) do
    %Provider{}
    |> Provider.changeset(attrs)
    |> Repo.insert!()
  end

  @doc """
  Updates a provider.

  ## Examples

      iex> update_provider(provider, %{field: new_value})
      {:ok, %Provider{}}

      iex> update_provider(provider, %{field: bad_value})
      {:error, %Ecto.Changeset{}}

  """
  def update_provider(%Provider{} = provider, attrs) do
    provider
    |> Provider.changeset(attrs)
    |> Repo.update()
  end

  @doc """
  Deletes a provider.

  ## Examples

      iex> delete_provider(provider)
      {:ok, %Provider{}}

      iex> delete_provider(provider)
      {:error, %Ecto.Changeset{}}

  """
  def delete_provider(%Provider{} = provider) do
    Repo.delete(provider)
  end

  @doc """
  Returns an `%Ecto.Changeset{}` for tracking provider changes.

  ## Examples

      iex> change_provider(provider)
      %Ecto.Changeset{data: %Provider{}}

  """
  def change_provider(%Provider{} = provider, attrs \\ %{}) do
    Provider.changeset(provider, attrs)
  end

  # Model functions

  @doc """
  Returns the list of models.

  ## Examples

      iex> list_models()
      [%Model{}, ...]

  """
  def list_models do
    Repo.all(
      from m in Model,
        where: m.is_active == true,
        preload: :provider,
        order_by: [asc: :sort_order, desc: :usage_count]
    )
  end

  @doc """
  Gets a single model.

  Raises `Ecto.NoResultsError` if the Model does not exist.

  ## Examples

      iex> get_model!(123)
      %Model{}

      iex> get_model!(456)
      ** (Ecto.NoResultsError)

  """
  def get_model!(id), do: Repo.get!(Model, id) |> Repo.preload(:provider)

  @doc """
  Gets a model by external_id.

  ## Examples

      iex> get_model_by_external_id("dalle-3")
      %Model{}

      iex> get_model_by_external_id("nonexistent")
      nil

  """
  def get_model_by_external_id(external_id) do
    Repo.get_by(Model, external_id: external_id) |> Repo.preload(:provider)
  end

  @doc """
  Gets a model by slug.

  ## Examples

      iex> get_model_by_slug("dall-e-3")
      %Model{}

      iex> get_model_by_slug("nonexistent")
      nil

  """
  def get_model_by_slug(slug) do
    Repo.get_by(Model, slug: slug) |> Repo.preload(:provider)
  end

  @doc """
  Gets a single model by slug.

  Raises `Ecto.NoResultsError` if the Model does not exist.

  ## Examples

      iex> get_model_by_slug!("dall-e-3")
      %Model{}

      iex> get_model_by_slug!("nonexistent")
      ** (Ecto.NoResultsError)

  """
  def get_model_by_slug!(slug) do
    Repo.get_by!(Model, slug: slug) |> Repo.preload(:provider)
  end

  @doc """
  Returns total usage for a provider by summing usage across its models.

  Currently sums `models.usage_count`. You may swap to `monthly_usage` or a
  time-bounded aggregation if desired.
  """
  def get_provider_usage(provider_id) when is_integer(provider_id) do
    Repo.one(
      from m in Model,
        where: m.provider_id == ^provider_id and m.is_active == true,
        select: coalesce(sum(m.usage_count), 0)
    )
  end

  @doc """
  Returns trust and safety stats for a provider over a time window.

  Aggregates across all models belonging to the provider using `ModelUsage`:
  - total_requests
  - successful_requests
  - failed_requests
  - success_rate (0.0..1.0)
  - avg_generation_time_ms (only successful)
  - last_incident_at (timestamp of most recent failure)
  """
  def get_provider_safety_stats(provider_id, days \\ 30) when is_integer(provider_id) do
    case Repo.get_by(ProviderSafetyStat, provider_id: provider_id, window_days: days) do
      %ProviderSafetyStat{} = stat ->
        %{
          total_requests: stat.total_requests,
          successful_requests: stat.successful_requests,
          failed_requests: stat.failed_requests,
          success_rate: Decimal.to_float(stat.success_rate),
          avg_generation_time_ms: stat.avg_generation_time_ms,
          last_incident_at: stat.last_incident_at
        }
      nil ->
        # Fallback: compute on the fly if no cached stat exists
        cutoff_date = DateTime.utc_now() |> DateTime.add(-days, :day)

        total_requests = Repo.aggregate(
          from(mu in ModelUsage,
            join: m in Model, on: mu.model_id == m.id,
            where: m.provider_id == ^provider_id and mu.inserted_at >= ^cutoff_date
          ),
          :count
        )

        successful_requests = Repo.aggregate(
          from(mu in ModelUsage,
            join: m in Model, on: mu.model_id == m.id,
            where: m.provider_id == ^provider_id and mu.inserted_at >= ^cutoff_date and mu.success == true
          ),
          :count
        )

        avg_generation_time_ms = Repo.aggregate(
          from(mu in ModelUsage,
            join: m in Model, on: mu.model_id == m.id,
            where: m.provider_id == ^provider_id and mu.inserted_at >= ^cutoff_date and mu.success == true
          ),
          :avg,
          :generation_time_ms
        )

        last_incident_at = Repo.one(
          from(mu in ModelUsage,
            join: m in Model, on: mu.model_id == m.id,
            where: m.provider_id == ^provider_id and mu.inserted_at >= ^cutoff_date and mu.success == false,
            select: max(mu.inserted_at)
          )
        )

        failed_requests = max(total_requests - successful_requests, 0)
        success_rate = if total_requests > 0, do: successful_requests / total_requests, else: 0.0

        %{
          total_requests: total_requests,
          successful_requests: successful_requests,
          failed_requests: failed_requests,
          success_rate: success_rate,
          avg_generation_time_ms: avg_generation_time_ms || 0.0,
          last_incident_at: last_incident_at
        }
    end
  end

  @doc """
  Upserts a `ProviderSafetyStat` record for a provider and window.
  """
  def upsert_provider_safety_stat(provider_id, days, attrs) do
    now = DateTime.utc_now()
    attrs = Map.merge(%{provider_id: provider_id, window_days: days, calculated_at: now}, attrs)

    case Repo.get_by(ProviderSafetyStat, provider_id: provider_id, window_days: days) do
      nil ->
        %ProviderSafetyStat{}
        |> ProviderSafetyStat.changeset(attrs)
        |> Repo.insert()

      %ProviderSafetyStat{} = stat ->
        stat
        |> ProviderSafetyStat.changeset(attrs)
        |> Repo.update()
    end
  end

  @doc """
  Recomputes safety stats for a provider for a window and upserts them.
  """
  def recompute_and_upsert_provider_safety_stat(provider_id, days \\ 30) do
    cutoff_date = DateTime.utc_now() |> DateTime.add(-days, :day)

    total_requests = Repo.aggregate(
      from(mu in ModelUsage,
        join: m in Model, on: mu.model_id == m.id,
        where: m.provider_id == ^provider_id and mu.inserted_at >= ^cutoff_date
      ),
      :count
    )

    successful_requests = Repo.aggregate(
      from(mu in ModelUsage,
        join: m in Model, on: mu.model_id == m.id,
        where: m.provider_id == ^provider_id and mu.inserted_at >= ^cutoff_date and mu.success == true
      ),
      :count
    )

    avg_generation_time_ms = Repo.aggregate(
      from(mu in ModelUsage,
        join: m in Model, on: mu.model_id == m.id,
        where: m.provider_id == ^provider_id and mu.inserted_at >= ^cutoff_date and mu.success == true
      ),
      :avg,
      :generation_time_ms
    ) || 0

    last_incident_at = Repo.one(
      from(mu in ModelUsage,
        join: m in Model, on: mu.model_id == m.id,
        where: m.provider_id == ^provider_id and mu.inserted_at >= ^cutoff_date and mu.success == false,
        select: max(mu.inserted_at)
      )
    )

    failed_requests = max(total_requests - successful_requests, 0)
    success_rate = if total_requests > 0, do: successful_requests / total_requests, else: 0.0

    upsert_provider_safety_stat(provider_id, days, %{
      total_requests: total_requests,
      successful_requests: successful_requests,
      failed_requests: failed_requests,
      success_rate: success_rate,
      avg_generation_time_ms: trunc(avg_generation_time_ms),
      last_incident_at: last_incident_at
    })
  end

  @doc """
  Creates a model.

  ## Examples

      iex> create_model(%{field: value})
      {:ok, %Model{}}

      iex> create_model(%{field: bad_value})
      {:error, %Ecto.Changeset{}}

  """
  def create_model(attrs \\ %{}) do
    %Model{}
    |> Model.changeset(attrs)
    |> Repo.insert()
  end

  @doc """
  Creates a model and raises on error.

  ## Examples

      iex> create_model!(%{field: value})
      %Model{}

      iex> create_model!(%{field: bad_value})
      ** (Ecto.InvalidChangesetError)

  """
  def create_model!(attrs \\ %{}) do
    %Model{}
    |> Model.changeset(attrs)
    |> Repo.insert!()
  end

  @doc """
  Updates a model.

  ## Examples

      iex> update_model(model, %{field: new_value})
      {:ok, %Model{}}

      iex> update_model(model, %{field: bad_value})
      {:error, %Ecto.Changeset{}}

  """
  def update_model(%Model{} = model, attrs) do
    model
    |> Model.changeset(attrs)
    |> Repo.update()
  end

  @doc """
  Deletes a model.

  ## Examples

      iex> delete_model(model)
      {:ok, %Model{}}

      iex> delete_model(model)
      {:error, %Ecto.Changeset{}}

  """
  def delete_model(%Model{} = model) do
    Repo.delete(model)
  end

  @doc """
  Returns an `%Ecto.Changeset{}` for tracking model changes.

  ## Examples

      iex> change_model(model)
      %Ecto.Changeset{data: %Model{}}

  """
  def change_model(%Model{} = model, attrs \\ %{}) do
    Model.changeset(model, attrs)
  end

  # Model usage functions

  @doc """
  Records a model usage.

  ## Examples

      iex> record_model_usage(%{model_id: 1, prompt: "..."})
      {:ok, %ModelUsage{}}

  """
  def record_model_usage(attrs \\ %{}) do
    %ModelUsage{}
    |> ModelUsage.changeset(attrs)
    |> Repo.insert()
  end

  @doc """
  Records a model usage and raises on error.

  ## Examples

      iex> record_model_usage!(%{model_id: 1, prompt: "..."})
      %ModelUsage{}

  """
  def record_model_usage!(attrs \\ %{}) do
    %ModelUsage{}
    |> ModelUsage.changeset(attrs)
    |> Repo.insert!()
  end

  @doc """
  Gets model usage statistics.
  """
  def get_model_usage_stats(model_id, days \\ 30) do
    cutoff_date = DateTime.utc_now() |> DateTime.add(-days, :day)

    total_usage = Repo.aggregate(
      from(mu in ModelUsage, where: mu.model_id == ^model_id and mu.inserted_at >= ^cutoff_date),
      :count
    )

    successful_usage = Repo.aggregate(
      from(mu in ModelUsage, where: mu.model_id == ^model_id and mu.inserted_at >= ^cutoff_date and mu.success == true),
      :count
    )

    failed_usage = total_usage - successful_usage

    avg_generation_time = Repo.aggregate(
      from(mu in ModelUsage, where: mu.model_id == ^model_id and mu.inserted_at >= ^cutoff_date and mu.success == true),
      :avg,
      :generation_time_ms
    )

    %{
      total_usage: total_usage,
      successful_usage: successful_usage,
      failed_usage: failed_usage,
      avg_generation_time: avg_generation_time
    }
  end

  # User interaction functions

  @doc """
  Likes a model for a user.
  """
  def like_model(user_id, model_id) do
    %UserLike{}
    |> UserLike.changeset(%{user_id: user_id, model_id: model_id})
    |> Repo.insert()
    |> case do
      {:ok, user_like} ->
        # Update model likes count
        update_model_likes_count(model_id)
        {:ok, user_like}
      {:error, changeset} -> {:error, changeset}
    end
  end

  @doc """
  Unlikes a model for a user.
  """
  def unlike_model(user_id, model_id) do
    case Repo.get_by(UserLike, user_id: user_id, model_id: model_id) do
      nil -> {:error, :not_found}
      user_like ->
        Repo.delete(user_like)
        |> case do
          {:ok, _} ->
            # Update model likes count
            update_model_likes_count(model_id)
            :ok
          error -> error
        end
    end
  end

  @doc """
  Bookmarks a model for a user.
  """
  def bookmark_model(user_id, model_id) do
    %UserBookmark{}
    |> UserBookmark.changeset(%{user_id: user_id, model_id: model_id})
    |> Repo.insert()
    |> case do
      {:ok, user_bookmark} ->
        # Update model bookmarks count
        update_model_bookmarks_count(model_id)
        {:ok, user_bookmark}
      {:error, changeset} -> {:error, changeset}
    end
  end

  @doc """
  Unbookmarks a model for a user.
  """
  def unbookmark_model(user_id, model_id) do
    case Repo.get_by(UserBookmark, user_id: user_id, model_id: model_id) do
      nil -> {:error, :not_found}
      user_bookmark ->
        Repo.delete(user_bookmark)
        |> case do
          {:ok, _} ->
            # Update model bookmarks count
            update_model_bookmarks_count(model_id)
            :ok
          error -> error
        end
    end
  end

  @doc """
  Rates a model for a user.
  """
  def rate_model(user_id, model_id, rating, comment \\ nil) do
    %UserRating{}
    |> UserRating.changeset(%{user_id: user_id, model_id: model_id, rating: rating, comment: comment})
    |> Repo.insert()
    |> case do
      {:ok, user_rating} ->
        # Update model average rating
        update_model_rating(model_id)
        {:ok, user_rating}
      {:error, changeset} -> {:error, changeset}
    end
  end

  # Ranking and sorting functions

  @doc """
  Get models sorted by ranking score (highest first).
  """
  def list_models_by_ranking do
    list_models()
    |> Enum.sort_by(&Model.calculate_ranking_score/1, :desc)
  end

  @doc """
  Get models sorted by usage count (highest first).
  """
  def list_models_by_usage do
    Repo.all(
      from m in Model,
        where: m.is_active == true,
        preload: :provider,
        order_by: [desc: :usage_count]
    )
  end

  @doc """
  Get models sorted by rating (highest first).
  """
  def list_models_by_rating do
    Repo.all(
      from m in Model,
        where: m.is_active == true,
        preload: :provider,
        order_by: [desc: :rating]
    )
  end

  @doc """
  Get trending models (rising usage trend).
  """
  def get_trending_models do
    Repo.all(
      from m in Model,
        where: m.is_active == true and m.usage_trend == "rising",
        preload: :provider,
        order_by: [desc: :weekly_usage]
    )
  end

  @doc """
  Search models by name or provider.
  """
  def search_models(query) when is_binary(query) do
    search_term = "%#{String.downcase(query)}%"
    
    Repo.all(
      from m in Model,
        join: p in assoc(m, :provider),
        where: m.is_active == true and 
               (fragment("lower(?) LIKE ?", m.name, ^search_term) or 
                fragment("lower(?) LIKE ?", p.name, ^search_term)),
        preload: :provider,
        order_by: [asc: :sort_order, desc: :usage_count]
    )
  end

  @doc """
  Get models sorted by popularity (likes + bookmarks, highest first).
  """
  def list_models_by_popularity do
    Repo.all(
      from m in Model,
        where: m.is_active == true,
        preload: :provider,
        order_by: [desc: fragment("? + ?", m.likes, m.bookmarks)]
    )
  end

  @doc """
  Get models sorted by weekly usage (highest first).
  """
  def list_models_by_weekly_usage do
    Repo.all(
      from m in Model,
        where: m.is_active == true,
        preload: :provider,
        order_by: [desc: :weekly_usage]
    )
  end

  @doc """
  Get models sorted by user retention (highest first).
  """
  def list_models_by_retention do
    Repo.all(
      from m in Model,
        where: m.is_active == true,
        preload: :provider,
        order_by: [desc: :user_retention]
    )
  end

  @doc """
  Get the top N models by ranking.
  """
  def get_top_models(n \\ 3) do
    list_models_by_ranking()
    |> Enum.take(n)
  end

  @doc """
  Get ranking position of a model (1-based).
  """
  def get_model_rank(model_id) do
    ranked_models = list_models_by_ranking()
    
    case Enum.find_index(ranked_models, &(&1.id == model_id)) do
      nil -> nil
      index -> index + 1
    end
  end

  @doc """
  Gets a model by external_id (for backward compatibility).
  """
  def get_model(external_id) do
    get_model_by_external_id(external_id)
  end

  # Private helper functions

  defp update_model_likes_count(model_id) do
    likes_count = Repo.aggregate(
      from(ul in UserLike, where: ul.model_id == ^model_id),
      :count
    )
    
    Repo.update_all(
      from(m in Model, where: m.id == ^model_id),
      set: [likes: likes_count]
    )
  end

  defp update_model_bookmarks_count(model_id) do
    bookmarks_count = Repo.aggregate(
      from(ub in UserBookmark, where: ub.model_id == ^model_id),
      :count
    )
    
    Repo.update_all(
      from(m in Model, where: m.id == ^model_id),
      set: [bookmarks: bookmarks_count]
    )
  end

  defp update_model_rating(model_id) do
    avg_rating = Repo.aggregate(
      from(ur in UserRating, where: ur.model_id == ^model_id),
      :avg,
      :rating
    ) || Decimal.new("0.0")
    
    Repo.update_all(
      from(m in Model, where: m.id == ^model_id),
      set: [rating: avg_rating]
    )
  end

  # Model Version functions

  @doc """
  Returns the list of model versions for a model.
  """
  def list_model_versions(model_id) do
    Repo.all(
      from mv in ModelVersion,
        where: mv.model_id == ^model_id and mv.is_active == true,
        order_by: [desc: :is_latest, desc: :release_date]
    )
  end

  @doc """
  Gets a single model version.
  """
  def get_model_version!(id), do: Repo.get!(ModelVersion, id)

  @doc """
  Gets the latest version of a model.
  """
  def get_latest_model_version(model_id) do
    Repo.one(
      from mv in ModelVersion,
        where: mv.model_id == ^model_id and mv.is_latest == true and mv.is_active == true
    )
  end

  @doc """
  Creates a model version.
  """
  def create_model_version(attrs \\ %{}) do
    %ModelVersion{}
    |> ModelVersion.changeset(attrs)
    |> Repo.insert()
  end

  @doc """
  Creates a model version and raises on error.
  """
  def create_model_version!(attrs \\ %{}) do
    %ModelVersion{}
    |> ModelVersion.changeset(attrs)
    |> Repo.insert!()
  end

  @doc """
  Updates a model version.
  """
  def update_model_version(%ModelVersion{} = model_version, attrs) do
    model_version
    |> ModelVersion.changeset(attrs)
    |> Repo.update()
  end

  @doc """
  Deletes a model version.
  """
  def delete_model_version(%ModelVersion{} = model_version) do
    Repo.delete(model_version)
  end

  # Model File functions

  @doc """
  Returns the list of model files for a model version.
  """
  def list_model_files(model_version_id) do
    Repo.all(
      from mf in ModelFile,
        where: mf.model_version_id == ^model_version_id and mf.is_active == true,
        order_by: [desc: :is_primary, asc: :file_type, asc: :filename]
    )
  end

  @doc """
  Gets a single model file.
  """
  def get_model_file!(id), do: Repo.get!(ModelFile, id)

  @doc """
  Gets a model file by filename.
  """
  def get_model_file_by_filename(filename) do
    Repo.get_by(ModelFile, filename: filename)
  end

  @doc """
  Creates a model file.
  """
  def create_model_file(attrs \\ %{}) do
    %ModelFile{}
    |> ModelFile.changeset(attrs)
    |> Repo.insert()
  end

  @doc """
  Creates a model file and raises on error.
  """
  def create_model_file!(attrs \\ %{}) do
    %ModelFile{}
    |> ModelFile.changeset(attrs)
    |> Repo.insert!()
  end

  @doc """
  Updates a model file.
  """
  def update_model_file(%ModelFile{} = model_file, attrs) do
    model_file
    |> ModelFile.changeset(attrs)
    |> Repo.update()
  end

  @doc """
  Deletes a model file.
  """
  def delete_model_file(%ModelFile{} = model_file) do
    Repo.delete(model_file)
  end

  @doc """
  Increments download count for a model file.
  """
  def increment_model_file_download_count(model_file_id) do
    Repo.update_all(
      from(mf in ModelFile, where: mf.id == ^model_file_id),
      inc: [download_count: 1]
    )
  end

  # Download functions

  @doc """
  Records a download.
  """
  def record_download(attrs \\ %{}) do
    %Download{}
    |> Download.changeset(attrs)
    |> Repo.insert()
  end

  @doc """
  Gets download statistics for a model.
  """
  def get_model_download_stats(model_id, days \\ 30) do
    cutoff_date = DateTime.utc_now() |> DateTime.add(-days, :day)

    total_downloads = Repo.aggregate(
      from(d in Download, where: d.model_id == ^model_id and d.inserted_at >= ^cutoff_date),
      :count
    )

    successful_downloads = Repo.aggregate(
      from(d in Download, where: d.model_id == ^model_id and d.inserted_at >= ^cutoff_date and d.is_complete == true),
      :count
    )

    failed_downloads = total_downloads - successful_downloads

    avg_download_speed = Repo.aggregate(
      from(d in Download, where: d.model_id == ^model_id and d.inserted_at >= ^cutoff_date and d.is_complete == true),
      :avg,
      :download_speed
    )

    %{
      total_downloads: total_downloads,
      successful_downloads: successful_downloads,
      failed_downloads: failed_downloads,
      avg_download_speed: avg_download_speed
    }
  end

  @doc """
  Gets recent downloads for a model.
  """
  def get_recent_downloads(model_id, limit \\ 10) do
    Repo.all(
      from d in Download,
        where: d.model_id == ^model_id,
        order_by: [desc: :inserted_at],
        limit: ^limit
    )
  end

  # Model hosting specific functions

  @doc """
  Gets hosted models (models with files).
  """
  def list_hosted_models do
    Repo.all(
      from m in Model,
        where: m.is_active == true and m.model_type == "hosted",
        preload: [:provider, :model_versions],
        order_by: [desc: :is_featured, asc: :sort_order, desc: :usage_count]
    )
  end

  @doc """
  Gets featured models.
  """
  def list_featured_models do
    Repo.all(
      from m in Model,
        where: m.is_active == true and m.is_featured == true,
        preload: [:provider, :model_versions],
        order_by: [asc: :sort_order, desc: :usage_count]
    )
  end

  @doc """
  Gets models by category.
  """
  def list_models_by_category(category) do
    Repo.all(
      from m in Model,
        where: m.is_active == true and m.category == ^category,
        preload: [:provider, :model_versions],
        order_by: [desc: :is_featured, asc: :sort_order, desc: :usage_count]
    )
  end

  @doc """
  Gets models by framework.
  """
  def list_models_by_framework(framework) do
    Repo.all(
      from m in Model,
        where: m.is_active == true and m.framework == ^framework,
        preload: [:provider, :model_versions],
        order_by: [desc: :is_featured, asc: :sort_order, desc: :usage_count]
    )
  end

  @doc """
  Gets models by license.
  """
  def list_models_by_license(license) do
    Repo.all(
      from m in Model,
        where: m.is_active == true and m.license == ^license,
        preload: [:provider, :model_versions],
        order_by: [desc: :is_featured, asc: :sort_order, desc: :usage_count]
    )
  end

  @doc """
  Gets models by difficulty level.
  """
  def list_models_by_difficulty(difficulty_level) do
    Repo.all(
      from m in Model,
        where: m.is_active == true and m.difficulty_level == ^difficulty_level,
        preload: [:provider, :model_versions],
        order_by: [desc: :is_featured, asc: :sort_order, desc: :usage_count]
    )
  end

  @doc """
  Search models by tags.
  """
  def search_models_by_tags(tags) when is_list(tags) do
    Repo.all(
      from m in Model,
        where: m.is_active == true and fragment("? && ?", m.tags, ^tags),
        preload: [:provider, :model_versions],
        order_by: [desc: :is_featured, asc: :sort_order, desc: :usage_count]
    )
  end

  @doc """
  Gets model with all related data for download page.
  """
  def get_model_with_files!(slug) do
    Repo.one!(
      from m in Model,
        where: m.slug == ^slug and m.is_active == true,
        preload: [
          :provider,
          model_versions: [
            model_files: []
          ]
        ]
    )
  end

  @doc """
  Gets total download count for a model.
  """
  def get_model_total_downloads(model_id) do
    Repo.aggregate(
      from(d in Download, where: d.model_id == ^model_id and d.is_complete == true),
      :count
    )
  end

  @doc """
  Gets model file with download URL.
  """
  def get_model_file_for_download(filename) do
    Repo.one(
      from mf in ModelFile,
        join: mv in assoc(mf, :model_version),
        join: m in assoc(mv, :model),
        where: mf.filename == ^filename and mf.is_active == true and m.is_active == true,
        preload: [:model_version, model: :provider]
    )
  end
end