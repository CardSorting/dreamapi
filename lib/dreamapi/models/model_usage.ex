defmodule Dreamapi.Models.ModelUsage do
  use Ecto.Schema
  import Ecto.Changeset

  schema "model_usages" do
    field :prompt, :string
    field :generation_time_ms, :integer
    field :success, :boolean, default: true
    field :error_message, :string
    field :user_ip, :string
    field :user_agent, :string

    belongs_to :model, Dreamapi.Models.Model
    belongs_to :user, Dreamapi.Accounts.User

    timestamps(type: :utc_datetime)
  end

  @doc false
  def changeset(model_usage, attrs) do
    model_usage
    |> cast(attrs, [
      :prompt, :generation_time_ms, :success, :error_message, 
      :user_ip, :user_agent, :model_id, :user_id
    ])
    |> validate_required([:model_id])
    |> validate_length(:prompt, max: 2000)
    |> validate_length(:error_message, max: 1000)
    |> validate_length(:user_ip, max: 45)  # IPv6 max length
    |> validate_length(:user_agent, max: 500)
    |> validate_number(:generation_time_ms, greater_than_or_equal_to: 0)
    |> foreign_key_constraint(:model_id)
    |> foreign_key_constraint(:user_id)
  end
end
