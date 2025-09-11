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

    <!-- Enhanced Header Section -->
    <section class="relative overflow-hidden bg-gradient-to-br from-base-100 via-base-200 to-base-300 border-b border-base-content/10">
      <!-- Background Pattern -->
      <div class="absolute inset-0 opacity-30">
        <div class="absolute top-0 left-0 w-full h-full bg-[url('data:image/svg+xml,%3Csvg%20width%3D%2260%22%20height%3D%2260%22%20viewBox%3D%220%200%2060%2060%22%20xmlns%3D%22http%3A//www.w3.org/2000/svg%22%3E%3Cg%20fill%3D%22none%22%20fill-rule%3D%22evenodd%22%3E%3Cg%20fill%3D%22%239C92AC%22%20fill-opacity%3D%220.05%22%3E%3Ccircle%20cx%3D%2230%22%20cy%3D%2230%22%20r%3D%224%22/%3E%3C/g%3E%3C/g%3E%3C/svg%3E')]"></div>
      </div>
      
      <div class="relative mx-auto max-w-7xl px-6 py-16">
        <!-- Breadcrumb -->
        <nav class="flex items-center gap-2 mb-8 text-sm text-base-content/60">
          <.link navigate={~p"/"} class="hover:text-base-content transition-colors flex items-center gap-1">
            <.icon name="hero-home" class="size-3" />
            Home
          </.link>
          <span class="text-base-content/40">/</span>
          <.link navigate={~p"/models"} class="hover:text-base-content transition-colors flex items-center gap-1">
            <.icon name="hero-cube" class="size-3" />
            Models
          </.link>
          <span class="text-base-content/40">/</span>
          <span class="text-base-content font-medium flex items-center gap-1">
            <.icon name="hero-trophy" class="size-3" />
            Rankings
          </span>
        </nav>
        
        <!-- Page Header -->
        <div class="flex flex-col lg:flex-row lg:items-end lg:justify-between gap-8">
          <div class="flex-1">
            <div class="flex items-center gap-3 mb-4">
              <div class="p-3 rounded-2xl bg-gradient-to-br from-yellow-400/20 to-amber-500/20">
                <.icon name="hero-trophy" class="size-8 text-yellow-600" />
              </div>
              <div>
                <h1 class="text-5xl lg:text-6xl font-black mb-2">
                  <span class="bg-gradient-to-r from-yellow-500 via-amber-500 to-orange-500 bg-clip-text text-transparent">
                    Rankings
                  </span>
                </h1>
                <p class="text-lg text-base-content/70 max-w-2xl leading-relaxed">
                  Discover the most popular and highest-performing AI image generation models based on real usage data and community feedback.
                </p>
              </div>
            </div>
          </div>
          
          <!-- Enhanced Stats Grid -->
          <div class="grid grid-cols-2 lg:grid-cols-4 gap-4 lg:gap-6">
            <div class="bg-base-100/80 backdrop-blur-sm rounded-2xl p-4 border border-base-content/10 shadow-sm">
              <div class="flex items-center gap-2 mb-2">
                <.icon name="hero-cube" class="size-4 text-yellow-600" />
                <span class="text-xs font-semibold text-base-content/60 uppercase tracking-wide">Models</span>
              </div>
              <div class="text-2xl font-bold text-yellow-600">{length(@models)}</div>
              <div class="text-xs text-base-content/50">Total Available</div>
            </div>
            
            <div class="bg-base-100/80 backdrop-blur-sm rounded-2xl p-4 border border-base-content/10 shadow-sm">
              <div class="flex items-center gap-2 mb-2">
                <.icon name="hero-eye" class="size-4 text-amber-600" />
                <span class="text-xs font-semibold text-base-content/60 uppercase tracking-wide">Showing</span>
              </div>
              <div class="text-2xl font-bold text-amber-600">{length(@filtered_models)}</div>
              <div class="text-xs text-base-content/50">Filtered Results</div>
            </div>
            
            <div class="bg-base-100/80 backdrop-blur-sm rounded-2xl p-4 border border-base-content/10 shadow-sm">
              <div class="flex items-center gap-2 mb-2">
                <.icon name="hero-chart-bar" class="size-4 text-green-600" />
                <span class="text-xs font-semibold text-base-content/60 uppercase tracking-wide">Usage</span>
              </div>
              <div class="text-2xl font-bold text-green-600">
                {format_number(Enum.sum(Enum.map(@models, & &1.usage_count)))}
              </div>
              <div class="text-xs text-base-content/50">Total Requests</div>
            </div>
            
            <div class="bg-base-100/80 backdrop-blur-sm rounded-2xl p-4 border border-base-content/10 shadow-sm">
              <div class="flex items-center gap-2 mb-2">
                <.icon name="hero-star" class="size-4 text-blue-600" />
                <span class="text-xs font-semibold text-base-content/60 uppercase tracking-wide">Rating</span>
              </div>
              <div class="text-2xl font-bold text-blue-600">
                {Float.round(Enum.sum(Enum.map(@models, & &1.rating)) / length(@models), 1)}
              </div>
              <div class="text-xs text-base-content/50">Average Score</div>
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

        <!-- Enhanced Top Models Section -->
        <div :if={@sort_by == "ranking" and @query == ""} class="mb-16">
          <div class="text-center mb-12">
            <div class="inline-flex items-center gap-3 mb-4">
              <div class="p-2 rounded-xl bg-gradient-to-br from-yellow-400/20 to-amber-500/20">
                <.icon name="hero-trophy" class="size-6 text-yellow-600" />
              </div>
              <h2 class="text-3xl font-black text-base-content">Top Performing Models</h2>
            </div>
            <p class="text-base-content/60 max-w-2xl mx-auto">The most popular and highest-rated models based on real usage data and community feedback</p>
          </div>
          
          <div class="grid gap-8 md:grid-cols-3">
            <div :for={{model, index} <- Enum.with_index(Models.get_top_models(3), 1)} class="relative group">
              <!-- Enhanced Top Model Card -->
              <div class={[
                "relative rounded-3xl overflow-hidden cursor-pointer transform transition-all duration-500 hover:scale-[1.02] hover:-translate-y-2",
                "bg-gradient-to-br from-base-100 to-base-200 border-2 shadow-xl hover:shadow-2xl",
                case index do
                  1 -> "border-yellow-400/30 hover:border-yellow-400/50"
                  2 -> "border-gray-300/30 hover:border-gray-300/50"
                  3 -> "border-amber-500/30 hover:border-amber-500/50"
                end
              ]}>
                <!-- Special Badge for Top 3 -->
                <div class={[
                  "absolute -top-3 -right-3 w-16 h-16 rounded-full flex items-center justify-center text-white font-black text-xl shadow-2xl z-10",
                  case index do
                    1 -> "bg-gradient-to-br from-yellow-400 to-amber-500"
                    2 -> "bg-gradient-to-br from-gray-300 to-gray-400"
                    3 -> "bg-gradient-to-br from-amber-600 to-orange-500"
                  end
                ]}>
                  #{index}
                </div>
                
                <!-- Background Pattern -->
                <div class="absolute inset-0 opacity-5">
                  <div class="absolute inset-0 bg-[url('data:image/svg+xml,%3Csvg%20width%3D%2260%22%20height%3D%2260%22%20viewBox%3D%220%200%2060%2060%22%20xmlns%3D%22http%3A//www.w3.org/2000/svg%22%3E%3Cg%20fill%3D%22none%22%20fill-rule%3D%22evenodd%22%3E%3Cg%20fill%3D%22%239C92AC%22%20fill-opacity%3D%220.1%22%3E%3Ccircle%20cx%3D%2230%22%20cy%3D%2230%22%20r%3D%224%22/%3E%3C/g%3E%3C/g%3E%3C/svg%3E')]"></div>
                </div>
                
                <div class="relative p-8">
                  <!-- Model Info -->
                  <div class="mb-6">
                    <div class="flex items-center gap-3 mb-3">
                      <div class={[
                        "w-12 h-12 rounded-xl flex items-center justify-center text-2xl",
                        case index do
                          1 -> "bg-gradient-to-br from-yellow-400/20 to-amber-500/20"
                          2 -> "bg-gradient-to-br from-gray-300/20 to-gray-400/20"
                          3 -> "bg-gradient-to-br from-amber-500/20 to-orange-500/20"
                        end
                      ]}>
                        🎨
                      </div>
                      <div>
                        <h3 class="font-black text-xl mb-1">{model.name}</h3>
                        <p class="text-sm text-base-content/60 font-medium">{model.provider}</p>
                      </div>
                    </div>
                  </div>
                  
                  <!-- Enhanced Stats -->
                  <div class="space-y-4 mb-6">
                    <div class="flex items-center justify-between p-3 rounded-xl bg-base-200/50">
                      <div class="flex items-center gap-2">
                        <.icon name="hero-chart-bar" class="size-4 text-green-600" />
                        <span class="text-sm font-medium text-base-content/70">Total Usage</span>
                      </div>
                      <span class="font-bold text-base-content">{format_number(model.usage_count)}</span>
                    </div>
                    
                    <div class="flex items-center justify-between p-3 rounded-xl bg-base-200/50">
                      <div class="flex items-center gap-2">
                        <.icon name="hero-star" class="size-4 text-yellow-500" />
                        <span class="text-sm font-medium text-base-content/70">Rating</span>
                      </div>
                      <span class="font-bold text-base-content flex items-center gap-1">
                        {model.rating}
                        <span class="text-xs text-base-content/50">/5</span>
                      </span>
                    </div>
                    
                    <div class="flex items-center justify-between p-3 rounded-xl bg-base-200/50">
                      <div class="flex items-center gap-2">
                        <.icon name="hero-heart" class="size-4 text-red-500" />
                        <span class="text-sm font-medium text-base-content/70">Engagement</span>
                      </div>
                      <span class="font-bold text-base-content">{format_number(model.likes + model.bookmarks)}</span>
                    </div>
                  </div>
                  
                  <!-- Enhanced CTA -->
                  <div>
                    <.button 
                      navigate={~p"/models/#{model.id}"} 
                      variant="primary" 
                      class={[
                        "w-full py-3 rounded-xl text-sm font-bold transition-all duration-300",
                        case index do
                          1 -> "bg-gradient-to-r from-yellow-500 to-amber-500 hover:from-yellow-600 hover:to-amber-600"
                          2 -> "bg-gradient-to-r from-gray-500 to-gray-600 hover:from-gray-600 hover:to-gray-700"
                          3 -> "bg-gradient-to-r from-amber-600 to-orange-500 hover:from-amber-700 hover:to-orange-600"
                        end
                      ]}
                    >
                      <span class="flex items-center justify-center gap-2">
                        View Details
                        <.icon name="hero-arrow-right" class="size-4" />
                      </span>
                    </.button>
                  </div>
                </div>
              </div>
            </div>
          </div>
        </div>

        <!-- Enhanced Rankings Table -->
        <div class="bg-gradient-to-br from-base-100 to-base-200 rounded-3xl overflow-hidden shadow-2xl border border-base-content/10">
          <div class="p-8 border-b border-base-content/10 bg-gradient-to-r from-base-200/50 to-base-300/50">
            <div class="flex flex-col lg:flex-row lg:items-center lg:justify-between gap-6">
              <div>
                <div class="flex items-center gap-3 mb-3">
                  <div class="p-2 rounded-xl bg-gradient-to-br from-yellow-400/20 to-amber-500/20">
                    <.icon name="hero-trophy" class="size-6 text-yellow-600" />
                  </div>
                  <h2 class="text-2xl font-black text-base-content">Model Rankings</h2>
                </div>
                <p class="text-base-content/70 max-w-2xl">Ranked by usage data, user retention, and engagement metrics</p>
              </div>
              
              <!-- Enhanced Ranking Methodology -->
              <div class="flex flex-col gap-3">
                <div class="text-sm font-semibold text-base-content/80 mb-2">Trend Indicators</div>
                <div class="flex items-center gap-6 text-sm">
                  <div class="flex items-center gap-2">
                    <div class="w-3 h-3 bg-green-500 rounded-full shadow-sm"></div>
                    <span class="text-base-content/70">Rising</span>
                  </div>
                  <div class="flex items-center gap-2">
                    <div class="w-3 h-3 bg-gray-400 rounded-full shadow-sm"></div>
                    <span class="text-base-content/70">Stable</span>
                  </div>
                  <div class="flex items-center gap-2">
                    <div class="w-3 h-3 bg-red-500 rounded-full shadow-sm"></div>
                    <span class="text-base-content/70">Falling</span>
                  </div>
                </div>
              </div>
            </div>
          </div>
          
          <div class="overflow-x-auto">
            <table class="w-full">
              <thead class="bg-gradient-to-r from-base-300 to-base-400">
                <tr>
                  <th class="px-6 py-5 text-left text-sm font-bold text-base-content/80 uppercase tracking-wider">
                    <div class="flex items-center gap-2">
                      <.icon name="hero-trophy" class="size-4" />
                      Rank
                    </div>
                  </th>
                  <th class="px-6 py-5 text-left text-sm font-bold text-base-content/80 uppercase tracking-wider">
                    <div class="flex items-center gap-2">
                      <.icon name="hero-cube" class="size-4" />
                      Model
                    </div>
                  </th>
                  <th class="px-6 py-5 text-left text-sm font-bold text-base-content/80 uppercase tracking-wider">
                    <div class="flex items-center gap-2">
                      <.icon name="hero-building-office" class="size-4" />
                      Provider
                    </div>
                  </th>
                  <th class="px-6 py-5 text-left text-sm font-bold text-base-content/80 uppercase tracking-wider">
                    <div class="flex items-center gap-2">
                      <.icon name="hero-chart-bar" class="size-4" />
                      Usage
                    </div>
                  </th>
                  <th class="px-6 py-5 text-left text-sm font-bold text-base-content/80 uppercase tracking-wider">
                    <div class="flex items-center gap-2">
                      <.icon name="hero-star" class="size-4" />
                      Rating
                    </div>
                  </th>
                  <th class="px-6 py-5 text-left text-sm font-bold text-base-content/80 uppercase tracking-wider">
                    <div class="flex items-center gap-2">
                      <.icon name="hero-heart" class="size-4" />
                      Popularity
                    </div>
                  </th>
                  <th class="px-6 py-5 text-left text-sm font-bold text-base-content/80 uppercase tracking-wider">
                    <div class="flex items-center gap-2">
                      <.icon name="hero-cog-6-tooth" class="size-4" />
                      Actions
                    </div>
                  </th>
                </tr>
              </thead>
              <tbody class="divide-y divide-base-content/5">
                <tr :for={{model, index} <- Enum.with_index(@filtered_models, 1)} class="hover:bg-base-200/30 transition-all duration-200 group">
                  <td class="px-6 py-6 whitespace-nowrap">
                    <div class="flex items-center gap-3">
                      <div class={[
                        "flex items-center justify-center w-10 h-10 rounded-xl text-sm font-black shadow-lg",
                        case index do
                          1 -> "bg-gradient-to-br from-yellow-400 to-amber-500 text-white"
                          2 -> "bg-gradient-to-br from-gray-300 to-gray-400 text-white"
                          3 -> "bg-gradient-to-br from-amber-600 to-orange-500 text-white"
                          rank when rank <= 5 -> "bg-gradient-to-br from-blue-400 to-blue-500 text-white"
                          _ -> "bg-base-300 text-base-content/70"
                        end
                      ]}>
                        #{index}
                      </div>
                      <!-- Enhanced trend indicator -->
                      <div class={[
                        "w-3 h-3 rounded-full shadow-sm",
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
                  <td class="px-6 py-6 whitespace-nowrap">
                    <div class="flex items-center gap-3">
                      <div class="w-10 h-10 rounded-xl bg-gradient-to-br from-base-300 to-base-400 flex items-center justify-center text-lg">
                        🎨
                      </div>
                      <div>
                        <div class="text-base font-bold text-base-content group-hover:text-yellow-600 transition-colors">{model.name}</div>
                        <div class="text-sm text-base-content/60">{model.notes}</div>
                      </div>
                    </div>
                  </td>
                  <td class="px-6 py-6 whitespace-nowrap">
                    <div class="flex items-center gap-2">
                      <div class="w-6 h-6 rounded-lg bg-base-300 flex items-center justify-center text-xs font-bold">
                        {String.first(model.provider)}
                      </div>
                      <span class="text-sm font-medium text-base-content">{model.provider}</span>
                    </div>
                  </td>
                  <td class="px-6 py-6 whitespace-nowrap">
                    <div class="space-y-2">
                      <div class="text-base font-bold text-base-content">{format_number(model.usage_count)}</div>
                      <div class="text-xs text-base-content/60 bg-base-300/50 px-2 py-1 rounded-lg inline-block">
                        This week: {format_number(model.weekly_usage)}
                      </div>
                    </div>
                  </td>
                  <td class="px-6 py-6 whitespace-nowrap">
                    <div class="space-y-2">
                      <div class="flex items-center gap-2">
                        <.icon name="hero-star" class="size-4 text-yellow-500" />
                        <span class="text-base font-bold text-base-content">{model.rating}</span>
                        <span class="text-xs text-base-content/50">/5</span>
                      </div>
                      <div class="text-xs text-base-content/60 bg-green-100/50 px-2 py-1 rounded-lg inline-block">
                        {Float.round(model.user_retention * 100, 0)}% retention
                      </div>
                    </div>
                  </td>
                  <td class="px-6 py-6 whitespace-nowrap">
                    <div class="flex items-center gap-4 text-sm">
                      <div class="flex items-center gap-2 bg-red-100/50 px-3 py-1 rounded-lg">
                        <.icon name="hero-heart" class="size-4 text-red-500" />
                        <span class="font-bold text-base-content">{format_number(model.likes)}</span>
                      </div>
                      <div class="flex items-center gap-2 bg-blue-100/50 px-3 py-1 rounded-lg">
                        <.icon name="hero-bookmark" class="size-4 text-blue-500" />
                        <span class="font-bold text-base-content">{format_number(model.bookmarks)}</span>
                      </div>
                    </div>
                  </td>
                  <td class="px-6 py-6 whitespace-nowrap text-sm font-medium">
                    <div class="flex items-center gap-2">
                      <.button 
                        navigate={~p"/models/#{model.id}"} 
                        variant="primary" 
                        class="px-4 py-2 text-sm font-bold rounded-lg shadow-sm hover:shadow-md transition-all duration-200"
                      >
                        View Details
                      </.button>
                      <button 
                        phx-click="like_model" 
                        phx-value-model_id={model.id}
                        class="p-2 rounded-lg hover:bg-red-100 transition-colors group/btn"
                        title="Like this model"
                      >
                        <.icon name="hero-heart" class="size-4 text-base-content/60 group-hover/btn:text-red-500 transition-colors" />
                      </button>
                      <button 
                        phx-click="bookmark_model" 
                        phx-value-model_id={model.id}
                        class="p-2 rounded-lg hover:bg-yellow-100 transition-colors group/btn"
                        title="Bookmark this model"
                      >
                        <.icon name="hero-bookmark" class="size-4 text-base-content/60 group-hover/btn:text-yellow-500 transition-colors" />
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
