defmodule Dreamapi.Models.UserBookmark do
  use Ecto.Schema
  import Ecto.Changeset

  schema "user_bookmarks" do
    belongs_to :user, Dreamapi.Accounts.User
    belongs_to :model, Dreamapi.Models.Model

    timestamps(type: :utc_datetime)
  end

  @doc false
  def changeset(user_bookmark, attrs) do
    user_bookmark
    |> cast(attrs, [:user_id, :model_id])
    |> validate_required([:user_id, :model_id])
    |> foreign_key_constraint(:user_id)
    |> foreign_key_constraint(:model_id)
    |> unique_constraint([:user_id, :model_id], name: :user_bookmarks_user_model_unique_index)
  end
end
