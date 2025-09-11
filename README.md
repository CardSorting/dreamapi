# Dreamapi

To start your Phoenix server:

* Run `mix setup` to install and setup dependencies
* Start Phoenix endpoint with `mix phx.server` or inside IEx with `iex -S mix phx.server`

Now you can visit [`localhost:4000`](http://localhost:4000) from your browser.

Ready to run in production? Please [check our deployment guides](https://hexdocs.pm/phoenix/deployment.html).

## Text to Image setup

Set your OpenAI API key in the environment before running the server:

```bash
export OPENAI_API_KEY=your_key_here
# Optional overrides
# export OPENAI_BASE_URL=https://api.openai.com/v1
# export OPENAI_IMAGE_MODEL=gpt-image-1
```

Then start the server and open the root path to generate images from prompts.

## Learn more

* Official website: https://www.phoenixframework.org/
* Guides: https://hexdocs.pm/phoenix/overview.html
* Docs: https://hexdocs.pm/phoenix
* Forum: https://elixirforum.com/c/phoenix-forum
* Source: https://github.com/phoenixframework/phoenix
