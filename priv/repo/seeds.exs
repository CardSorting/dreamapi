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

alias Dreamapi.Accounts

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
