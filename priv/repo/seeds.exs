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

# Create AI model providers
openai_provider = Models.create_provider!(%{
  name: "OpenAI",
  description: "Leading AI research company focused on artificial general intelligence",
  website_url: "https://openai.com",
  api_documentation_url: "https://platform.openai.com/docs",
  logo_url: "https://openai.com/content/images/2023/05/openai-logo.png",
  sort_order: 1
})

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
Models.create_model!(%{
  external_id: "dalle-3",
  name: "DALL·E 3",
  slug: "dall-e-3",
  provider_id: openai_provider.id,
  kind: "Text-to-Image",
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

Models.create_model!(%{
  external_id: "flux-schnell",
  name: "Flux 1 Schnell",
  slug: "flux-1-schnell",
  provider_id: black_forest_provider.id,
  kind: "Text-to-Image",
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

Models.create_model!(%{
  external_id: "sdxl-1.0",
  name: "SDXL 1.0",
  slug: "sdxl-1-0",
  provider_id: stability_provider.id,
  kind: "Text-to-Image",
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

Models.create_model!(%{
  external_id: "gpt-image-1",
  name: "GPT-Image-1",
  slug: "gpt-image-1",
  provider_id: openai_provider.id,
  kind: "Text-to-Image",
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

Models.create_model!(%{
  external_id: "playground-v2.5",
  name: "Playground v2.5",
  slug: "playground-v2-5",
  provider_id: playground_provider.id,
  kind: "Text-to-Image",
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

Models.create_model!(%{
  external_id: "kandinsky-2.2",
  name: "Kandinsky 2.2",
  slug: "kandinsky-2-2",
  provider_id: sber_provider.id,
  kind: "Text-to-Image",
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
