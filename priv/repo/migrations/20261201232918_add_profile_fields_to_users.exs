defmodule Computeiro.Repo.Migrations.AddProfileFieldsToUsers do
  use Ecto.Migration

  def change do
    alter table(:users) do
      add :username, :citext, null: false
      add :display_name, :string
      add :bio, :text
      add :city, :string
      add :state, :string
      add :role, :string, null: false, default: "member"
      add :invites_remaining, :integer, null: false, default: 0
      add :invited_by_id, references(:users, on_delete: :nilify_all)
    end

    create unique_index(:users, [:username])
    create index(:users, [:invited_by_id])
  end
end
