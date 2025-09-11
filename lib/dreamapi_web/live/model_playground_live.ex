defmodule DreamapiWeb.ModelPlaygroundLive do
  use DreamapiWeb, :live_view

  alias Dreamapi.Models

  @impl true
  def mount(%{"id" => id}, _session, socket) do
    model = Models.get_model(id)

    {:ok,
     assign(socket,
       model: model,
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
  def render(assigns) do
    ~H"""
    <div class="mx-auto max-w-5xl p-6">
      <div class="mb-4">
        <.button navigate={~p"/models"}>← Back</.button>
      </div>

      <h1 class="text-2xl font-semibold">
        {(@model && @model.name) || "Unknown Model"}
      </h1>
      <p class="opacity-70">
        {(@model && @model.provider) || ""} · {(@model && @model.kind) || ""}
      </p>
      <p :if={@model && @model.notes} class="text-sm mt-1">{@model.notes}</p>

      <div class="grid grid-cols-1 md:grid-cols-2 gap-6 mt-6">
        <div>
          <h2 class="font-semibold mb-2">API Playground</h2>
          <form phx-submit="run" class="space-y-2">
            <.input type="textarea" name="prompt" value={@prompt} placeholder="Describe what to generate..." rows="6" />
            <div class="grid grid-cols-2 gap-2">
              <.input type="select" name="size" label="Size" options={["256x256", "512x512", "1024x1024"]} value={@params["size"]} />
            </div>
            <.button type="submit">Run (placeholder)</.button>
          </form>
        </div>
        <div>
          <h2 class="font-semibold mb-2">Output</h2>
          <div class="border rounded p-4 min-h-40">
            <%= if @output do %>
              <pre class="text-sm"><%= inspect(@output, pretty: true) %></pre>
            <% else %>
              <p class="opacity-70">No output yet.</p>
            <% end %>
          </div>
        </div>
      </div>
    </div>
    """
  end
end
