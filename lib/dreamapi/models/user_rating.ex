defmodule Dreamapi.Models.UserRating do
  use Ecto.Schema
  import Ecto.Changeset

  schema "user_ratings" do
    field :rating, :decimal
    field :comment, :string

    belongs_to :user, Dreamapi.Accounts.User
    belongs_to :model, Dreamapi.Models.Model

    timestamps(type: :utc_datetime)
  end

  @doc false
  def changeset(user_rating, attrs) do
    user_rating
    |> cast(attrs, [:rating, :comment, :user_id, :model_id])
    |> validate_required([:rating, :user_id, :model_id])
    |> validate_number(:rating, greater_than_or_equal_to: 1.0, less_than_or_equal_to: 5.0)
    |> validate_length(:comment, max: 1000)
    |> foreign_key_constraint(:user_id)
    |> foreign_key_constraint(:model_id)
    |> unique_constraint([:user_id, :model_id], name: :user_ratings_user_model_unique_index)
  end
end
