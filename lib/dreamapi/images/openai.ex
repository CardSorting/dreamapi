defmodule Dreamapi.Images.OpenAI do
  @moduledoc """
  Image generation via OpenAI Images API using Req.
  """

  @type prompt :: String.t()
  @type size :: :"256x256" | :"512x512" | :"1024x1024"

  @default_size :"1024x1024"

  @doc """
  Generate an image from text and return {:ok, data_url} or {:error, reason}.
  """
  @spec generate_image(prompt, keyword) :: {:ok, String.t()} | {:error, term}
  def generate_image(prompt, opts \\ []) when is_binary(prompt) do
    api_key = Application.get_env(:dreamapi, Dreamapi.Images)[:openai_api_key]
    base_url = Application.get_env(:dreamapi, Dreamapi.Images)[:openai_base_url]
    model = Application.get_env(:dreamapi, Dreamapi.Images)[:openai_image_model]

    if is_nil(api_key) or api_key == "" do
      {:error, :missing_api_key}
    else
      size = Keyword.get(opts, :size, @default_size) |> to_string()
      format = Keyword.get(opts, :format, "b64_json")

      req =
        Req.new()
        |> Req.Request.put_header("authorization", "Bearer #{api_key}")
        |> Req.Request.put_header("content-type", "application/json")
        |> Req.merge(base_url: base_url)

      body = %{
        "model" => model,
        "prompt" => prompt,
        "size" => size,
        "response_format" => format
      }

      with {:ok, %Req.Response{status: 200, body: %{"data" => [%{"b64_json" => b64} | _]}}} <-
             Req.post(req, url: "/images/generations", json: body) do
        {:ok, "data:image/png;base64," <> b64}
      else
        {:ok, %Req.Response{status: status, body: body}} ->
          {:error, {:http_error, status, body}}

        {:error, reason} ->
          {:error, reason}
      end
    end
  end
end


