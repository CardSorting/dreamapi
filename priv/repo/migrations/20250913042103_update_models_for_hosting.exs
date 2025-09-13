defmodule Dreamapi.Repo.Migrations.UpdateModelsForHosting do
  use Ecto.Migration

  def change do
    # Drop indexes first before removing columns
    drop index(:models, [:external_id])

    alter table(:models) do
      # Remove API-specific fields that are no longer needed
      remove :external_id
      remove :kind
      
      # Model hosting specific fields
      add :model_type, :string, default: "hosted" # "hosted", "external_api", "hybrid"
      add :framework, :string # "pytorch", "tensorflow", "onnx", "huggingface", etc.
      add :model_format, :string # "safetensors", "bin", "onnx", "pt", etc.
      add :total_size, :bigint # Total size of all model files
      add :license, :string # "MIT", "Apache-2.0", "Commercial", etc.
      add :author, :string
      add :repository_url, :string
      add :documentation_url, :string
      add :tags, {:array, :string}, default: []
      add :category, :string # "text-to-image", "image-to-image", "text-generation", etc.
      add :difficulty_level, :string, default: "beginner" # "beginner", "intermediate", "advanced"
      add :hardware_requirements, :map, default: %{} # GPU memory, CPU requirements, etc.
      add :is_public, :boolean, default: true, null: false
      add :is_featured, :boolean, default: false, null: false
      add :uploaded_by, :string # User identifier
      add :last_updated, :utc_datetime
    end

    # Create new indexes
    create index(:models, [:model_type])
    create index(:models, [:framework])
    create index(:models, [:category])
    create index(:models, [:is_public])
    create index(:models, [:is_featured])
    create index(:models, [:tags])
    create index(:models, [:license])
    create index(:models, [:author])
  end
end