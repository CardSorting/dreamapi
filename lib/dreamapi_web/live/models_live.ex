defmodule DreamapiWeb.ModelsLive do
  use DreamapiWeb, :live_view

  alias Dreamapi.Models

  # Helper functions for formatting

  @impl true
  def mount(_params, _session, socket) do
    models = Models.list_hosted_models()

    {:ok,
     assign(socket,
       models: models,
       filtered_models: models,
       query: "",
       sort_by: "ranking",
       selected_category: "all",
       selected_framework: "all",
       selected_license: "all"
     )}
  end

  @impl true
  def handle_event("search", %{"q" => q}, socket) do
    q = String.downcase(String.trim(q || ""))
    filtered_models = apply_filters(socket.assigns.models, socket.assigns.selected_category, socket.assigns.selected_framework, socket.assigns.selected_license, q)
    sorted_models = apply_sorting(filtered_models, socket.assigns.sort_by)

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

  @impl true
  def handle_event("filter_category", %{"category" => category}, socket) do
    filtered_models = apply_filters(socket.assigns.models, category, socket.assigns.selected_framework, socket.assigns.selected_license, socket.assigns.query)
    sorted_models = apply_sorting(filtered_models, socket.assigns.sort_by)
    
    {:noreply, assign(socket, selected_category: category, filtered_models: sorted_models)}
  end

  @impl true
  def handle_event("filter_framework", %{"framework" => framework}, socket) do
    filtered_models = apply_filters(socket.assigns.models, socket.assigns.selected_category, framework, socket.assigns.selected_license, socket.assigns.query)
    sorted_models = apply_sorting(filtered_models, socket.assigns.sort_by)
    
    {:noreply, assign(socket, selected_framework: framework, filtered_models: sorted_models)}
  end

  @impl true
  def handle_event("filter_license", %{"license" => license}, socket) do
    filtered_models = apply_filters(socket.assigns.models, socket.assigns.selected_category, socket.assigns.selected_framework, license, socket.assigns.query)
    sorted_models = apply_sorting(filtered_models, socket.assigns.sort_by)
    
    {:noreply, assign(socket, selected_license: license, filtered_models: sorted_models)}
  end

  # Helper function to apply filters
  defp apply_filters(models, category, framework, license, query) do
    models
    |> filter_by_category(category)
    |> filter_by_framework(framework)
    |> filter_by_license(license)
    |> filter_by_query(query)
  end

  defp filter_by_category(models, "all"), do: models
  defp filter_by_category(models, category), do: Enum.filter(models, &(&1.category == category))

  defp filter_by_framework(models, "all"), do: models
  defp filter_by_framework(models, framework), do: Enum.filter(models, &(&1.framework == framework))

  defp filter_by_license(models, "all"), do: models
  defp filter_by_license(models, license), do: Enum.filter(models, &(&1.license == license))

  defp filter_by_query(models, ""), do: models
  defp filter_by_query(models, query) do
    Enum.filter(models, fn m ->
      String.contains?(String.downcase(m.name), query) or
        String.contains?(String.downcase(m.provider.name), query) or
        String.contains?(String.downcase(m.author || ""), query) or
        Enum.any?(m.tags || [], &String.contains?(String.downcase(&1), query))
    end)
  end

  # Helper function to apply sorting based on the sort_by parameter
  defp apply_sorting(models, sort_by) do
    model_ids = Enum.map(models, fn model -> model.id end)
    
    case sort_by do
      "ranking" -> Models.list_models_by_ranking() |> Enum.filter(fn model -> model.id in model_ids end)
      "usage" -> Models.list_models_by_usage() |> Enum.filter(fn model -> model.id in model_ids end)
      "rating" -> Models.list_models_by_rating() |> Enum.filter(fn model -> model.id in model_ids end)
      "popularity" -> Models.list_models_by_popularity() |> Enum.filter(fn model -> model.id in model_ids end)
      "downloads" -> Enum.sort_by(models, &Models.get_model_total_downloads(&1.id), :desc)
      "size" -> Enum.sort_by(models, &(&1.total_size || 0), :asc)
      "newest" -> Enum.sort_by(models, &(&1.inserted_at), :desc)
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
            <.link navigate={~p"/models"} class="text-yellow-600 font-semibold transition-colors relative group">
              Models
              <span class="absolute -bottom-1 left-0 w-full h-0.5 bg-gradient-to-r from-yellow-500 to-amber-500"></span>
            </.link>
            <.link navigate={~p"/models/ranking"} class="text-base-content/70 hover:text-base-content transition-colors relative group">
              Rankings
              <span class="absolute -bottom-1 left-0 w-0 h-0.5 bg-gradient-to-r from-yellow-500 to-amber-500 group-hover:w-full transition-all duration-300"></span>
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
            <.link navigate={~p"/models"} class="text-yellow-600 font-semibold py-2">Models</.link>
            <.link navigate={~p"/models/ranking"} class="text-base-content/70 hover:text-base-content transition-colors py-2">Rankings</.link>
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
          <span class="text-base-content">Models</span>
        </div>
        
        <!-- Page Header -->
        <div class="flex flex-col lg:flex-row lg:items-center lg:justify-between gap-6">
          <div>
            <h1 class="text-4xl lg:text-5xl font-black mb-3">
              <span class="bg-gradient-to-r from-yellow-500 via-amber-500 to-orange-500 bg-clip-text text-transparent">
                AI Model Library
              </span>
            </h1>
            <p class="text-lg text-base-content/70 max-w-2xl">
              Download and use our curated collection of AI models. Each model comes with multiple versions, documentation, and examples.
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
                {format_number(Enum.sum(Enum.map(@models, & Models.get_model_total_downloads(&1.id))))}
              </div>
              <div class="text-sm text-base-content/60">Total Downloads</div>
            </div>
            <div class="text-center">
              <div class="text-2xl font-bold text-blue-600">
                {format_number(Enum.sum(Enum.map(@models, & &1.total_size || 0)) / 1_000_000_000 |> Float.round(1))}GB
              </div>
              <div class="text-sm text-base-content/60">Total Size</div>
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
                  class="w-full pl-10 pr-12 py-4 rounded-xl bg-base-200 border border-base-content/10 focus:border-yellow-500/50 focus:ring-2 focus:ring-yellow-500/20 transition-all duration-300 placeholder-base-content/40 text-base touch-manipulation"
                />
                <div :if={@query != ""} class="absolute inset-y-0 right-0 pr-3 flex items-center">
                  <button 
                    type="button" 
                    phx-click="search" 
                    phx-value-q="" 
                    class="min-h-[44px] min-w-[44px] p-2 text-base-content/40 hover:text-base-content active:text-base-content/60 transition-colors rounded-lg hover:bg-base-300/50 touch-manipulation"
                    title="Clear search"
                  >
                    <.icon name="hero-x-mark" class="size-5" />
                  </button>
                </div>
              </div>
            </form>
            
            <!-- Filters and Sort -->
            <div class="flex flex-col lg:flex-row lg:items-center gap-4">
              <!-- Category Filters -->
              <div class="flex items-center gap-3">
                <span class="text-sm text-base-content/60 mr-2">Category:</span>
                <select 
                  phx-change="filter_category" 
                  name="category"
                  class="min-h-[44px] px-3 py-2 text-sm rounded-lg bg-base-200 border border-base-content/10 focus:border-yellow-500/50 focus:ring-2 focus:ring-yellow-500/20 transition-all duration-300"
                >
                  <option value="all" selected={@selected_category == "all"}>All Categories</option>
                  <option value="text-to-image" selected={@selected_category == "text-to-image"}>Text-to-Image</option>
                  <option value="image-to-image" selected={@selected_category == "image-to-image"}>Image-to-Image</option>
                  <option value="text-generation" selected={@selected_category == "text-generation"}>Text Generation</option>
                  <option value="image-classification" selected={@selected_category == "image-classification"}>Image Classification</option>
                  <option value="object-detection" selected={@selected_category == "object-detection"}>Object Detection</option>
                </select>
              </div>
              
              <!-- Framework Filters -->
              <div class="flex items-center gap-3">
                <span class="text-sm text-base-content/60 mr-2">Framework:</span>
                <select 
                  phx-change="filter_framework" 
                  name="framework"
                  class="min-h-[44px] px-3 py-2 text-sm rounded-lg bg-base-200 border border-base-content/10 focus:border-yellow-500/50 focus:ring-2 focus:ring-yellow-500/20 transition-all duration-300"
                >
                  <option value="all" selected={@selected_framework == "all"}>All Frameworks</option>
                  <option value="pytorch" selected={@selected_framework == "pytorch"}>PyTorch</option>
                  <option value="tensorflow" selected={@selected_framework == "tensorflow"}>TensorFlow</option>
                  <option value="onnx" selected={@selected_framework == "onnx"}>ONNX</option>
                  <option value="huggingface" selected={@selected_framework == "huggingface"}>Hugging Face</option>
                </select>
              </div>
              
              <!-- License Filters -->
              <div class="flex items-center gap-3">
                <span class="text-sm text-base-content/60 mr-2">License:</span>
                <select 
                  phx-change="filter_license" 
                  name="license"
                  class="min-h-[44px] px-3 py-2 text-sm rounded-lg bg-base-200 border border-base-content/10 focus:border-yellow-500/50 focus:ring-2 focus:ring-yellow-500/20 transition-all duration-300"
                >
                  <option value="all" selected={@selected_license == "all"}>All Licenses</option>
                  <option value="MIT" selected={@selected_license == "MIT"}>MIT</option>
                  <option value="Apache-2.0" selected={@selected_license == "Apache-2.0"}>Apache 2.0</option>
                  <option value="Commercial" selected={@selected_license == "Commercial"}>Commercial</option>
                </select>
              </div>
              
              <!-- Sort Options -->
              <div class="flex items-center gap-3">
                <span class="text-sm text-base-content/60 mr-2">Sort by:</span>
                <button 
                  phx-click="sort" 
                  phx-value-sort_by="ranking"
                  class={[
                    "min-h-[44px] px-4 py-2.5 text-sm rounded-lg transition-colors flex items-center gap-2 touch-manipulation",
                    if(@sort_by == "ranking", do: "bg-yellow-500 text-white", else: "bg-base-200 hover:bg-base-300 active:bg-base-400")
                  ]}
                >
                  <.icon name="hero-trophy" class="size-4" />
                  Ranking
                </button>
                <button 
                  phx-click="sort" 
                  phx-value-sort_by="usage"
                  class={[
                    "min-h-[44px] px-4 py-2.5 text-sm rounded-lg transition-colors flex items-center gap-2 touch-manipulation",
                    if(@sort_by == "usage", do: "bg-yellow-500 text-white", else: "bg-base-200 hover:bg-base-300 active:bg-base-400")
                  ]}
                >
                  <.icon name="hero-chart-bar" class="size-4" />
                  Usage
                </button>
                <button 
                  phx-click="sort" 
                  phx-value-sort_by="rating"
                  class={[
                    "min-h-[44px] px-4 py-2.5 text-sm rounded-lg transition-colors flex items-center gap-2 touch-manipulation",
                    if(@sort_by == "rating", do: "bg-yellow-500 text-white", else: "bg-base-200 hover:bg-base-300 active:bg-base-400")
                  ]}
                >
                  <.icon name="hero-star" class="size-4" />
                  Rating
                </button>
                <button 
                  phx-click="sort" 
                  phx-value-sort_by="downloads"
                  class={[
                    "min-h-[44px] px-4 py-2.5 text-sm rounded-lg transition-colors flex items-center gap-2 touch-manipulation",
                    if(@sort_by == "downloads", do: "bg-yellow-500 text-white", else: "bg-base-200 hover:bg-base-300 active:bg-base-400")
                  ]}
                >
                  <.icon name="hero-arrow-down-tray" class="size-4" />
                  Downloads
                </button>
                <button 
                  phx-click="sort" 
                  phx-value-sort_by="size"
                  class={[
                    "min-h-[44px] px-4 py-2.5 text-sm rounded-lg transition-colors flex items-center gap-2 touch-manipulation",
                    if(@sort_by == "size", do: "bg-yellow-500 text-white", else: "bg-base-200 hover:bg-base-300 active:bg-base-400")
                  ]}
                >
                  <.icon name="hero-archive-box" class="size-4" />
                  Size
                </button>
                <button 
                  phx-click="sort" 
                  phx-value-sort_by="newest"
                  class={[
                    "min-h-[44px] px-4 py-2.5 text-sm rounded-lg transition-colors flex items-center gap-2 touch-manipulation",
                    if(@sort_by == "newest", do: "bg-yellow-500 text-white", else: "bg-base-200 hover:bg-base-300 active:bg-base-400")
                  ]}
                >
                  <.icon name="hero-clock" class="size-4" />
                  Newest
                </button>
              </div>
            </div>
          </div>
        </div>


        <!-- Models Grid -->
        <div class="grid gap-8 sm:grid-cols-2 lg:grid-cols-3 xl:grid-cols-4">
          <div :for={m <- @filtered_models} class="group">
            <!-- Enhanced Model Card with Image -->
            <div class="relative rounded-2xl bg-gradient-to-br from-base-200 to-base-300 hover:from-base-300 hover:to-base-400 transition-all duration-500 hover:shadow-2xl hover:-translate-y-2 border border-base-content/5 h-full flex flex-col overflow-hidden cursor-pointer transform hover:scale-[1.02] active:scale-[0.98] touch-manipulation">
              <!-- Animated Background Pattern -->
              <div class="absolute inset-0 opacity-0 group-hover:opacity-100 transition-opacity duration-700">
                <div class="absolute inset-0 bg-[url('data:image/svg+xml,%3Csvg%20width%3D%2260%22%20height%3D%2260%22%20viewBox%3D%220%200%2060%2060%22%20xmlns%3D%22http%3A//www.w3.org/2000/svg%22%3E%3Cg%20fill%3D%22none%22%20fill-rule%3D%22evenodd%22%3E%3Cg%20fill%3D%22%239C92AC%22%20fill-opacity%3D%220.03%22%3E%3Ccircle%20cx%3D%2230%22%20cy%3D%2230%22%20r%3D%224%22/%3E%3C/g%3E%3C/g%3E%3C/svg%3E')] animate-pulse"></div>
              </div>
              
              <!-- Hover Overlay with Gradient -->
              <div class="absolute inset-0 rounded-2xl bg-gradient-to-br from-yellow-400/5 to-amber-500/5 opacity-0 group-hover:opacity-100 transition-all duration-500"></div>
              <div class="absolute inset-0 rounded-2xl bg-gradient-to-t from-yellow-500/10 via-transparent to-amber-400/5 opacity-0 group-hover:opacity-100 transition-all duration-500"></div>
              
              <!-- Floating Elements -->
              <div class="absolute -top-4 -right-4 w-8 h-8 bg-gradient-to-br from-yellow-400/20 to-amber-500/20 rounded-full opacity-0 group-hover:opacity-100 group-hover:animate-ping transition-all duration-500 delay-200"></div>
              <div class="absolute -bottom-2 -left-2 w-6 h-6 bg-gradient-to-br from-amber-400/15 to-orange-500/15 rounded-full opacity-0 group-hover:opacity-100 group-hover:animate-pulse transition-all duration-500 delay-300"></div>
              
              <!-- Model Image Example -->
              <div class="relative h-52 bg-gradient-to-br from-base-300 via-base-400 to-base-500 overflow-hidden">
                <!-- Animated Background -->
                <div class="absolute inset-0 bg-gradient-to-br from-yellow-400/10 via-amber-500/5 to-orange-500/10 opacity-0 group-hover:opacity-100 transition-opacity duration-700"></div>
                
                <!-- Placeholder/Example Image -->
                <div class="absolute inset-0 flex items-center justify-center">
                  <div class="text-7xl opacity-40 group-hover:opacity-60 group-hover:scale-110 transition-all duration-500">
                    <%= case String.downcase(m.provider.name) do %>
                      <% "openai" -> %>
                        <div class="text-center">
                          <div class="text-7xl mb-3 group-hover:animate-bounce">🎭</div>
                          <div class="text-sm text-base-content/50 font-semibold group-hover:text-base-content/70 transition-colors duration-300">Artistic & Creative</div>
                        </div>
                      <% "stability" -> %>
                        <div class="text-center">
                          <div class="text-7xl mb-3 group-hover:animate-pulse">⚡</div>
                          <div class="text-sm text-base-content/50 font-semibold group-hover:text-base-content/70 transition-colors duration-300">Fast & Reliable</div>
                        </div>
                      <% "black forest labs" -> %>
                        <div class="text-center">
                          <div class="text-7xl mb-3 group-hover:animate-pulse">🌲</div>
                          <div class="text-sm text-base-content/50 font-semibold group-hover:text-base-content/70 transition-colors duration-300">Nature & Fantasy</div>
                        </div>
                      <% "playground ai" -> %>
                        <div class="text-center">
                          <div class="text-7xl mb-3 group-hover:animate-bounce">🎮</div>
                          <div class="text-sm text-base-content/50 font-semibold group-hover:text-base-content/70 transition-colors duration-300">Playful & Fun</div>
                        </div>
                      <% _ -> %>
                        <div class="text-center">
                          <div class="text-7xl mb-3 group-hover:animate-spin">🎨</div>
                          <div class="text-sm text-base-content/50 font-semibold group-hover:text-base-content/70 transition-colors duration-300">AI Generated</div>
                        </div>
                    <% end %>
                  </div>
                </div>
                
                <!-- Enhanced Gradient Overlay -->
                <div class="absolute inset-0 bg-gradient-to-t from-base-200/90 via-base-200/20 to-transparent"></div>
                <div class="absolute inset-0 bg-gradient-to-br from-yellow-400/5 via-transparent to-amber-500/5 opacity-0 group-hover:opacity-100 transition-opacity duration-500"></div>
                
                <!-- Action Buttons -->
                <div class="absolute top-4 right-4 flex items-center gap-3 opacity-0 group-hover:opacity-100 transition-all duration-300 transform translate-y-2 group-hover:translate-y-0">
                  <!-- Like Button -->
                  <button 
                    phx-click="like_model" 
                    phx-value-model_id={m.id}
                    class="min-h-[44px] min-w-[44px] p-3 rounded-full bg-base-100/95 backdrop-blur-md hover:bg-base-100 active:bg-base-200 transition-all duration-300 transform hover:scale-110 active:scale-95 hover:shadow-lg group/btn touch-manipulation"
                    title="Like this model"
                  >
                    <.icon name="hero-heart" class="size-5 text-base-content/60 group-hover/btn:text-red-500 transition-all duration-300 group-hover/btn:scale-110" />
                  </button>
                  
                  <!-- Bookmark Button -->
                  <button 
                    phx-click="bookmark_model" 
                    phx-value-model_id={m.id}
                    class="min-h-[44px] min-w-[44px] p-3 rounded-full bg-base-100/95 backdrop-blur-md hover:bg-base-100 active:bg-base-200 transition-all duration-300 transform hover:scale-110 active:scale-95 hover:shadow-lg group/btn touch-manipulation"
                    title="Bookmark this model"
                  >
                    <.icon name="hero-bookmark" class="size-5 text-base-content/60 group-hover/btn:text-yellow-500 transition-all duration-300 group-hover/btn:scale-110" />
                  </button>
                  
                  <!-- Status Indicator -->
                  <div class="w-3 h-3 bg-green-500 rounded-full animate-pulse shadow-lg"></div>
                </div>
              </div>
              
              <!-- Card Content -->
              <div class="relative z-10 flex flex-col flex-grow p-6 pt-8">
                <!-- Model Header -->
                <div class="mb-5">
                  <h3 class="font-black text-xl group-hover:text-yellow-600 dark:group-hover:text-yellow-400 transition-colors duration-300 mb-2 leading-tight">
                    <.link navigate={~p"/models/#{m.slug}"} class="hover:underline">
                      {m.name}
                    </.link>
                  </h3>
                  <p class="text-sm text-base-content/60 font-medium">
                    {m.provider.name}
                  </p>
                </div>
                
                <!-- Model Details -->
                <div class="flex-grow mb-5">
                  <!-- Ranking Badge -->
                  <div class="mb-3">
                    <div class={[
                      "inline-flex items-center gap-1.5 px-2.5 py-1 rounded-full text-xs font-bold",
                      case Models.get_model_rank(m.id) do
                        1 -> "bg-gradient-to-r from-yellow-400 to-amber-500 text-white"
                        2 -> "bg-gradient-to-r from-gray-300 to-gray-400 text-white"
                        3 -> "bg-gradient-to-r from-amber-600 to-orange-500 text-white"
                        rank when rank <= 5 -> "bg-gradient-to-r from-blue-400 to-blue-500 text-white"
                        _ -> "bg-base-200 text-base-content/70"
                      end
                    ]}>
                      <.icon name="hero-trophy" class="size-3" />
                      <span>#{Models.get_model_rank(m.id) || "N/A"}</span>
                    </div>
                  </div>
                  
                  <!-- Model Metadata -->
                  <div class="space-y-2 mb-4">
                    <div class="flex items-center justify-between text-xs">
                      <span class="text-base-content/60">Framework:</span>
                      <span class="font-semibold flex items-center gap-1">
                        {Dreamapi.Models.Model.framework_icon(m.framework)}
                        {m.framework}
                      </span>
                    </div>
                    <div class="flex items-center justify-between text-xs">
                      <span class="text-base-content/60">Size:</span>
                      <span class="font-semibold">{Dreamapi.Models.Model.format_total_size(m.total_size || 0)}</span>
                    </div>
                    <div class="flex items-center justify-between text-xs">
                      <span class="text-base-content/60">License:</span>
                      <span class="font-semibold">{m.license}</span>
                    </div>
                    <div class="flex items-center justify-between text-xs">
                      <span class="text-base-content/60">Downloads:</span>
                      <span class="font-semibold text-green-600">{format_number(Models.get_model_total_downloads(m.id))}</span>
                    </div>
                  </div>
                  
                  <!-- Tags -->
                  <div :if={length(m.tags || []) > 0} class="flex flex-wrap gap-1 mb-4">
                    <span :for={tag <- Enum.take(m.tags || [], 3)} class="px-2 py-1 rounded-full bg-base-200/50 text-xs font-medium">
                      #{tag}
                    </span>
                  </div>
                </div>
                
                <!-- Horizontal Separator -->
                <div class="mt-auto mb-4">
                  <div class="relative">
                    <div class="absolute inset-0 flex items-center">
                      <div class="w-full border-t border-base-content/10"></div>
                    </div>
                    <div class="relative flex justify-center">
                      <div class="px-3 py-1 bg-base-200 rounded-full">
                        <div class="w-2 h-2 bg-gradient-to-r from-yellow-400 to-amber-500 rounded-full animate-pulse"></div>
                      </div>
                    </div>
                  </div>
                </div>
                
                <!-- Enhanced CTA Button -->
                <div class="flex justify-center">
                  <.button 
                    navigate={~p"/models/#{m.slug}/download"} 
                    variant="primary" 
                    class="min-h-[48px] py-3 px-6 rounded-lg text-sm font-bold touch-manipulation"
                  >
                    <span class="flex items-center gap-2">
                      Download Model
                      <.icon name="hero-arrow-down-tray" class="size-4" />
                    </span>
                  </.button>
                </div>
              </div>
            </div>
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
            class="btn btn-primary min-h-[48px] px-8 py-3 rounded-lg text-base font-semibold touch-manipulation"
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
              The unified platform for AI model hosting and downloads. Bringing together the world's best models under one roof.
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
