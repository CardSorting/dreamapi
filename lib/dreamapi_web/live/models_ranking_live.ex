defmodule DreamapiWeb.ModelsRankingLive do
  use DreamapiWeb, :live_view

  alias Dreamapi.Models

  @impl true
  def mount(_params, _session, socket) do
    models = Models.list_models_by_ranking()

    {:ok,
     assign(socket,
       models: models,
       filtered_models: models,
       query: "",
       sort_by: "ranking"
     )}
  end

  @impl true
  def handle_event("search", %{"q" => q}, socket) do
    q = String.downcase(String.trim(q || ""))

    filtered =
      Enum.filter(socket.assigns.models, fn m ->
        String.contains?(String.downcase(m.name), q) or
          String.contains?(String.downcase(m.provider), q)
      end)

    sorted_models = apply_sorting(filtered, socket.assigns.sort_by)

    {:noreply, assign(socket, query: q, filtered_models: sorted_models)}
  end

  @impl true
  def handle_event("sort", %{"sort_by" => sort_by}, socket) do
    sorted_models = apply_sorting(socket.assigns.filtered_models, sort_by)
    {:noreply, assign(socket, sort_by: sort_by, filtered_models: sorted_models)}
  end

  @impl true
  def handle_event("like_model", %{"model_id" => model_id}, socket) do
    # Placeholder function for liking a model
    # In a real app, this would update the database and return updated counts
    IO.puts("User liked model: #{model_id}")
    
    # For now, just show a flash message
    {:noreply, put_flash(socket, :info, "Model liked! ❤️")}
  end

  @impl true
  def handle_event("bookmark_model", %{"model_id" => model_id}, socket) do
    # Placeholder function for bookmarking a model
    # In a real app, this would update the user's bookmarks in the database
    IO.puts("User bookmarked model: #{model_id}")
    
    # For now, just show a flash message
    {:noreply, put_flash(socket, :info, "Model bookmarked! 🔖")}
  end

  # Helper function to apply sorting based on the sort_by parameter
  defp apply_sorting(models, sort_by) do
    model_ids = Enum.map(models, fn model -> model.id end)
    
    case sort_by do
      "ranking" -> Models.list_models_by_ranking() |> Enum.filter(fn model -> model.id in model_ids end)
      "weekly_usage" -> Models.list_models_by_weekly_usage() |> Enum.filter(fn model -> model.id in model_ids end)
      "retention" -> Models.list_models_by_retention() |> Enum.filter(fn model -> model.id in model_ids end)
      "trending" -> Models.get_trending_models() |> Enum.filter(fn model -> model.id in model_ids end)
      "usage" -> Models.list_models_by_usage() |> Enum.filter(fn model -> model.id in model_ids end)
      "rating" -> Models.list_models_by_rating() |> Enum.filter(fn model -> model.id in model_ids end)
      "popularity" -> Models.list_models_by_popularity() |> Enum.filter(fn model -> model.id in model_ids end)
      _ -> models
    end
  end

  # Helper function to format numbers with K/M suffixes
  defp format_number(num) when num >= 1_000_000, do: "#{Float.round(num / 1_000_000, 1)}M"
  defp format_number(num) when num >= 1_000, do: "#{Float.round(num / 1_000, 1)}k"
  defp format_number(num), do: "#{num}"

  @impl true
  def render(assigns) do
    ~H"""
    <!-- Navigation -->
    <nav class="sticky top-0 z-50 bg-base-100/80 backdrop-blur-custom border-b border-base-300">
      <div class="mx-auto max-w-7xl px-6 py-4">
        <div class="flex items-center justify-between">
          <.link navigate={~p"/"} class="flex items-center gap-3 hover:opacity-80 transition-opacity">
            <span class="inline-flex items-center justify-center size-8 rounded-full bg-gradient-to-r from-yellow-400 to-amber-500 text-white text-sm font-bold animate-float">🐝</span>
            <span class="text-xl font-bold bg-gradient-to-r from-yellow-500 to-amber-500 bg-clip-text text-transparent">Dream Bees Art</span>
          </.link>
          
          <!-- Desktop Navigation -->
          <div class="hidden md:flex items-center gap-6">
            <.link navigate={~p"/#features"} class="text-base-content/70 hover:text-base-content transition-colors relative group">
              Features
              <span class="absolute -bottom-1 left-0 w-0 h-0.5 bg-gradient-to-r from-yellow-500 to-amber-500 group-hover:w-full transition-all duration-300"></span>
            </.link>
            <.link navigate={~p"/models"} class="text-base-content/70 hover:text-base-content transition-colors relative group">
              Models
              <span class="absolute -bottom-1 left-0 w-0 h-0.5 bg-gradient-to-r from-yellow-500 to-amber-500 group-hover:w-full transition-all duration-300"></span>
            </.link>
            <.link navigate={~p"/models/ranking"} class="text-yellow-600 font-semibold transition-colors relative group">
              Rankings
              <span class="absolute -bottom-1 left-0 w-full h-0.5 bg-gradient-to-r from-yellow-500 to-amber-500"></span>
            </.link>
            <.link navigate={~p"/#docs"} class="text-base-content/70 hover:text-base-content transition-colors relative group">
              Documentation
              <span class="absolute -bottom-1 left-0 w-0 h-0.5 bg-gradient-to-r from-yellow-500 to-amber-500 group-hover:w-full transition-all duration-300"></span>
            </.link>
            <.link navigate={~p"/#pricing"} class="text-base-content/70 hover:text-base-content transition-colors relative group">
              Pricing
              <span class="absolute -bottom-1 left-0 w-0 h-0.5 bg-gradient-to-r from-yellow-500 to-amber-500 group-hover:w-full transition-all duration-300"></span>
            </.link>
          </div>
          
          <!-- Desktop CTA Buttons -->
          <div class="hidden md:flex items-center gap-3">
            <.button navigate={~p"/playground"} class="btn-enhanced h-10 px-4 flex items-center justify-center">Playground</.button>
            <.link navigate={~p"/"} class="btn btn-primary btn-enhanced h-10 px-4 flex items-center justify-center">Home</.link>
          </div>
          
          <!-- Mobile Menu Button -->
          <button class="md:hidden p-2 rounded-lg hover:bg-base-200 transition-colors" phx-click={JS.toggle(to: "#mobile-menu")}>
            <.icon name="hero-bars-3" class="size-6" />
          </button>
        </div>
        
        <!-- Mobile Menu -->
        <div id="mobile-menu" class="hidden md:hidden mt-4 pb-4 border-t border-base-300">
          <div class="flex flex-col gap-4 pt-4">
            <.link navigate={~p"/#features"} class="text-base-content/70 hover:text-base-content transition-colors py-2">Features</.link>
            <.link navigate={~p"/models"} class="text-base-content/70 hover:text-base-content transition-colors py-2">Models</.link>
            <.link navigate={~p"/models/ranking"} class="text-yellow-600 font-semibold py-2">Rankings</.link>
            <.link navigate={~p"/#docs"} class="text-base-content/70 hover:text-base-content transition-colors py-2">Documentation</.link>
            <.link navigate={~p"/#pricing"} class="text-base-content/70 hover:text-base-content transition-colors py-2">Pricing</.link>
            <div class="flex flex-col gap-3 pt-2">
              <.button navigate={~p"/playground"} class="btn-enhanced h-12 flex items-center justify-center">Playground</.button>
              <.link navigate={~p"/"} class="btn btn-primary btn-enhanced h-12 flex items-center justify-center">Home</.link>
            </div>
          </div>
        </div>
      </div>
    </nav>

    <!-- Compact Header Section -->
    <section class="bg-gradient-to-br from-base-100 to-base-200 border-b border-base-300">
      <div class="mx-auto max-w-7xl px-6 py-12">
        <!-- Breadcrumb -->
        <div class="flex items-center gap-2 mb-6 text-sm text-base-content/60">
          <.link navigate={~p"/"} class="hover:text-base-content transition-colors">Home</.link>
          <span>/</span>
          <.link navigate={~p"/models"} class="hover:text-base-content transition-colors">Models</.link>
          <span>/</span>
          <span class="text-base-content">Rankings</span>
        </div>
        
        <!-- Page Header -->
        <div class="flex flex-col lg:flex-row lg:items-center lg:justify-between gap-6">
          <div>
            <h1 class="text-4xl lg:text-5xl font-black mb-3">
              <span class="bg-gradient-to-r from-yellow-500 via-amber-500 to-orange-500 bg-clip-text text-transparent">
                Model Rankings
              </span>
            </h1>
            <p class="text-lg text-base-content/70 max-w-2xl">
              Discover the most popular and highest-performing AI image generation models based on real usage data and community feedback.
            </p>
          </div>
          
          <!-- Stats -->
          <div class="flex items-center gap-6">
            <div class="text-center">
              <div class="text-2xl font-bold text-yellow-600">{length(@models)}</div>
              <div class="text-sm text-base-content/60">Total Models</div>
            </div>
            <div class="text-center">
              <div class="text-2xl font-bold text-amber-600">{length(@filtered_models)}</div>
              <div class="text-sm text-base-content/60">Showing</div>
            </div>
            <div class="text-center">
              <div class="text-2xl font-bold text-green-600">
                {format_number(Enum.sum(Enum.map(@models, & &1.usage_count)))}
              </div>
              <div class="text-sm text-base-content/60">Total Usage</div>
            </div>
            <div class="text-center">
              <div class="text-2xl font-bold text-blue-600">
                {Float.round(Enum.sum(Enum.map(@models, & &1.rating)) / length(@models), 1)}
              </div>
              <div class="text-sm text-base-content/60">Avg Rating</div>
            </div>
          </div>
        </div>
      </div>
    </section>

    <!-- Models Section -->
    <section class="py-12 bg-base-100">
      <!-- Background Elements -->
      <div class="absolute top-0 left-0 w-full h-full">
        <div class="absolute top-20 left-1/4 w-64 h-64 bg-gradient-to-br from-yellow-400/5 to-amber-500/5 rounded-full blur-3xl"></div>
        <div class="absolute bottom-20 right-1/4 w-80 h-80 bg-gradient-to-br from-blue-400/5 to-purple-500/5 rounded-full blur-3xl"></div>
        <div class="absolute top-1/2 left-1/2 transform -translate-x-1/2 -translate-y-1/2 w-96 h-96 bg-gradient-to-br from-green-400/3 to-emerald-500/3 rounded-full blur-3xl"></div>
      </div>
      
      <div class="relative mx-auto max-w-7xl px-6">
        <!-- Search and Filter Section -->
        <div class="mb-8">
          <div class="flex flex-col lg:flex-row lg:items-center lg:justify-between gap-4 mb-6">
            <!-- Search -->
            <form phx-change="search" class="flex-1 max-w-md">
              <div class="relative">
                <div class="absolute inset-y-0 left-0 pl-3 flex items-center pointer-events-none">
                  <.icon name="hero-magnifying-glass" class="size-4 text-base-content/40" />
                </div>
                <input 
                  type="text" 
                  name="q" 
                  value={@query}
                  placeholder="Search models or providers..."
                  class="w-full pl-10 pr-4 py-3 rounded-xl bg-base-200 border border-base-content/10 focus:border-yellow-500/50 focus:ring-2 focus:ring-yellow-500/20 transition-all duration-300 placeholder-base-content/40"
                />
                <div :if={@query != ""} class="absolute inset-y-0 right-0 pr-3 flex items-center">
                  <button type="button" phx-click="search" phx-value-q="" class="text-base-content/40 hover:text-base-content transition-colors">
                    <.icon name="hero-x-mark" class="size-4" />
                  </button>
                </div>
              </div>
            </form>
            
            <!-- Quick Filters and Sort -->
            <div class="flex flex-col lg:flex-row lg:items-center gap-4">
              <!-- Quick Filters -->
              <div class="flex items-center gap-2">
                <span class="text-sm text-base-content/60 mr-2">Quick filters:</span>
                <button 
                  phx-click="search" 
                  phx-value-q=""
                  class={[
                    "px-3 py-1.5 text-xs rounded-lg transition-colors",
                    if(@query == "", do: "bg-yellow-500 text-white", else: "bg-base-200 hover:bg-base-300")
                  ]}
                >
                  All
                </button>
                <button 
                  phx-click="search" 
                  phx-value-q="openai"
                  class={[
                    "px-3 py-1.5 text-xs rounded-lg transition-colors",
                    if(@query == "openai", do: "bg-yellow-500 text-white", else: "bg-base-200 hover:bg-base-300")
                  ]}
                >
                  OpenAI
                </button>
                <button 
                  phx-click="search" 
                  phx-value-q="stability"
                  class={[
                    "px-3 py-1.5 text-xs rounded-lg transition-colors",
                    if(@query == "stability", do: "bg-yellow-500 text-white", else: "bg-base-200 hover:bg-base-300")
                  ]}
                >
                  Stability
                </button>
              </div>
              
              <!-- Sort Options -->
              <div class="flex items-center gap-2">
                <span class="text-sm text-base-content/60 mr-2">Sort by:</span>
                <button 
                  phx-click="sort" 
                  phx-value-sort_by="ranking"
                  class={[
                    "px-3 py-1.5 text-xs rounded-lg transition-colors flex items-center gap-1",
                    if(@sort_by == "ranking", do: "bg-yellow-500 text-white", else: "bg-base-200 hover:bg-base-300")
                  ]}
                >
                  <.icon name="hero-trophy" class="size-3" />
                  Overall
                </button>
                <button 
                  phx-click="sort" 
                  phx-value-sort_by="weekly_usage"
                  class={[
                    "px-3 py-1.5 text-xs rounded-lg transition-colors flex items-center gap-1",
                    if(@sort_by == "weekly_usage", do: "bg-yellow-500 text-white", else: "bg-base-200 hover:bg-base-300")
                  ]}
                >
                  <.icon name="hero-chart-bar" class="size-3" />
                  This Week
                </button>
                <button 
                  phx-click="sort" 
                  phx-value-sort_by="retention"
                  class={[
                    "px-3 py-1.5 text-xs rounded-lg transition-colors flex items-center gap-1",
                    if(@sort_by == "retention", do: "bg-yellow-500 text-white", else: "bg-base-200 hover:bg-base-300")
                  ]}
                >
                  <.icon name="hero-arrow-trending-up" class="size-3" />
                  Retention
                </button>
                <button 
                  phx-click="sort" 
                  phx-value-sort_by="trending"
                  class={[
                    "px-3 py-1.5 text-xs rounded-lg transition-colors flex items-center gap-1",
                    if(@sort_by == "trending", do: "bg-yellow-500 text-white", else: "bg-base-200 hover:bg-base-300")
                  ]}
                >
                  <.icon name="hero-fire" class="size-3" />
                  Trending
                </button>
              </div>
            </div>
          </div>
        </div>

        <!-- Top Models Section -->
        <div :if={@sort_by == "ranking" and @query == ""} class="mb-12">
          <div class="flex items-center gap-3 mb-6">
            <.icon name="hero-trophy" class="size-6 text-yellow-500" />
            <h2 class="text-2xl font-bold text-base-content">Top Performing Models</h2>
          </div>
          
          <div class="grid gap-6 md:grid-cols-3">
            <div :for={{model, index} <- Enum.with_index(Models.get_top_models(3), 1)} class="relative">
              <!-- Top Model Card -->
              <div class="relative rounded-2xl bg-gradient-to-br from-base-200 to-base-300 hover:from-base-300 hover:to-base-400 transition-all duration-500 hover:shadow-2xl hover:-translate-y-2 border border-base-content/5 p-6 overflow-hidden cursor-pointer transform hover:scale-[1.02]">
                <!-- Special Badge for Top 3 -->
                <div class={[
                  "absolute -top-2 -right-2 w-12 h-12 rounded-full flex items-center justify-center text-white font-bold text-lg shadow-lg",
                  case index do
                    1 -> "bg-gradient-to-r from-yellow-400 to-amber-500"
                    2 -> "bg-gradient-to-r from-gray-300 to-gray-400"
                    3 -> "bg-gradient-to-r from-amber-600 to-orange-500"
                  end
                ]}>
                  #{index}
                </div>
                
                <!-- Model Info -->
                <div class="mb-4">
                  <h3 class="font-black text-lg mb-1">{model.name}</h3>
                  <p class="text-sm text-base-content/60 font-medium">{model.provider}</p>
                </div>
                
                <!-- Stats -->
                <div class="space-y-2 mb-4">
                  <div class="flex justify-between text-sm">
                    <span class="text-base-content/60">Usage:</span>
                    <span class="font-semibold">{format_number(model.usage_count)}</span>
                  </div>
                  <div class="flex justify-between text-sm">
                    <span class="text-base-content/60">Rating:</span>
                    <span class="font-semibold flex items-center gap-1">
                      <.icon name="hero-star" class="size-3 text-yellow-500" />
                      {model.rating}
                    </span>
                  </div>
                  <div class="flex justify-between text-sm">
                    <span class="text-base-content/60">Popularity:</span>
                    <span class="font-semibold">{format_number(model.likes + model.bookmarks)}</span>
                  </div>
                </div>
                
                <!-- CTA -->
                <div>
                  <.button 
                    navigate={~p"/models/#{model.id}"} 
                    variant="primary" 
                    class="w-full py-2 rounded-lg text-sm font-bold"
                  >
                    View Details
                  </.button>
                </div>
              </div>
            </div>
          </div>
        </div>

        <!-- Rankings Table -->
        <div class="bg-base-200 rounded-2xl overflow-hidden shadow-lg">
          <div class="p-6 border-b border-base-content/10">
            <div class="flex flex-col lg:flex-row lg:items-center lg:justify-between gap-4">
              <div>
                <h2 class="text-xl font-bold text-base-content flex items-center gap-2">
                  <.icon name="hero-trophy" class="size-5 text-yellow-500" />
                  Model Rankings
                </h2>
                <p class="text-sm text-base-content/60 mt-1">Ranked by usage data, user retention, and engagement metrics</p>
              </div>
              
              <!-- Ranking Methodology -->
              <div class="flex items-center gap-4 text-xs text-base-content/60">
                <div class="flex items-center gap-1">
                  <div class="w-2 h-2 bg-green-500 rounded-full"></div>
                  <span>Rising</span>
                </div>
                <div class="flex items-center gap-1">
                  <div class="w-2 h-2 bg-gray-400 rounded-full"></div>
                  <span>Stable</span>
                </div>
                <div class="flex items-center gap-1">
                  <div class="w-2 h-2 bg-red-500 rounded-full"></div>
                  <span>Falling</span>
                </div>
              </div>
            </div>
          </div>
          
          <div class="overflow-x-auto">
            <table class="w-full">
              <thead class="bg-base-300">
                <tr>
                  <th class="px-6 py-4 text-left text-xs font-semibold text-base-content/60 uppercase tracking-wider">Rank</th>
                  <th class="px-6 py-4 text-left text-xs font-semibold text-base-content/60 uppercase tracking-wider">Model</th>
                  <th class="px-6 py-4 text-left text-xs font-semibold text-base-content/60 uppercase tracking-wider">Provider</th>
                  <th class="px-6 py-4 text-left text-xs font-semibold text-base-content/60 uppercase tracking-wider">Usage</th>
                  <th class="px-6 py-4 text-left text-xs font-semibold text-base-content/60 uppercase tracking-wider">Rating</th>
                  <th class="px-6 py-4 text-left text-xs font-semibold text-base-content/60 uppercase tracking-wider">Popularity</th>
                  <th class="px-6 py-4 text-left text-xs font-semibold text-base-content/60 uppercase tracking-wider">Actions</th>
                </tr>
              </thead>
              <tbody class="divide-y divide-base-content/10">
                <tr :for={{model, index} <- Enum.with_index(@filtered_models, 1)} class="hover:bg-base-200/50 transition-colors">
                  <td class="px-6 py-4 whitespace-nowrap">
                    <div class="flex items-center gap-2">
                      <div class={[
                        "flex items-center justify-center w-8 h-8 rounded-full text-sm font-bold",
                        case index do
                          1 -> "bg-gradient-to-r from-yellow-400 to-amber-500 text-white"
                          2 -> "bg-gradient-to-r from-gray-300 to-gray-400 text-white"
                          3 -> "bg-gradient-to-r from-amber-600 to-orange-500 text-white"
                          rank when rank <= 5 -> "bg-gradient-to-r from-blue-400 to-blue-500 text-white"
                          _ -> "bg-base-300 text-base-content/70"
                        end
                      ]}>
                        #{index}
                      </div>
                      <!-- Trend indicator -->
                      <div class={[
                        "w-2 h-2 rounded-full",
                        case model.usage_trend do
                          :rising -> "bg-green-500"
                          :falling -> "bg-red-500"
                          :stable -> "bg-gray-400"
                        end
                      ]} title={case model.usage_trend do
                        :rising -> "Usage rising"
                        :falling -> "Usage falling"
                        :stable -> "Usage stable"
                      end}>
                      </div>
                    </div>
                  </td>
                  <td class="px-6 py-4 whitespace-nowrap">
                    <div class="flex items-center">
                      <div>
                        <div class="text-sm font-semibold text-base-content">{model.name}</div>
                        <div class="text-sm text-base-content/60">{model.notes}</div>
                      </div>
                    </div>
                  </td>
                  <td class="px-6 py-4 whitespace-nowrap">
                    <div class="text-sm text-base-content">{model.provider}</div>
                  </td>
                  <td class="px-6 py-4 whitespace-nowrap">
                    <div class="space-y-1">
                      <div class="text-sm font-semibold text-base-content">{format_number(model.usage_count)}</div>
                      <div class="text-xs text-base-content/60">This week: {format_number(model.weekly_usage)}</div>
                    </div>
                  </td>
                  <td class="px-6 py-4 whitespace-nowrap">
                    <div class="space-y-1">
                      <div class="flex items-center gap-1">
                        <.icon name="hero-star" class="size-4 text-yellow-500" />
                        <span class="text-sm font-semibold text-base-content">{model.rating}</span>
                      </div>
                      <div class="text-xs text-base-content/60">{Float.round(model.user_retention * 100, 0)}% retention</div>
                    </div>
                  </td>
                  <td class="px-6 py-4 whitespace-nowrap">
                    <div class="flex items-center gap-3 text-sm">
                      <div class="flex items-center gap-1">
                        <.icon name="hero-heart" class="size-3 text-red-500" />
                        <span class="font-semibold">{format_number(model.likes)}</span>
                      </div>
                      <div class="flex items-center gap-1">
                        <.icon name="hero-bookmark" class="size-3 text-blue-500" />
                        <span class="font-semibold">{format_number(model.bookmarks)}</span>
                      </div>
                    </div>
                  </td>
                  <td class="px-6 py-4 whitespace-nowrap text-sm font-medium">
                    <div class="flex items-center gap-2">
                      <.button 
                        navigate={~p"/models/#{model.id}"} 
                        variant="primary" 
                        class="px-3 py-1 text-xs"
                      >
                        View
                      </.button>
                      <button 
                        phx-click="like_model" 
                        phx-value-model_id={model.id}
                        class="p-1.5 rounded-lg hover:bg-base-300 transition-colors"
                        title="Like this model"
                      >
                        <.icon name="hero-heart" class="size-4 text-base-content/60 hover:text-red-500 transition-colors" />
                      </button>
                      <button 
                        phx-click="bookmark_model" 
                        phx-value-model_id={model.id}
                        class="p-1.5 rounded-lg hover:bg-base-300 transition-colors"
                        title="Bookmark this model"
                      >
                        <.icon name="hero-bookmark" class="size-4 text-base-content/60 hover:text-yellow-500 transition-colors" />
                      </button>
                    </div>
                  </td>
                </tr>
              </tbody>
            </table>
          </div>
        </div>

        <!-- Empty State -->
        <div :if={Enum.empty?(@filtered_models)} class="text-center py-12">
          <div class="inline-flex items-center justify-center w-16 h-16 rounded-2xl bg-gradient-to-br from-gray-400/20 to-gray-500/20 mb-6">
            <.icon name="hero-magnifying-glass" class="size-8 text-base-content/40" />
          </div>
          <h3 class="text-xl font-bold text-base-content/70 mb-3">No models found</h3>
          <p class="text-base-content/50 mb-6 max-w-md mx-auto">Try adjusting your search terms or browse all available models.</p>
          <button 
            phx-click="search" 
            phx-value-q=""
            class="btn btn-primary px-6 py-2 rounded-lg text-sm"
          >
            Show All Models
          </button>
        </div>
      </div>
    </section>

    <!-- Footer -->
    <footer class="bg-base-300 py-12">
      <div class="mx-auto max-w-7xl px-6">
        <div class="grid gap-8 md:grid-cols-4">
          <div class="md:col-span-2">
            <div class="flex items-center gap-3 mb-4">
              <span class="inline-flex items-center justify-center size-8 rounded-full bg-gradient-to-r from-yellow-400 to-amber-500 text-white text-sm font-bold">🐝</span>
              <span class="text-xl font-bold bg-gradient-to-r from-yellow-500 to-amber-500 bg-clip-text text-transparent">Dream Bees Art</span>
            </div>
            <p class="text-base-content/70 mb-4 max-w-md">
              The unified API for AI image generation. Bringing together the world's best models under one roof.
            </p>
          </div>
          
          <div>
            <h3 class="font-semibold mb-4">Product</h3>
            <ul class="space-y-2 text-base-content/70">
              <li><.link navigate={~p"/#features"} class="hover:text-base-content transition-colors">Features</.link></li>
              <li><.link navigate={~p"/models"} class="hover:text-base-content transition-colors">Models</.link></li>
              <li><.link navigate={~p"/models/ranking"} class="hover:text-base-content transition-colors">Rankings</.link></li>
              <li><.link navigate={~p"/playground"} class="hover:text-base-content transition-colors">Playground</.link></li>
              <li><.link navigate={~p"/#pricing"} class="hover:text-base-content transition-colors">Pricing</.link></li>
            </ul>
          </div>
          
          <div>
            <h3 class="font-semibold mb-4">Resources</h3>
            <ul class="space-y-2 text-base-content/70">
              <li><.link navigate={~p"/#docs"} class="hover:text-base-content transition-colors">Documentation</.link></li>
              <li><a href="#" class="hover:text-base-content transition-colors">API Reference</a></li>
              <li><a href="#" class="hover:text-base-content transition-colors">Support</a></li>
              <li><a href="#" class="hover:text-base-content transition-colors">Status</a></li>
            </ul>
          </div>
        </div>
        
        <div class="border-t border-base-content/10 mt-12 pt-8 flex flex-col md:flex-row justify-between items-center">
          <p class="text-base-content/50 text-sm">© 2024 Dream Bees Art. All rights reserved.</p>
          <div class="flex gap-6 mt-4 md:mt-0">
            <a href="#" class="text-base-content/50 hover:text-base-content transition-colors">Privacy</a>
            <a href="#" class="text-base-content/50 hover:text-base-content transition-colors">Terms</a>
          </div>
        </div>
      </div>
    </footer>
    """
  end
end
