defmodule Dreamapi.Models.ProviderSafetyStat do
  use Ecto.Schema
  import Ecto.Changeset

  schema "provider_safety_stats" do
    field :window_days, :integer, default: 30
    field :total_requests, :integer, default: 0
    field :successful_requests, :integer, default: 0
    field :failed_requests, :integer, default: 0
    field :success_rate, :decimal, default: 0.0
    field :avg_generation_time_ms, :integer, default: 0
    field :last_incident_at, :utc_datetime
    field :calculated_at, :utc_datetime

    belongs_to :provider, Dreamapi.Models.Provider
    timestamps(type: :utc_datetime)
  end

  @doc false
  def changeset(stat, attrs) do
    stat
    |> cast(attrs, [
      :provider_id,
      :window_days,
      :total_requests,
      :successful_requests,
      :failed_requests,
      :success_rate,
      :avg_generation_time_ms,
      :last_incident_at,
      :calculated_at
    ])
    |> validate_required([:provider_id, :window_days, :calculated_at])
    |> validate_number(:window_days, greater_than: 0)
    |> validate_number(:total_requests, greater_than_or_equal_to: 0)
    |> validate_number(:successful_requests, greater_than_or_equal_to: 0)
    |> validate_number(:failed_requests, greater_than_or_equal_to: 0)
    |> foreign_key_constraint(:provider_id)
    |> unique_constraint([:provider_id, :window_days])
  end
end


