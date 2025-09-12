defmodule Dreamapi.AccountsTest do
  use Dreamapi.DataCase

  alias Dreamapi.Accounts

  describe "users" do
    alias Dreamapi.Accounts.User

    @invalid_attrs %{age: nil, email: nil, name: nil}

    test "list_users/0 returns all users" do
      {:ok, user} = Accounts.create_user(%{name: "Test User", email: "test@example.com", age: 30})
      assert user in Accounts.list_users()
    end

    test "get_user!/1 returns the user with given id" do
      {:ok, user} = Accounts.create_user(%{name: "Test User", email: "test@example.com", age: 30})
      assert Accounts.get_user!(user.id) == user
    end

    test "create_user/1 with valid data creates a user" do
      valid_attrs = %{age: 42, email: "some@email.com", name: "some name"}

      assert {:ok, %User{} = user} = Accounts.create_user(valid_attrs)
      assert user.age == 42
      assert user.email == "some@email.com"
      assert user.name == "some name"
    end

    test "create_user/1 with invalid data returns error changeset" do
      assert {:error, %Ecto.Changeset{}} = Accounts.create_user(@invalid_attrs)
    end

    test "update_user/2 with valid data updates the user" do
      {:ok, user} = Accounts.create_user(%{name: "Test User", email: "test@example.com", age: 30})
      update_attrs = %{age: 43, email: "someupdated@email.com", name: "some updated name"}

      assert {:ok, %User{} = user} = Accounts.update_user(user, update_attrs)
      assert user.age == 43
      assert user.email == "someupdated@email.com"
      assert user.name == "some updated name"
    end

    test "update_user/2 with invalid data returns error changeset" do
      {:ok, user} = Accounts.create_user(%{name: "Test User", email: "test@example.com", age: 30})
      assert {:error, %Ecto.Changeset{}} = Accounts.update_user(user, @invalid_attrs)
      assert user == Accounts.get_user!(user.id)
    end

    test "delete_user/1 deletes the user" do
      {:ok, user} = Accounts.create_user(%{name: "Test User", email: "test@example.com", age: 30})
      assert {:ok, %User{}} = Accounts.delete_user(user)
      assert_raise Ecto.NoResultsError, fn -> Accounts.get_user!(user.id) end
    end

    test "change_user/1 returns a user changeset" do
      {:ok, user} = Accounts.create_user(%{name: "Test User", email: "test@example.com", age: 30})
      assert %Ecto.Changeset{} = Accounts.change_user(user)
    end
  end
end
