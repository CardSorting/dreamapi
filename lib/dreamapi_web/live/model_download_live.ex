defmodule DreamapiWeb.ModelDownloadLive do
  use DreamapiWeb, :live_view

  alias Dreamapi.Models

  @impl true
  def mount(%{"slug" => slug}, _session, socket) do
    try do
      model = Models.get_model_with_files!(slug)
      latest_version = get_latest_version(model)
      
      if latest_version == nil do
        {:ok, 
         socket
         |> put_flash(:error, "No versions available for this model")
         |> redirect(to: ~p"/models")}
      else
        download_stats = Models.get_model_download_stats(model.id)
        total_downloads = Models.get_model_total_downloads(model.id)

        {:ok,
         assign(socket,
           model: model,
           latest_version: latest_version,
           selected_version: latest_version,
           download_stats: download_stats,
           total_downloads: total_downloads,
           show_all_versions: false
         )}
      end
    rescue
      Ecto.NoResultsError ->
        {:ok, 
         socket
         |> put_flash(:error, "Model not found")
         |> redirect(to: ~p"/models")}
    end
  end

  @impl true
  def handle_event("select_version", %{"version_id" => version_id}, socket) do
    version = Enum.find(socket.assigns.model.model_versions, &(&1.id == String.to_integer(version_id)))
    
    {:noreply, assign(socket, selected_version: version)}
  end

  @impl true
  def handle_event("toggle_versions", _params, socket) do
    {:noreply, assign(socket, show_all_versions: !socket.assigns.show_all_versions)}
  end

  @impl true
  def handle_event("download_file", %{"file_id" => file_id}, socket) do
    file = Models.get_model_file!(String.to_integer(file_id))
    
    # Record download attempt
    Models.record_download(%{
      model_id: socket.assigns.model.id,
      model_version_id: file.model_version_id,
      model_file_id: file.id,
      user_identifier: "web_user",
      download_type: "single_file",
      file_size: file.file_size,
      is_complete: true
    })

    # Increment download count
    Models.increment_model_file_download_count(file.id)

    {:noreply, 
     socket
     |> put_flash(:info, "Download started for #{file.original_filename}")
     |> push_navigate(to: ~p"/models/#{socket.assigns.model.slug}")}
  end

  @impl true
  def handle_event("download_all", %{"version_id" => version_id}, socket) do
    version = Enum.find(socket.assigns.model.model_versions, &(&1.id == String.to_integer(version_id)))
    
    # Record download attempt
    Models.record_download(%{
      model_id: socket.assigns.model.id,
      model_version_id: version.id,
      user_identifier: "web_user",
      download_type: "all",
      file_size: version.model_size,
      is_complete: true
    })

    {:noreply,
     socket
     |> put_flash(:info, "Download started for #{socket.assigns.model.name} v#{version.version}")
     |> push_navigate(to: ~p"/models/#{socket.assigns.model.slug}")}
  end

  # Helper functions

  defp get_latest_version(model) do
    Enum.find(model.model_versions, &(&1.is_latest)) || List.first(model.model_versions)
  end

  defp format_file_size(size) when is_integer(size) do
    cond do
      size >= 1_000_000_000 -> "#{Float.round(size / 1_000_000_000, 1)} GB"
      size >= 1_000_000 -> "#{Float.round(size / 1_000_000, 1)} MB"
      size >= 1_000 -> "#{Float.round(size / 1_000, 1)} KB"
      true -> "#{size} B"
    end
  end

  defp format_download_count(count) when is_integer(count) do
    cond do
      count >= 1_000_000 -> "#{Float.round(count / 1_000_000, 1)}M"
      count >= 1_000 -> "#{Float.round(count / 1_000, 1)}k"
      true -> "#{count}"
    end
  end

  defp get_file_icon(file_type) do
    case file_type do
      "model" -> "🤖"
      "weights" -> "⚖️"
      "config" -> "⚙️"
      "readme" -> "📖"
      "example" -> "💡"
      "tokenizer" -> "🔤"
      "vocab" -> "📚"
      _ -> "📄"
    end
  end

  defp get_version_badge_color(version) do
    cond do
      version.is_stable -> "green"
      String.contains?(version.version, "beta") -> "yellow"
      String.contains?(version.version, "alpha") -> "red"
      String.contains?(version.version, "rc") -> "blue"
      true -> "gray"
    end
  end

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
            <.link navigate={~p"/"} class="text-base-content/70 hover:text-base-content transition-colors relative group">
              Home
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
          </div>
          
          <!-- Desktop CTA Buttons -->
          <div class="hidden md:flex items-center gap-3">
            <.button navigate={~p"/models"} class="btn-enhanced h-10 px-4 flex items-center justify-center">Browse Models</.button>
          </div>
          
          <!-- Mobile Menu Button -->
          <button class="md:hidden p-2 rounded-lg hover:bg-base-200 transition-colors" phx-click={JS.toggle(to: "#mobile-menu")}>
            <.icon name="hero-bars-3" class="size-6" />
          </button>
        </div>
        
        <!-- Mobile Menu -->
        <div id="mobile-menu" class="hidden md:hidden mt-4 pb-4 border-t border-base-300">
          <div class="flex flex-col gap-4 pt-4">
            <.link navigate={~p"/"} class="text-base-content/70 hover:text-base-content transition-colors py-2">Home</.link>
            <.link navigate={~p"/models"} class="text-yellow-600 font-semibold py-2">Models</.link>
            <.link navigate={~p"/models/ranking"} class="text-base-content/70 hover:text-base-content transition-colors py-2">Rankings</.link>
            <div class="flex flex-col gap-3 pt-2">
              <.button navigate={~p"/models"} class="btn-enhanced h-12 flex items-center justify-center">Browse Models</.button>
            </div>
          </div>
        </div>
      </div>
    </nav>

    <!-- Model Header -->
    <section class="bg-gradient-to-br from-base-100 to-base-200 border-b border-base-300">
      <div class="mx-auto max-w-7xl px-6 py-12">
        <!-- Breadcrumb -->
        <div class="flex items-center gap-2 mb-6 text-sm text-base-content/60">
          <.link navigate={~p"/"} class="hover:text-base-content transition-colors">Home</.link>
          <span>/</span>
          <.link navigate={~p"/models"} class="hover:text-base-content transition-colors">Models</.link>
          <span>/</span>
          <span class="text-base-content">{@model.name}</span>
        </div>
        
        <!-- Model Info -->
        <div class="grid gap-8 lg:grid-cols-3">
          <div class="lg:col-span-2">
            <div class="flex items-start gap-4 mb-6">
              <div class="text-6xl">{Dreamapi.Models.Model.category_icon(@model.category)}</div>
              <div class="flex-1">
                <h1 class="text-4xl lg:text-5xl font-black mb-3">
                  <span class="bg-gradient-to-r from-yellow-500 via-amber-500 to-orange-500 bg-clip-text text-transparent">
                    {@model.name}
                  </span>
                </h1>
                <p class="text-lg text-base-content/70 mb-4">{@model.notes}</p>
                
                <!-- Model Metadata -->
                <div class="flex flex-wrap items-center gap-4 mb-6">
                  <div class="flex items-center gap-2 px-3 py-1 rounded-full bg-base-200">
                    <span class="text-sm">{Dreamapi.Models.Model.framework_icon(@model.framework)}</span>
                    <span class="text-sm font-semibold">{@model.framework}</span>
                  </div>
                  
                  <div class="flex items-center gap-2 px-3 py-1 rounded-full bg-base-200">
                    <span class="text-sm">📦</span>
                    <span class="text-sm font-semibold">{@model.model_format}</span>
                  </div>
                  
                  <div class="flex items-center gap-2 px-3 py-1 rounded-full bg-base-200">
                    <span class="text-sm">📏</span>
                    <span class="text-sm font-semibold">{Dreamapi.Models.Model.format_total_size(@model.total_size)}</span>
                  </div>
                  
                  <div class="flex items-center gap-2 px-3 py-1 rounded-full bg-base-200">
                    <span class="text-sm">📄</span>
                    <span class="text-sm font-semibold">{@model.license}</span>
                  </div>
                  
                  <div class="flex items-center gap-2 px-3 py-1 rounded-full bg-base-200">
                    <span class="text-sm">👤</span>
                    <span class="text-sm font-semibold">{@model.author}</span>
                  </div>
                </div>
                
                <!-- Tags -->
                <div :if={length(@model.tags) > 0} class="flex flex-wrap gap-2 mb-6">
                  <span :for={tag <- @model.tags} class="px-3 py-1 rounded-full bg-gradient-to-r from-yellow-400/20 to-amber-500/20 border border-yellow-400/30 text-sm font-medium">
                    #{tag}
                  </span>
                </div>
              </div>
            </div>
          </div>
          
          <!-- Download Stats -->
          <div class="lg:col-span-1">
            <div class="bg-gradient-to-br from-base-200 to-base-300 rounded-2xl p-6 border border-base-content/5">
              <h3 class="text-xl font-bold mb-4">Download Statistics</h3>
              
              <div class="space-y-4">
                <div class="flex items-center justify-between">
                  <span class="text-base-content/70">Total Downloads</span>
                  <span class="font-bold text-2xl text-yellow-600">{format_download_count(@total_downloads)}</span>
                </div>
                
                <div class="flex items-center justify-between">
                  <span class="text-base-content/70">This Month</span>
                  <span class="font-semibold text-lg">{format_download_count(@download_stats.total_downloads)}</span>
                </div>
                
                <div class="flex items-center justify-between">
                  <span class="text-base-content/70">Success Rate</span>
                  <span class="font-semibold text-lg text-green-600">
                    {Float.round(@download_stats.successful_downloads / max(@download_stats.total_downloads, 1) * 100, 1)}%
                  </span>
                </div>
                
                <div class="flex items-center justify-between">
                  <span class="text-base-content/70">Avg Speed</span>
                  <span class="font-semibold text-lg">
                    {if @download_stats.avg_download_speed, do: "#{Float.round(@download_stats.avg_download_speed / 1_000_000, 1)} MB/s", else: "N/A"}
                  </span>
                </div>
              </div>
            </div>
          </div>
        </div>
      </div>
    </section>

    <!-- Version Selection -->
    <section class="py-8 bg-base-100">
      <div class="mx-auto max-w-7xl px-6">
        <div class="flex items-center justify-between mb-6">
          <h2 class="text-2xl font-bold">Available Versions</h2>
          <button 
            phx-click="toggle_versions" 
            class="btn btn-outline btn-sm"
          >
            {if @show_all_versions, do: "Show Less", else: "Show All"}
          </button>
        </div>
        
        <div class="grid gap-4 sm:grid-cols-2 lg:grid-cols-3">
          <div :for={version <- (@show_all_versions && @model.model_versions || [@latest_version])} class="group">
            <div class={[
              "relative rounded-xl border-2 p-6 transition-all duration-300 cursor-pointer",
              if(version.id == @selected_version.id, 
                do: "border-yellow-500 bg-gradient-to-br from-yellow-50 to-amber-50 dark:from-yellow-900/20 dark:to-amber-900/20", 
                else: "border-base-300 hover:border-yellow-400 hover:bg-base-200"
              )
            ]} phx-click="select_version" phx-value-version_id={version.id}>
              
              <!-- Version Badge -->
              <div class="flex items-center justify-between mb-4">
                <div class={[
                  "px-3 py-1 rounded-full text-sm font-bold",
                  case get_version_badge_color(version) do
                    "green" -> "bg-green-500 text-white"
                    "yellow" -> "bg-yellow-500 text-white"
                    "red" -> "bg-red-500 text-white"
                    "blue" -> "bg-blue-500 text-white"
                    _ -> "bg-gray-500 text-white"
                  end
                ]}>
                  {version.version}
                </div>
                
                <div :if={version.is_latest} class="px-2 py-1 rounded-full bg-gradient-to-r from-yellow-400 to-amber-500 text-white text-xs font-bold">
                  Latest
                </div>
              </div>
              
              <!-- Version Info -->
              <div class="space-y-2">
                <p class="text-sm text-base-content/70 line-clamp-2">{version.description}</p>
                
                <div class="flex items-center justify-between text-sm">
                  <span class="text-base-content/60">Size</span>
                  <span class="font-semibold">{Dreamapi.Models.ModelVersion.format_model_size(version.model_size)}</span>
                </div>
                
                <div class="flex items-center justify-between text-sm">
                  <span class="text-base-content/60">Downloads</span>
                  <span class="font-semibold">{format_download_count(version.download_count)}</span>
                </div>
                
                <div class="flex items-center justify-between text-sm">
                  <span class="text-base-content/60">Released</span>
                  <span class="font-semibold">
                    {if version.release_date, do: Calendar.strftime(version.release_date, "%b %d, %Y"), else: "N/A"}
                  </span>
                </div>
              </div>
              
              <!-- Download Button -->
              <div class="mt-4">
                <.button 
                  phx-click="download_all" 
                  phx-value-version_id={version.id}
                  variant="primary" 
                  class="w-full"
                >
                  Download All Files
                </.button>
              </div>
            </div>
          </div>
        </div>
      </div>
    </section>

    <!-- Files List -->
    <section class="py-8 bg-base-200">
      <div class="mx-auto max-w-7xl px-6">
        <h2 class="text-2xl font-bold mb-6">Files in {@selected_version.version}</h2>
        
        <div class="bg-base-100 rounded-2xl border border-base-content/5 overflow-hidden">
          <div class="overflow-x-auto">
            <table class="w-full">
              <thead class="bg-base-200">
                <tr>
                  <th class="px-6 py-4 text-left text-sm font-semibold text-base-content/70">File</th>
                  <th class="px-6 py-4 text-left text-sm font-semibold text-base-content/70">Type</th>
                  <th class="px-6 py-4 text-left text-sm font-semibold text-base-content/70">Size</th>
                  <th class="px-6 py-4 text-left text-sm font-semibold text-base-content/70">Downloads</th>
                  <th class="px-6 py-4 text-left text-sm font-semibold text-base-content/70">Actions</th>
                </tr>
              </thead>
              <tbody class="divide-y divide-base-content/5">
                <tr :for={file <- Models.list_model_files(@selected_version.id)} class="hover:bg-base-50 transition-colors">
                  <td class="px-6 py-4">
                    <div class="flex items-center gap-3">
                      <span class="text-2xl">{get_file_icon(file.file_type)}</span>
                      <div>
                        <div class="font-semibold">{file.original_filename}</div>
                        <div class="text-sm text-base-content/60">{file.filename}</div>
                      </div>
                    </div>
                  </td>
                  <td class="px-6 py-4">
                    <span class="px-2 py-1 rounded-full bg-base-200 text-sm font-medium">
                      {file.file_type}
                    </span>
                  </td>
                  <td class="px-6 py-4 font-semibold">{format_file_size(file.file_size)}</td>
                  <td class="px-6 py-4">{format_download_count(file.download_count)}</td>
                  <td class="px-6 py-4">
                    <.button 
                      phx-click="download_file" 
                      phx-value-file_id={file.id}
                      variant="primary" 
                      class="btn-sm"
                    >
                      Download
                    </.button>
                  </td>
                </tr>
              </tbody>
            </table>
          </div>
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
              <li><.link navigate={~p"/models"} class="hover:text-base-content transition-colors">Models</.link></li>
              <li><.link navigate={~p"/models/ranking"} class="hover:text-base-content transition-colors">Rankings</.link></li>
              <li><a href="#" class="hover:text-base-content transition-colors">API</a></li>
            </ul>
          </div>
          
          <div>
            <h3 class="font-semibold mb-4">Resources</h3>
            <ul class="space-y-2 text-base-content/70">
              <li><a href="#" class="hover:text-base-content transition-colors">Documentation</a></li>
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
