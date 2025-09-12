defmodule DreamapiWeb.ModelPlaygroundLive do
  use DreamapiWeb, :live_view

  alias Dreamapi.Models

  @impl true
  def mount(%{"id" => id}, _session, socket) do
    model = Models.get_model(id)
    provider = if model, do: Models.get_provider!(model.provider_id), else: nil

    {:ok,
     assign(socket,
       model: model,
       provider: provider,
       prompt: "",
       params: %{ "size" => "1024x1024" },
       output: nil
     )}
  end

  @impl true
  def handle_event("run", %{"prompt" => prompt, "size" => size}, socket) do
    output = %{
      info: "Placeholder run; no provider hooked up",
      request: %{ model_id: socket.assigns.model && socket.assigns.model.id, prompt: prompt, size: size }
    }

    {:noreply, assign(socket, prompt: prompt, params: %{ "size" => size }, output: output)}
  end

  @impl true
  def handle_event("like_model", %{"model_id" => model_id}, socket) do
    # For now, just increment the like count locally
    # In a real app, this would make an API call to persist the like
    model = socket.assigns.model
    if model && model.id == String.to_integer(model_id) do
      updated_model = %{model | likes: (model.likes || 0) + 1}
      {:noreply, assign(socket, model: updated_model)}
    else
      {:noreply, socket}
    end
  end

  @impl true
  def render(assigns) do
    ~H"""
    <!-- Modern Header Section -->
    <section class="bg-gradient-to-br from-base-100 to-base-200 border-b border-base-300">
      <div class="mx-auto max-w-7xl px-6 py-12">
        <!-- Breadcrumb -->
        <div class="flex items-center gap-2 mb-6 text-sm text-base-content/60">
          <.link navigate={~p"/"} class="hover:text-base-content transition-colors">Home</.link>
          <span>/</span>
          <.link navigate={~p"/models"} class="hover:text-base-content transition-colors">Models</.link>
          <span>/</span>
          <span class="text-base-content">{@model && @model.name || "Unknown Model"}</span>
        </div>
        
        <!-- Model Header -->
        <div class="flex flex-col lg:flex-row lg:items-start lg:justify-between gap-8">
          <div class="flex-1">
            <div class="flex items-center gap-4 mb-4">
              <!-- Model Icon -->
              <div class="w-16 h-16 rounded-2xl bg-gradient-to-br from-yellow-400 via-amber-500 to-orange-500 flex items-center justify-center text-2xl font-black text-white shadow-lg">
                🎨
              </div>
              <div>
                <h1 class="text-4xl lg:text-5xl font-black mb-2">
                  <span class="bg-gradient-to-r from-yellow-500 via-amber-500 to-orange-500 bg-clip-text text-transparent">
                    {(@model && @model.name) || "Unknown Model"}
                  </span>
                </h1>
                <div class="flex items-center gap-4 text-lg text-base-content/70">
                  <span class="font-semibold">{@provider && @provider.name || "Unknown Provider"}</span>
                  <span>•</span>
                  <span>{@model && @model.kind || ""}</span>
                </div>
              </div>
            </div>
            
            <p :if={@model && @model.notes} class="text-lg text-base-content/80 max-w-3xl leading-relaxed">
              {@model.notes}
            </p>
          </div>
          
          <!-- Action Buttons -->
          <div class="flex flex-col sm:flex-row gap-3">
            <.button 
              navigate={~p"/models"} 
              class="min-h-[48px] px-6 py-3 rounded-xl font-bold transition-all duration-300"
            >
              <span class="flex items-center gap-2">
                <.icon name="hero-arrow-left" class="size-4" />
                Back to Models
              </span>
            </.button>
            <button 
              phx-click="like_model" 
              phx-value-model_id={@model && @model.id}
              class="min-h-[48px] px-6 py-3 rounded-xl font-bold transition-all duration-300 bg-red-500 hover:bg-red-600 text-white shadow-lg hover:shadow-xl"
            >
              <span class="flex items-center gap-2">
                <.icon name="hero-heart" class="size-4" />
                Like ({@model && @model.likes || 0})
              </span>
            </button>
          </div>
        </div>
      </div>
    </section>

    <!-- Main Content -->
    <div class="mx-auto max-w-7xl px-6 py-8">
      <!-- Stats Cards -->
      <div class="grid grid-cols-1 md:grid-cols-2 lg:grid-cols-4 gap-6 mb-8">
        <!-- Usage Stats -->
        <div class="bg-gradient-to-br from-base-100 to-base-200 rounded-2xl p-6 shadow-lg border border-base-content/10">
          <div class="flex items-center gap-4">
            <div class="w-12 h-12 rounded-xl bg-gradient-to-br from-blue-400 to-blue-500 flex items-center justify-center">
              <.icon name="hero-chart-bar" class="size-6 text-white" />
            </div>
            <div>
              <div class="text-2xl font-black text-base-content">{format_number(@model && @model.usage_count || 0)}</div>
              <div class="text-sm text-base-content/60 font-medium">Total Uses</div>
            </div>
          </div>
        </div>

        <!-- Weekly Usage -->
        <div class="bg-gradient-to-br from-base-100 to-base-200 rounded-2xl p-6 shadow-lg border border-base-content/10">
          <div class="flex items-center gap-4">
            <div class="w-12 h-12 rounded-xl bg-gradient-to-br from-green-400 to-green-500 flex items-center justify-center">
              <.icon name="hero-arrow-trending-up" class="size-6 text-white" />
            </div>
            <div>
              <div class="text-2xl font-black text-base-content">{format_number(@model && @model.weekly_usage || 0)}</div>
              <div class="text-sm text-base-content/60 font-medium">This Week</div>
            </div>
          </div>
        </div>

        <!-- Rating -->
        <div class="bg-gradient-to-br from-base-100 to-base-200 rounded-2xl p-6 shadow-lg border border-base-content/10">
          <div class="flex items-center gap-4">
            <div class="w-12 h-12 rounded-xl bg-gradient-to-br from-yellow-400 to-amber-500 flex items-center justify-center">
              <.icon name="hero-star" class="size-6 text-white" />
            </div>
            <div>
              <div class="text-2xl font-black text-base-content">{format_rating(@model && @model.rating || 0)}</div>
              <div class="text-sm text-base-content/60 font-medium">Rating</div>
            </div>
          </div>
        </div>

        <!-- Bookmarks -->
        <div class="bg-gradient-to-br from-base-100 to-base-200 rounded-2xl p-6 shadow-lg border border-base-content/10">
          <div class="flex items-center gap-4">
            <div class="w-12 h-12 rounded-xl bg-gradient-to-br from-purple-400 to-purple-500 flex items-center justify-center">
              <.icon name="hero-bookmark" class="size-6 text-white" />
            </div>
            <div>
              <div class="text-2xl font-black text-base-content">{@model && @model.bookmarks || 0}</div>
              <div class="text-sm text-base-content/60 font-medium">Bookmarks</div>
            </div>
          </div>
        </div>
      </div>

      <!-- Main Content Grid -->
      <div class="grid grid-cols-1 lg:grid-cols-3 gap-8">
        <!-- API Playground Section -->
        <div class="lg:col-span-2">
          <div class="bg-gradient-to-br from-base-100 to-base-200 rounded-2xl p-8 shadow-xl border border-base-content/10">
            <div class="flex items-center gap-3 mb-6">
              <div class="w-10 h-10 rounded-xl bg-gradient-to-br from-yellow-400 to-amber-500 flex items-center justify-center">
                <.icon name="hero-play" class="size-5 text-white" />
              </div>
              <h2 class="text-2xl font-black text-base-content">API Playground</h2>
            </div>
            
            <form phx-submit="run" class="space-y-6">
              <div>
                <label class="block text-sm font-bold text-base-content/80 mb-2">Prompt</label>
                <.input 
                  type="textarea" 
                  name="prompt" 
                  value={@prompt} 
                  placeholder="Describe what you want to generate... Be creative and detailed!" 
                  rows="6" 
                  class="w-full rounded-xl border-2 border-base-300 focus:border-yellow-500 transition-colors"
                />
              </div>
              
              <div class="grid grid-cols-1 sm:grid-cols-2 gap-4">
                <div>
                  <label class="block text-sm font-bold text-base-content/80 mb-2">Image Size</label>
                  <.input 
                    type="select" 
                    name="size" 
                    options={["256x256", "512x512", "1024x1024", "1792x1024", "1024x1792"]} 
                    value={@params["size"]} 
                    class="w-full rounded-xl border-2 border-base-300 focus:border-yellow-500 transition-colors"
                  />
                </div>
                <div class="flex items-end">
                  <.button 
                    type="submit" 
                    variant="primary" 
                    class="w-full min-h-[48px] py-3 px-6 rounded-xl text-base font-bold transition-all duration-300 btn-enhanced"
                  >
                    <span class="flex items-center justify-center gap-2">
                      <.icon name="hero-play" class="size-4" />
                      Generate Image
                    </span>
                  </.button>
                </div>
              </div>
            </form>
          </div>
        </div>

        <!-- Output Section -->
        <div class="lg:col-span-1">
          <div class="bg-gradient-to-br from-base-100 to-base-200 rounded-2xl p-8 shadow-xl border border-base-content/10 h-full">
            <div class="flex items-center gap-3 mb-6">
              <div class="w-10 h-10 rounded-xl bg-gradient-to-br from-green-400 to-green-500 flex items-center justify-center">
                <.icon name="hero-photo" class="size-5 text-white" />
              </div>
              <h2 class="text-2xl font-black text-base-content">Output</h2>
            </div>
            
            <div class="bg-base-300 rounded-xl p-6 min-h-[300px] flex items-center justify-center">
              <%= if @output do %>
                <div class="text-center">
                  <div class="w-16 h-16 rounded-xl bg-gradient-to-br from-green-400 to-green-500 flex items-center justify-center mx-auto mb-4">
                    <.icon name="hero-check" class="size-8 text-white" />
                  </div>
                  <h3 class="font-bold text-base-content mb-2">Generation Complete!</h3>
                  <p class="text-sm text-base-content/60">Check the console for detailed output</p>
                  <div class="mt-4 p-3 bg-base-200 rounded-lg">
                    <pre class="text-xs text-base-content/80 text-left"><%= inspect(@output, pretty: true, limit: :infinity) %></pre>
                  </div>
                </div>
              <% else %>
                <div class="text-center">
                  <div class="w-16 h-16 rounded-xl bg-gradient-to-br from-base-300 to-base-400 flex items-center justify-center mx-auto mb-4">
                    <.icon name="hero-photo" class="size-8 text-base-content/40" />
                  </div>
                  <h3 class="font-bold text-base-content/60 mb-2">No Output Yet</h3>
                  <p class="text-sm text-base-content/40">Generate an image to see results here</p>
                </div>
              <% end %>
            </div>
          </div>
        </div>
      </div>

      <!-- Model Details Section -->
      <div class="mt-8">
        <div class="bg-gradient-to-br from-base-100 to-base-200 rounded-2xl p-8 shadow-xl border border-base-content/10">
          <div class="flex items-center gap-3 mb-6">
            <div class="w-10 h-10 rounded-xl bg-gradient-to-br from-blue-400 to-blue-500 flex items-center justify-center">
              <.icon name="hero-information-circle" class="size-5 text-white" />
            </div>
            <h2 class="text-2xl font-black text-base-content">Model Details</h2>
          </div>
          
          <div class="grid grid-cols-1 md:grid-cols-2 lg:grid-cols-3 gap-6">
            <div class="space-y-2">
              <div class="text-sm font-bold text-base-content/60">Provider</div>
              <div class="text-lg font-semibold text-base-content">{@provider && @provider.name || "Unknown"}</div>
            </div>
            <div class="space-y-2">
              <div class="text-sm font-bold text-base-content/60">Type</div>
              <div class="text-lg font-semibold text-base-content">{@model && @model.kind || "Unknown"}</div>
            </div>
            <div class="space-y-2">
              <div class="text-sm font-bold text-base-content/60">External ID</div>
              <div class="text-lg font-semibold text-base-content font-mono">{@model && @model.external_id || "N/A"}</div>
            </div>
            <div class="space-y-2">
              <div class="text-sm font-bold text-base-content/60">Usage Trend</div>
              <div class="flex items-center gap-2">
                <div class={[
                  "px-3 py-1 rounded-full text-xs font-bold",
                  case @model && @model.usage_trend do
                    "rising" -> "bg-green-100 text-green-800"
                    "falling" -> "bg-red-100 text-red-800"
                    "stable" -> "bg-blue-100 text-blue-800"
                    _ -> "bg-gray-100 text-gray-800"
                  end
                ]}>
                  {String.capitalize(@model && @model.usage_trend || "unknown")}
                </div>
              </div>
            </div>
            <div class="space-y-2">
              <div class="text-sm font-bold text-base-content/60">Daily Average</div>
              <div class="text-lg font-semibold text-base-content">{format_number(@model && @model.avg_daily_usage || 0)}</div>
            </div>
            <div class="space-y-2">
              <div class="text-sm font-bold text-base-content/60">Last Used</div>
              <div class="text-lg font-semibold text-base-content">
                {format_date(@model && @model.last_used)}
              </div>
            </div>
          </div>
        </div>
      </div>
    </div>
    """
  end

  # Helper functions for formatting
  defp format_number(nil), do: "0"
  defp format_number(num) when is_integer(num) do
    cond do
      num >= 1_000_000 -> "#{Float.round(num / 1_000_000, 1)}M"
      num >= 1_000 -> "#{Float.round(num / 1_000, 1)}K"
      true -> "#{num}"
    end
  end
  defp format_number(num), do: "#{num}"

  defp format_rating(nil), do: "0.0"
  defp format_rating(rating) when is_struct(rating, Decimal) do
    rating |> Decimal.to_float() |> Float.round(1) |> to_string()
  end
  defp format_rating(rating) when is_float(rating) do
    Float.round(rating, 1) |> to_string()
  end
  defp format_rating(rating), do: "#{rating}"

  defp format_date(nil), do: "Never"
  defp format_date(datetime) do
    datetime
    |> DateTime.to_date()
    |> Date.to_string()
  end
end
