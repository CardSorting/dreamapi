# 🐝 Dream Bees Art API

A modern Phoenix LiveView application for AI-powered image generation, featuring a beautiful web interface and comprehensive model management system.

## ✨ Features

- **🎨 AI Image Generation**: Generate stunning images from text prompts using various AI models
- **🤖 Multi-Model Support**: Access to popular image generation models including:
  - GPT-Image-1 (OpenAI)
  - Flux 1 Schnell (Black Forest Labs)
  - SDXL 1.0 (Stability AI)
  - Playground v2.5 (Playground)
  - Kandinsky 2.2 (Sber AI)
  - DALL·E 3 (OpenAI)
- **🔍 Model Discovery**: Browse and search through available AI models
- **💖 Interactive Features**: Like and bookmark your favorite models
- **🎯 Model Playground**: Test individual models with custom prompts
- **📱 Responsive Design**: Beautiful, modern UI built with Tailwind CSS and DaisyUI
- **⚡ Real-time Updates**: Powered by Phoenix LiveView for seamless user experience

## 🚀 Quick Start

### Prerequisites

- Elixir 1.15+ 
- Phoenix 1.8+
- Node.js (for asset compilation)

### Installation

1. **Clone the repository**
   ```bash
   git clone <repository-url>
   cd dreamapi
   ```

2. **Install dependencies**
   ```bash
   mix setup
   ```

3. **Set up environment variables**
   ```bash
   export OPENAI_API_KEY=your_openai_api_key_here
   # Optional: Override default settings
   # export OPENAI_BASE_URL=https://api.openai.com/v1
   # export OPENAI_IMAGE_MODEL=gpt-image-1
   ```

4. **Start the server**
   ```bash
   mix phx.server
   ```

5. **Visit the application**
   Open [http://localhost:4000](http://localhost:4000) in your browser

## 🛠️ Development

### Available Routes

- `/` - Home page with API documentation and examples
- `/playground` - Interactive image generation playground
- `/models` - Browse and search available AI models
- `/models/:id` - Individual model playground and testing

### Development Commands

```bash
# Start the server in development mode
mix phx.server

# Start with IEx console
iex -S mix phx.server

# Run tests
mix test

# Format code
mix format

# Run pre-commit checks
mix precommit

# Build assets for production
mix assets.deploy
```

### Project Structure

```
lib/
├── dreamapi/           # Core application logic
│   └── models.ex      # Model definitions and data
├── dreamapi_web/      # Web layer
│   ├── live/          # LiveView modules
│   │   ├── home_live.ex
│   │   ├── models_live.ex
│   │   └── model_playground_live.ex
│   └── components/    # Reusable UI components
assets/
├── css/               # Stylesheets
├── js/                # JavaScript
└── vendor/            # Third-party assets
```

## 🔧 Configuration

### Environment Variables

| Variable | Description | Default |
|----------|-------------|---------|
| `OPENAI_API_KEY` | Your OpenAI API key | Required |
| `OPENAI_BASE_URL` | OpenAI API base URL | `https://api.openai.com/v1` |
| `OPENAI_IMAGE_MODEL` | Default image model | `gpt-image-1` |

### Adding New Models

To add new AI models, update the `list_models/0` function in `lib/dreamapi/models.ex`:

```elixir
def list_models do
  [
    # ... existing models ...
    %Model{
      id: "new-model-id",
      name: "New Model Name",
      provider: "Provider Name",
      kind: "Text-to-Image",
      notes: "Model description"
    }
  ]
end
```

## 🚀 Deployment

### Production Setup

1. **Set production environment variables**
   ```bash
   export MIX_ENV=prod
   export SECRET_KEY_BASE=your_secret_key_base
   export OPENAI_API_KEY=your_production_api_key
   ```

2. **Build assets**
   ```bash
   mix assets.deploy
   ```

3. **Start the server**
   ```bash
   mix phx.server
   ```

For detailed deployment instructions, see the [Phoenix deployment guide](https://hexdocs.pm/phoenix/deployment.html).

## 🧪 Testing

```bash
# Run all tests
mix test

# Run tests with coverage
mix test --cover

# Run specific test file
mix test test/dreamapi_web/live/models_live_test.exs
```

## 📚 API Usage

### Example cURL Request

```bash
curl -X POST \
  https://api.dreambees.art/v1/images/generations \
  -H "Authorization: Bearer $API_KEY" \
  -H "Content-Type: application/json" \
  -d '{
    "model": "gpt-image-1",
    "prompt": "a lighthouse at golden hour, cinematic",
    "size": "1024x1024"
  }'
```

## 🤝 Contributing

1. Fork the repository
2. Create a feature branch (`git checkout -b feature/amazing-feature`)
3. Commit your changes (`git commit -m 'Add amazing feature'`)
4. Push to the branch (`git push origin feature/amazing-feature`)
5. Open a Pull Request

## 📄 License

This project is licensed under the MIT License - see the [LICENSE](LICENSE) file for details.

## 🔗 Learn More

- [Phoenix Framework](https://www.phoenixframework.org/)
- [Phoenix LiveView](https://hexdocs.pm/phoenix_live_view/)
- [Elixir Documentation](https://hexdocs.pm/elixir/)
- [Tailwind CSS](https://tailwindcss.com/)
- [DaisyUI](https://daisyui.com/)

## 🆘 Support

If you encounter any issues or have questions:

1. Check the [Issues](https://github.com/your-username/dreamapi/issues) page
2. Create a new issue with detailed information
3. Join the [Elixir Forum](https://elixirforum.com/c/phoenix-forum) for community support
