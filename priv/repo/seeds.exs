# Script for populating the database. You can run it as:
#
#     mix run priv/repo/seeds.exs
#
# Inside the script, you can read and write to any of your
# repositories directly:
#
#     Dreamapi.Repo.insert!(%Dreamapi.SomeSchema{})
#
# We recommend using the bang functions (`insert!`, `update!`
# and so on) as they will fail if something goes wrong.

alias Dreamapi.{Accounts, Models}

# Create some sample users
Accounts.create_user(%{
  name: "John Doe",
  email: "john@example.com",
  age: 30
})

Accounts.create_user(%{
  name: "Jane Smith",
  email: "jane@example.com",
  age: 25
})

# Create AI model providers (or get existing ones)
openai_provider = case Models.create_provider(%{
  name: "OpenAI",
  description: "Leading AI research company focused on artificial general intelligence",
  website_url: "https://openai.com",
  api_documentation_url: "https://platform.openai.com/docs",
  logo_url: "https://openai.com/content/images/2023/05/openai-logo.png",
  sort_order: 1
}) do
  {:ok, provider} -> provider
  {:error, _} -> Dreamapi.Repo.get_by!(Dreamapi.Models.Provider, name: "OpenAI")
end

black_forest_provider = Models.create_provider!(%{
  name: "Black Forest Labs",
  description: "AI research company specializing in image generation",
  website_url: "https://blackforestlabs.ai",
  api_documentation_url: "https://docs.blackforestlabs.ai",
  logo_url: "https://blackforestlabs.ai/logo.png",
  sort_order: 2
})

stability_provider = Models.create_provider!(%{
  name: "Stability AI",
  description: "Open-source AI company focused on democratizing access to AI",
  website_url: "https://stability.ai",
  api_documentation_url: "https://platform.stability.ai/docs",
  logo_url: "https://stability.ai/logo.png",
  sort_order: 3
})

playground_provider = Models.create_provider!(%{
  name: "Playground",
  description: "AI platform for creative image generation",
  website_url: "https://playgroundai.com",
  api_documentation_url: "https://docs.playgroundai.com",
  logo_url: "https://playgroundai.com/logo.png",
  sort_order: 4
})

sber_provider = Models.create_provider!(%{
  name: "Sber AI",
  description: "Russian AI research company",
  website_url: "https://sber.ai",
  api_documentation_url: "https://docs.sber.ai",
  logo_url: "https://sber.ai/logo.png",
  sort_order: 5
})

# Create AI models
dalle_model = Models.create_model!(%{
  name: "DALL·E 3",
  slug: "dall-e-3",
  provider_id: openai_provider.id,
  category: "text-to-image",
  framework: "pytorch",
  model_format: "safetensors",
  total_size: 2_500_000_000, # 2.5GB
  license: "Commercial",
  author: "OpenAI",
  repository_url: "https://github.com/openai/dall-e-3",
  documentation_url: "https://platform.openai.com/docs/guides/images",
  tags: ["text-to-image", "high-quality", "commercial"],
  difficulty_level: "beginner",
  hardware_requirements: %{"gpu_memory" => "8GB", "cpu_cores" => 4},
  is_public: true,
  is_featured: true,
  uploaded_by: "admin",
  notes: "Balanced quality · 1024×1024",
  usage_count: 15420,
  likes: 892,
  bookmarks: 234,
  rating: Decimal.new("4.8"),
  last_used: ~U[2024-01-15 14:30:00Z],
  weekly_usage: 2840,
  monthly_usage: 11200,
  usage_trend: "rising",
  avg_daily_usage: 420,
  peak_usage_hour: 14,
  user_retention: Decimal.new("0.78"),
  sort_order: 1
})

flux_model = Models.create_model!(%{
  name: "Flux 1 Schnell",
  slug: "flux-1-schnell",
  provider_id: black_forest_provider.id,
  category: "text-to-image",
  framework: "pytorch",
  model_format: "safetensors",
  total_size: 1_800_000_000, # 1.8GB
  license: "MIT",
  author: "Black Forest Labs",
  repository_url: "https://github.com/blackforestlabs/flux",
  documentation_url: "https://docs.blackforestlabs.ai/flux",
  tags: ["text-to-image", "fast", "open-source"],
  difficulty_level: "beginner",
  hardware_requirements: %{"gpu_memory" => "6GB", "cpu_cores" => 2},
  is_public: true,
  is_featured: true,
  uploaded_by: "admin",
  notes: "Fast generation · 1024×1024",
  usage_count: 12850,
  likes: 756,
  bookmarks: 198,
  rating: Decimal.new("4.6"),
  last_used: ~U[2024-01-15 13:45:00Z],
  weekly_usage: 2150,
  monthly_usage: 8900,
  usage_trend: "rising",
  avg_daily_usage: 350,
  peak_usage_hour: 16,
  user_retention: Decimal.new("0.72"),
  sort_order: 2
})

