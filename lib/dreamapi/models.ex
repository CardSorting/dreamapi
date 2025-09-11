defmodule Dreamapi.Models do
  @moduledoc """
  Shared in-memory model catalog for placeholder UI and routing.
  """

  defmodule Model do
    @enforce_keys [:id, :name, :provider, :kind]
    defstruct [:id, :name, :provider, :kind, :notes]
  end

  @spec list_models() :: [Model.t()]
  def list_models do
    [
      %Model{id: "gpt-image-1", name: "GPT-Image-1", provider: "OpenAI", kind: "Text-to-Image", notes: "High quality · 1024×1024"},
      %Model{id: "flux-schnell", name: "Flux 1 Schnell", provider: "Black Forest Labs", kind: "Text-to-Image", notes: "Fast generation · 1024×1024"},
      %Model{id: "sdxl-1.0", name: "SDXL 1.0", provider: "Stability", kind: "Text-to-Image", notes: "Detailed outputs · 1024×1024"},
      %Model{id: "playground-v2.5", name: "Playground v2.5", provider: "Playground", kind: "Text-to-Image", notes: "Artistic style"},
      %Model{id: "kandinsky-2.2", name: "Kandinsky 2.2", provider: "Sber AI", kind: "Text-to-Image", notes: "Creative composition"},
      %Model{id: "dalle-3", name: "DALL·E 3", provider: "OpenAI", kind: "Text-to-Image", notes: "Balanced quality · 1024×1024"}
    ]
  end

  @spec get_model(String.t()) :: Model.t() | nil
  def get_model(id) do
    Enum.find(list_models(), &(&1.id == id))
  end
end
