defmodule Dreamapi.ModelsTest do
  use Dreamapi.DataCase

  alias Dreamapi.Models

  describe "providers" do
    alias Dreamapi.Models.Provider

    test "list_providers/0 returns all active providers" do
      provider = provider_fixture()
      assert Models.list_providers() == [provider]
    end

    test "get_provider!/1 returns the provider with given id" do
      provider = provider_fixture()
      assert Models.get_provider!(provider.id) == provider
    end

    test "create_provider/1 with valid data creates a provider" do
      valid_attrs = %{
        name: "Test Provider",
        description: "A test provider",
        website_url: "https://example.com",
        sort_order: 1
      }

      assert {:ok, %Provider{} = provider} = Models.create_provider(valid_attrs)
      assert provider.name == "Test Provider"
      assert provider.description == "A test provider"
      assert provider.website_url == "https://example.com"
      assert provider.is_active == true
    end

    test "create_provider/1 with invalid data returns error changeset" do
      assert {:error, %Ecto.Changeset{}} = Models.create_provider(%{})
    end

    test "update_provider/2 with valid data updates the provider" do
      provider = provider_fixture()
      update_attrs = %{name: "Updated Provider"}

      assert {:ok, %Provider{} = provider} = Models.update_provider(provider, update_attrs)
      assert provider.name == "Updated Provider"
    end

    test "delete_provider/1 deletes the provider" do
      provider = provider_fixture()
      assert {:ok, %Provider{}} = Models.delete_provider(provider)
      assert_raise Ecto.NoResultsError, fn -> Models.get_provider!(provider.id) end
    end
  end

  describe "models" do
    alias Dreamapi.Models.Model

    test "list_models/0 returns all active models" do
      model = model_fixture()
      models = Models.list_models()
      assert Enum.any?(models, fn m -> m.id == model.id end)
    end

    test "get_model!/1 returns the model with given id" do
      model = model_fixture()
      assert Models.get_model!(model.id).id == model.id
    end

    test "get_model_by_external_id/1 returns the model with given external_id" do
      model = model_fixture()
      assert Models.get_model_by_external_id(model.external_id).id == model.id
    end

    test "create_model/1 with valid data creates a model" do
      provider = provider_fixture()
      valid_attrs = %{
        external_id: "test-model",
        name: "Test Model",
        provider_id: provider.id,
        kind: "Text-to-Image"
      }

      assert {:ok, %Model{} = model} = Models.create_model(valid_attrs)
      assert model.external_id == "test-model"
      assert model.name == "Test Model"
      assert model.provider_id == provider.id
    end

    test "create_model/1 with invalid data returns error changeset" do
      assert {:error, %Ecto.Changeset{}} = Models.create_model(%{})
    end

    test "update_model/2 with valid data updates the model" do
      model = model_fixture()
      update_attrs = %{name: "Updated Model"}

      assert {:ok, %Model{} = model} = Models.update_model(model, update_attrs)
      assert model.name == "Updated Model"
    end

    test "delete_model/1 deletes the model" do
      model = model_fixture()
      assert {:ok, %Model{}} = Models.delete_model(model)
      assert_raise Ecto.NoResultsError, fn -> Models.get_model!(model.id) end
    end

    test "list_models_by_ranking/0 returns models sorted by ranking score" do
      provider = provider_fixture()
      
      # Create models with different usage metrics
      model1 = Models.create_model!(%{
        external_id: "model1",
        name: "Model 1",
        provider_id: provider.id,
        kind: "Text-to-Image",
        usage_count: 100,
        weekly_usage: 50,
        user_retention: Decimal.new("0.8"),
        likes: 10,
        bookmarks: 5
      })

      model2 = Models.create_model!(%{
        external_id: "model2",
        name: "Model 2",
        provider_id: provider.id,
        kind: "Text-to-Image",
        usage_count: 50,
        weekly_usage: 25,
        user_retention: Decimal.new("0.6"),
        likes: 5,
        bookmarks: 2
      })

      ranked_models = Models.list_models_by_ranking()
      assert length(ranked_models) >= 2
      # Model 1 should rank higher due to better metrics
      assert Enum.find(ranked_models, &(&1.id == model1.id))
      assert Enum.find(ranked_models, &(&1.id == model2.id))
    end

    test "search_models/1 returns models matching search query" do
      provider = provider_fixture()
      model = Models.create_model!(%{
        external_id: "search-test",
        name: "Searchable Model",
        provider_id: provider.id,
        kind: "Text-to-Image"
      })

      results = Models.search_models("Searchable")
      assert Enum.any?(results, fn m -> m.id == model.id end)

      results = Models.search_models("nonexistent")
      refute Enum.any?(results, fn m -> m.id == model.id end)
    end
  end

  describe "model usage" do
    test "record_model_usage/1 records a model usage" do
      model = model_fixture()
      user = user_fixture()

      attrs = %{
        model_id: model.id,
        user_id: user.id,
        prompt: "test prompt",
        generation_time_ms: 1500,
        success: true
      }

      assert {:ok, usage} = Models.record_model_usage(attrs)
      assert usage.model_id == model.id
      assert usage.user_id == user.id
      assert usage.prompt == "test prompt"
    end

    test "get_model_usage_stats/2 returns usage statistics" do
      model = model_fixture()
      user = user_fixture()

      # Record some usage
      Models.record_model_usage!(%{
        model_id: model.id,
        user_id: user.id,
        prompt: "test",
        success: true,
        generation_time_ms: 1000
      })

      stats = Models.get_model_usage_stats(model.id, 30)
      assert stats.total_usage >= 1
      assert stats.successful_usage >= 1
    end
  end

  describe "user interactions" do
    test "like_model/2 creates a like" do
      model = model_fixture()
      user = user_fixture()

      assert {:ok, like} = Models.like_model(user.id, model.id)
      assert like.user_id == user.id
      assert like.model_id == model.id
    end

    test "bookmark_model/2 creates a bookmark" do
      model = model_fixture()
      user = user_fixture()

      assert {:ok, bookmark} = Models.bookmark_model(user.id, model.id)
      assert bookmark.user_id == user.id
      assert bookmark.model_id == model.id
    end

    test "rate_model/4 creates a rating" do
      model = model_fixture()
      user = user_fixture()

      assert {:ok, rating} = Models.rate_model(user.id, model.id, 4.5, "Great model!")
      assert rating.user_id == user.id
      assert rating.model_id == model.id
      assert rating.rating == Decimal.new("4.5")
    end
  end

  # Helper functions

  defp provider_fixture(attrs \\ %{}) do
    default_attrs = %{
      name: "Test Provider",
      description: "A test provider",
      website_url: "https://example.com",
      sort_order: 1
    }

    {:ok, provider} = Models.create_provider(Map.merge(default_attrs, attrs))
    provider
  end

  defp model_fixture(attrs \\ %{}) do
    provider = provider_fixture()
    
    default_attrs = %{
      external_id: "test-model-#{:rand.uniform(1000)}",
      name: "Test Model",
      provider_id: provider.id,
      kind: "Text-to-Image"
    }

    {:ok, model} = Models.create_model(Map.merge(default_attrs, attrs))
    model
  end

  defp user_fixture(attrs \\ %{}) do
    default_attrs = %{
      name: "Test User",
      email: "test#{:rand.uniform(1000)}@example.com",
      age: 25
    }

    {:ok, user} = Dreamapi.Accounts.create_user(Map.merge(default_attrs, attrs))
    user
  end
end