sdxl_model = Models.create_model!(%{
  name: "SDXL 1.0",
  slug: "sdxl-1-0",
  provider_id: stability_provider.id,
  category: "text-to-image",
  framework: "pytorch",
  model_format: "safetensors",
  total_size: 3_200_000_000, # 3.2GB
  license: "Apache-2.0",
  author: "Stability AI",
  repository_url: "https://github.com/Stability-AI/generative-models",
  documentation_url: "https://platform.stability.ai/docs/features/models/sdxl",
  tags: ["text-to-image", "detailed", "open-source"],
  difficulty_level: "intermediate",
  hardware_requirements: %{"gpu_memory" => "10GB", "cpu_cores" => 4},
  is_public: true,
  is_featured: false,
  uploaded_by: "admin",
  notes: "Detailed outputs · 1024×1024",
  usage_count: 9870,
  likes: 634,
  bookmarks: 156,
  rating: Decimal.new("4.4"),
  last_used: ~U[2024-01-15 12:20:00Z],
  weekly_usage: 1650,
  monthly_usage: 6800,
  usage_trend: "stable",
  avg_daily_usage: 280,
  peak_usage_hour: 15,
  user_retention: Decimal.new("0.68"),
  sort_order: 3
})

gpt_image_model = Models.create_model!(%{
  name: "GPT-Image-1",
  slug: "gpt-image-1",
  provider_id: openai_provider.id,
  category: "text-to-image",
  framework: "pytorch",
  model_format: "safetensors",
  total_size: 1_500_000_000, # 1.5GB
  license: "Commercial",
  author: "OpenAI",
  repository_url: "https://github.com/openai/gpt-image",
  documentation_url: "https://platform.openai.com/docs/guides/images",
  tags: ["text-to-image", "high-quality", "commercial"],
  difficulty_level: "beginner",
  hardware_requirements: %{"gpu_memory" => "6GB", "cpu_cores" => 2},
  is_public: true,
  is_featured: false,
  uploaded_by: "admin",
  notes: "High quality · 1024×1024",
  usage_count: 7650,
  likes: 423,
  bookmarks: 112,
  rating: Decimal.new("4.2"),
  last_used: ~U[2024-01-15 11:15:00Z],
  weekly_usage: 1280,
  monthly_usage: 5200,
  usage_trend: "falling",
  avg_daily_usage: 210,
  peak_usage_hour: 13,
  user_retention: Decimal.new("0.65"),
  sort_order: 4
})

playground_model = Models.create_model!(%{
  name: "Playground v2.5",
  slug: "playground-v2-5",
  provider_id: playground_provider.id,
  category: "text-to-image",
  framework: "tensorflow",
  model_format: "h5",
  total_size: 2_100_000_000, # 2.1GB
  license: "MIT",
  author: "Playground AI",
  repository_url: "https://github.com/playgroundai/playground-v2",
  documentation_url: "https://docs.playgroundai.com/v2.5",
  tags: ["text-to-image", "artistic", "open-source"],
  difficulty_level: "intermediate",
  hardware_requirements: %{"gpu_memory" => "8GB", "cpu_cores" => 4},
  is_public: true,
  is_featured: false,
  uploaded_by: "admin",
  notes: "Artistic style",
  usage_count: 5430,
  likes: 298,
  bookmarks: 87,
  rating: Decimal.new("4.0"),
  last_used: ~U[2024-01-15 10:30:00Z],
  weekly_usage: 920,
  monthly_usage: 3800,
  usage_trend: "stable",
  avg_daily_usage: 150,
  peak_usage_hour: 17,
  user_retention: Decimal.new("0.58"),
  sort_order: 5
})

kandinsky_model = Models.create_model!(%{
  name: "Kandinsky 2.2",
  slug: "kandinsky-2-2",
  provider_id: sber_provider.id,
  category: "text-to-image",
  framework: "pytorch",
  model_format: "safetensors",
  total_size: 2_800_000_000, # 2.8GB
  license: "Apache-2.0",
  author: "Sber AI",
  repository_url: "https://github.com/sberbank-ai/Kandinsky_2",
  documentation_url: "https://docs.sber.ai/kandinsky",
  tags: ["text-to-image", "creative", "open-source"],
  difficulty_level: "advanced",
  hardware_requirements: %{"gpu_memory" => "12GB", "cpu_cores" => 6},
  is_public: true,
  is_featured: false,
  uploaded_by: "admin",
  notes: "Creative composition",
  usage_count: 3210,
  likes: 187,
  bookmarks: 54,
  rating: Decimal.new("3.8"),
  last_used: ~U[2024-01-15 09:45:00Z],
  weekly_usage: 540,
  monthly_usage: 2200,
  usage_trend: "falling",
  avg_daily_usage: 90,
  peak_usage_hour: 12,
  user_retention: Decimal.new("0.45"),
  sort_order: 6
})

# Create model versions and files
IO.puts("Creating model versions and files...")

