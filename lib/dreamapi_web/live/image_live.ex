defmodule DreamapiWeb.ImageLive do
  use DreamapiWeb, :live_view

  alias Dreamapi.Images.OpenAI

  @impl true
  def mount(_params, _session, socket) do
    {:ok,
     assign(socket,
       prompt: "",
       img_data_url: nil,
       loading: false,
       error: nil
     )}
  end

  @impl true
  def handle_event("generate", %{"prompt" => prompt}, socket) do
    if String.trim(prompt) == "" do
      {:noreply, assign(socket, error: "Prompt cannot be empty.")}
    else
      send(self(), {:do_generate, prompt})
      {:noreply, assign(socket, prompt: prompt, loading: true, img_data_url: nil, error: nil)}
    end
  end

  @impl true
  def handle_info({:do_generate, prompt}, socket) do
    result = OpenAI.generate_image(prompt)
    case result do
      {:ok, data_url} ->
        {:noreply, assign(socket, img_data_url: data_url, loading: false)}

      {:error, :missing_api_key} ->
        {:noreply,
         assign(socket,
           error: "Missing OPENAI_API_KEY",
           loading: false
         )}

      {:error, {:http_error, status, _body}} ->
        {:noreply, assign(socket, error: "HTTP error #{status}", loading: false)}

      {:error, reason} ->
        {:noreply, assign(socket, error: inspect(reason), loading: false)}
    end
  end

  @impl true
  def render(assigns) do
    ~H"""
    <div class="mx-auto max-w-3xl p-6">
      <h1 class="text-2xl font-semibold mb-4">Text → Image</h1>
      <form phx-submit="generate" class="space-y-2">
        <.input type="textarea" name="prompt" value={@prompt} placeholder="Describe the image you want..." rows="4" />
        <.button type="submit" disabled={@loading}>
          <%= if @loading, do: "Generating...", else: "Generate" %>
        </.button>
      </form>

      <%= if @error do %>
        <p class="mt-4 text-red-600"><%= @error %></p>
      <% end %>

      <%= if @img_data_url do %>
        <div class="mt-6">
          <img src={@img_data_url} alt="Generated image" class="rounded shadow" />
          <details class="mt-2 text-sm opacity-70">
            <summary>Data URL (truncated)</summary>
            <code><%= String.slice(@img_data_url, 0, 120) %>...</code>
          </details>
        </div>
      <% end %>
    </div>
    """
  end
end


