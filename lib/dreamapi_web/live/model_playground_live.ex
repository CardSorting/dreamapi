defmodule DreamapiWeb.ModelPlaygroundLive do
  use DreamapiWeb, :live_view

  alias Dreamapi.Models

  @impl true
  def mount(%{"slug" => slug}, _session, socket) do
    model = Models.get_model_by_slug!(slug)
    provider = model.provider
    provider_usage = if provider, do: Models.get_provider_usage(provider.id), else: 0
    # Ensure a cached stat exists; fallback to on-the-fly if needed
    provider_safety = if provider do
      case Models.get_provider_safety_stats(provider.id) do
        %{total_requests: 0} = stat -> stat
        stat when is_map(stat) -> stat
      end
    else
      %{success_rate: 0.0, avg_generation_time_ms: 0.0, failed_requests: 0, total_requests: 0, last_incident_at: nil}
    end

    {:ok,
     assign(socket,
       model: model,
       provider: provider,
       provider_usage: provider_usage,
       provider_safety: provider_safety,
       prompt: "",
       params: %{ "size" => "1024x1024" },
       output: nil,
       active_tab: "playground",
       copy_feedback: nil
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
  def handle_event("switch_tab", %{"tab" => tab}, socket) do
    {:noreply, assign(socket, active_tab: tab)}
  end

  @impl true
  def handle_event("copy_model_id", %{"model_id" => model_id}, socket) do
    # Show flash message for copy feedback
    IO.inspect(model_id, label: "Copying model ID")
    {:noreply, 
     socket
     |> put_flash(:info, "Model ID copied to clipboard!")}
  end

  @impl true
  def render(assigns) do
    ~H"""
    <div phx-hook="CopyToClipboard" id="copy-hook">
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
                  <span>•</span>
                  <div class="flex items-center gap-2">
                    <span class="text-sm font-mono bg-base-200 px-2 py-1 rounded">
                      {@model && @model.external_id || "N/A"}
                    </span>
                    <button 
                      phx-click="copy_model_id" 
                      phx-value-model_id={@model && @model.external_id}
                      onclick={"window.copyToClipboard('#{@model && @model.external_id}')"}
                      class="p-1.5 rounded-lg hover:bg-base-200 transition-all duration-200 group"
                      title="Copy Model ID to clipboard"
                    >
                      <.icon name="hero-clipboard-document" class="size-4 text-base-content/60 group-hover:text-green-600 transition-colors" />
                    </button>
                  </div>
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

      <!-- Tab Navigation -->
      <div class="mb-8">
        <div class="bg-gradient-to-br from-base-100 to-base-200 rounded-2xl p-2 shadow-xl border border-base-content/10">
          <div class="flex space-x-1">
            <button 
              type="button"
              phx-click="switch_tab" 
              phx-value-tab="playground"
              class={[
                "flex-1 flex items-center justify-center gap-3 py-4 px-6 rounded-xl font-bold transition-all duration-300 min-h-[48px]",
                if(@active_tab == "playground", do: "bg-yellow-500 text-white shadow-lg", else: "text-base-content/70 hover:text-base-content hover:bg-base-200/50")
              ]}
            >
              <.icon name="hero-play" class="size-5" />
              <span>API Playground</span>
            </button>
            <button 
              type="button"
              phx-click="switch_tab" 
              phx-value-tab="details"
              class={[
                "flex-1 flex items-center justify-center gap-3 py-4 px-6 rounded-xl font-bold transition-all duration-300 min-h-[48px]",
                if(@active_tab == "details", do: "bg-yellow-500 text-white shadow-lg", else: "text-base-content/70 hover:text-base-content hover:bg-base-200/50")
              ]}
            >
              <.icon name="hero-information-circle" class="size-5" />
              <span>Model Details</span>
            </button>
            <button 
              type="button"
              phx-click="switch_tab" 
              phx-value-tab="providers"
              class={[
                "flex-1 flex items-center justify-center gap-3 py-4 px-6 rounded-xl font-bold transition-all duration-300 min-h-[48px]",
                if(@active_tab == "providers", do: "bg-yellow-500 text-white shadow-lg", else: "text-base-content/70 hover:text-base-content hover:bg-base-200/50")
              ]}
            >
              <.icon name="hero-building-office" class="size-5" />
              <span>Providers</span>
            </button>
          </div>
        </div>
      </div>

      <!-- Tab Content -->
      <div class="min-h-[500px]">
        <!-- Playground Tab -->
        <div :if={@active_tab == "playground"}>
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
        </div>

        <!-- Details Tab -->
        <div :if={@active_tab == "details"}>
          <div class="bg-gradient-to-br from-base-100 to-base-200 rounded-2xl p-8 shadow-xl border border-base-content/10">
            <div class="flex items-center gap-3 mb-8">
              <div class="w-10 h-10 rounded-xl bg-gradient-to-br from-blue-400 to-blue-500 flex items-center justify-center">
                <.icon name="hero-information-circle" class="size-5 text-white" />
              </div>
              <h2 class="text-2xl font-black text-base-content">Model Details</h2>
            </div>
            
            <div class="grid grid-cols-1 md:grid-cols-2 lg:grid-cols-3 gap-8">
              <div class="space-y-3">
                <div class="text-sm font-bold text-base-content/60 uppercase tracking-wide">Provider</div>
                <div class="text-xl font-semibold text-base-content">{@provider && @provider.name || "Unknown"}</div>
              </div>
              <div class="space-y-3">
                <div class="text-sm font-bold text-base-content/60 uppercase tracking-wide">Type</div>
                <div class="text-xl font-semibold text-base-content">{@model && @model.kind || "Unknown"}</div>
              </div>
              <div class="space-y-3">
                <div class="text-sm font-bold text-base-content/60 uppercase tracking-wide">External ID</div>
                <div class="text-xl font-semibold text-base-content font-mono bg-base-300 px-3 py-2 rounded-lg">{@model && @model.external_id || "N/A"}</div>
              </div>
            </div>

            <!-- Additional Model Information -->
            <div :if={@model && @model.notes} class="mt-8 pt-8 border-t border-base-content/10">
              <div class="space-y-3">
                <div class="text-sm font-bold text-base-content/60 uppercase tracking-wide">Description</div>
                <div class="text-lg text-base-content/80 leading-relaxed">{@model.notes}</div>
              </div>
            </div>
          </div>
        </div>

        <!-- Providers Tab -->
        <div :if={@active_tab == "providers"}>
          <div class="bg-gradient-to-br from-base-100 to-base-200 rounded-2xl p-8 shadow-xl border border-base-content/10">
            <div class="flex items-center gap-3 mb-6">
              <div class="w-10 h-10 rounded-xl bg-gradient-to-br from-amber-400 to-amber-500 flex items-center justify-center">
                <.icon name="hero-building-office" class="size-5 text-white" />
              </div>
              <h2 class="text-2xl font-black text-base-content">Provider</h2>
            </div>

            <%= if @provider do %>
              <div class="space-y-4">
                <div class="overflow-x-auto">
                  <table class="w-full">
                    <thead class="bg-gradient-to-r from-base-300 to-base-400">
                      <tr>
                        <th class="px-4 py-3 text-left text-xs font-bold text-base-content/80 uppercase tracking-wider">
                          <div class="flex items-center gap-1">
                            <.icon name="hero-building-office" class="size-3" />
                            Provider
                          </div>
                        </th>
                        <th class="px-4 py-3 text-left text-xs font-bold text-base-content/80 uppercase tracking-wider">
                          <div class="flex items-center gap-1">
                            <.icon name="hero-chart-bar" class="size-3" />
                            Usage
                          </div>
                        </th>
                        <th class="px-4 py-3 text-left text-xs font-bold text-base-content/80 uppercase tracking-wider">
                          <div class="flex items-center gap-1">
                            <.icon name="hero-shield-check" class="size-3" />
                            Trust & Safety
                          </div>
                        </th>
                      </tr>
                    </thead>
                    <tbody class="divide-y divide-base-content/10">
                      <tr class="hover:bg-base-200/50 active:bg-base-200/70 transition-colors group touch-manipulation">
                        <td class="px-4 py-3 whitespace-nowrap">
                          <div class="flex items-center gap-3 min-w-0">
                            <div class="relative w-9 h-9">
                              <div class="absolute inset-0 rounded-lg bg-gradient-to-br from-base-200 to-base-300 ring-1 ring-base-content/10 shadow-sm"></div>
                              <img :if={@provider.logo_url && @provider.logo_url != ""}
                                   src={@provider.logo_url}
                                   alt={@provider.name}
                                   class="absolute inset-0 w-9 h-9 object-cover rounded-lg hidden"
                                   onload="this.classList.remove('hidden'); this.nextElementSibling.classList.add('hidden')"
                                   onerror="this.classList.add('hidden'); this.nextElementSibling.classList.remove('hidden')"/>
                              <div class="absolute inset-0 flex items-center justify-center rounded-lg bg-gradient-to-br from-base-300 to-base-400">
                                <span class="text-xs font-extrabold text-base-content/80">
                                  {String.first(@provider.name)}
                                </span>
                              </div>
                            </div>
                            <div class="min-w-0">
                              <div class="text-sm font-bold text-base-content truncate max-w-56 group-hover:text-yellow-600 transition-colors" title={@provider.name}>
                                {@provider.name}
                              </div>
                              <div class="flex items-center gap-2 mt-0.5">
                                <span class={[
                                  "inline-flex items-center px-2 py-0.5 rounded-md text-[11px] font-semibold",
                                  if(@provider.is_active, do: "bg-green-500/10 text-green-600", else: "bg-red-500/10 text-red-600")
                                ]}>
                                  <.icon name={if(@provider.is_active, do: "hero-check", else: "hero-x-mark")} class="size-3 mr-1" />
                                  {if(@provider.is_active, do: "Active", else: "Inactive")}
                                </span>
                              </div>
                            </div>
                          </div>
                        </td>
                        <td class="px-4 py-3 whitespace-nowrap">
                          <div title="Total usage across this provider's active models" class="inline-flex items-center gap-2 px-3 py-1 rounded-lg bg-gradient-to-br from-base-300 to-base-400 text-base-content/90 shadow">
                            <.icon name="hero-chart-bar" class="size-4 text-base-content/60" />
                            <span class="font-mono text-sm">{@provider_usage}</span>
                          </div>
                        </td>
                        <td class="px-4 py-3 whitespace-nowrap">
                          <div class="flex items-center gap-2">
                            <span class={[
                              "inline-flex items-center px-2 py-0.5 rounded-md text-[11px] font-semibold",
                              if(@provider_safety.success_rate >= 0.98, do: "bg-green-500/10 text-green-600", else: if(@provider_safety.success_rate >= 0.95, do: "bg-yellow-500/10 text-yellow-700", else: "bg-red-500/10 text-red-600"))
                            ]} title={"Success rate over last 30d"}>
                              <.icon name="hero-shield-check" class="size-3 mr-1" />
                              {Float.round(@provider_safety.success_rate * 100, 1)}%
                            </span>
                            <span class="inline-flex items-center px-2 py-0.5 rounded-md text-[11px] font-semibold bg-base-300 text-base-content/80" title="Average generation time (successful)">
                              <.icon name="hero-bolt" class="size-3 mr-1" />
                              {Float.round(@provider_safety.avg_generation_time_ms || 0.0, 0)}ms
                            </span>
                            <span :if={@provider_safety.failed_requests > 0} class="inline-flex items-center px-2 py-0.5 rounded-md text-[11px] font-semibold bg-red-500/10 text-red-600" title="Failed requests over last 30d">
                              <.icon name="hero-exclamation-triangle" class="size-3 mr-1" />
                              {@provider_safety.failed_requests} incidents
                            </span>
                            <span :if={@provider_safety.failed_requests == 0} class="inline-flex items-center px-2 py-0.5 rounded-md text-[11px] font-semibold bg-green-500/10 text-green-600" title="No incidents over last 30d">
                              <.icon name="hero-check-circle" class="size-3 mr-1" />
                              No incidents
                            </span>
                          </div>
                        </td>
                      </tr>
                    </tbody>
                  </table>
                </div>
                <p class="mt-2 text-base text-base-content/80 leading-relaxed">
                  DreamBeesArt intelligently routes your requests to providers optimized for your specific prompt size and parameters, with built-in fallbacks to guarantee uninterrupted service.
                </p>
              </div>
            <% else %>
              <p class="text-base-content/60">No provider information available.</p>
            <% end %>
          </div>
        </div>
      </div>
    </div>
    </div>
    """
  end

end