# DALL-E 3 versions
dalle_v1 = Models.create_model_version!(%{
  model_id: dalle_model.id,
  version: "1.0.0",
  description: "Initial release of DALL-E 3 with improved image generation capabilities",
  changelog: "First stable release with enhanced prompt understanding and image quality",
  is_stable: true,
  is_latest: true,
  release_date: ~U[2024-01-01 00:00:00Z],
  model_size: 2_500_000_000,
  compatibility_info: %{"python" => ">=3.8", "pytorch" => ">=1.12.0"},
  created_by: "admin"
})

# Create model files for DALL-E 3
Models.create_model_file!(%{
  model_id: dalle_model.id,
  model_version_id: dalle_v1.id,
  filename: "dall-e-3-v1.0.0.safetensors",
  original_filename: "dall-e-3-v1.0.0.safetensors",
  file_path: "/uploads/models/dall-e-3-v1.0.0.safetensors",
  file_size: 2_500_000_000,
  mime_type: "application/octet-stream",
  checksum: "sha256:abc123def456",
  file_type: "model",
  is_primary: true,
  uploaded_by: "admin"
})

Models.create_model_file!(%{
  model_id: dalle_model.id,
  model_version_id: dalle_v1.id,
  filename: "dall-e-3-config.json",
  original_filename: "config.json",
  file_path: "/uploads/models/dall-e-3-config.json",
  file_size: 1024,
  mime_type: "application/json",
  checksum: "sha256:def456ghi789",
  file_type: "config",
  is_primary: false,
  uploaded_by: "admin"
})

Models.create_model_file!(%{
  model_id: dalle_model.id,
  model_version_id: dalle_v1.id,
  filename: "dall-e-3-readme.md",
  original_filename: "README.md",
  file_path: "/uploads/models/dall-e-3-readme.md",
  file_size: 2048,
  mime_type: "text/markdown",
  checksum: "sha256:ghi789jkl012",
  file_type: "readme",
  is_primary: false,
  uploaded_by: "admin"
})

# Flux 1 Schnell versions
flux_v1 = Models.create_model_version!(%{
  model_id: flux_model.id,
  version: "1.0.0",
  description: "Fast and efficient text-to-image generation model",
  changelog: "Initial release with optimized inference speed",
  is_stable: true,
  is_latest: true,
  release_date: ~U[2024-01-05 00:00:00Z],
  model_size: 1_800_000_000,
  compatibility_info: %{"python" => ">=3.8", "pytorch" => ">=1.12.0"},
  created_by: "admin"
})

Models.create_model_file!(%{
  model_id: flux_model.id,
  model_version_id: flux_v1.id,
  filename: "flux-1-schnell-v1.0.0.safetensors",
  original_filename: "flux-1-schnell-v1.0.0.safetensors",
  file_path: "/uploads/models/flux-1-schnell-v1.0.0.safetensors",
  file_size: 1_800_000_000,
  mime_type: "application/octet-stream",
  checksum: "sha256:jkl012mno345",
  file_type: "model",
  is_primary: true,
  uploaded_by: "admin"
})

IO.puts("Model versions and files created successfully!")

# Seed provider safety stats for all providers
IO.puts("Seeding provider safety stats...")

providers = [openai_provider, black_forest_provider, stability_provider, playground_provider, sber_provider]

Enum.each(providers, fn provider ->
  # Create realistic safety stats based on provider characteristics
  stats = case provider.name do
    "OpenAI" ->
      %{
        total_requests: 25000,
        successful_requests: 24850,
        failed_requests: 150,
        success_rate: 0.994,
        avg_generation_time_ms: 3200,
        last_incident_at: ~U[2024-01-10 14:30:00Z]
      }
    "Black Forest Labs" ->
      %{
        total_requests: 18000,
        successful_requests: 17910,
        failed_requests: 90,
        success_rate: 0.995,
        avg_generation_time_ms: 2800,
        last_incident_at: ~U[2024-01-08 09:15:00Z]
      }
    "Stability AI" ->
      %{
        total_requests: 15000,
        successful_requests: 14820,
        failed_requests: 180,
        success_rate: 0.988,
        avg_generation_time_ms: 4500,
        last_incident_at: ~U[2024-01-12 16:45:00Z]
      }
    "Playground" ->
      %{
        total_requests: 8000,
        successful_requests: 7920,
        failed_requests: 80,
        success_rate: 0.99,
        avg_generation_time_ms: 3800,
        last_incident_at: ~U[2024-01-05 11:20:00Z]
      }
    "Sber AI" ->
      %{
        total_requests: 5000,
        successful_requests: 4850,
        failed_requests: 150,
        success_rate: 0.97,
        avg_generation_time_ms: 5200,
        last_incident_at: ~U[2024-01-14 13:10:00Z]
      }
  end

  Models.upsert_provider_safety_stat(provider.id, 30, stats)
  IO.puts("  ✓ Seeded safety stats for #{provider.name}")
end)

IO.puts("Provider safety stats seeding completed!")
