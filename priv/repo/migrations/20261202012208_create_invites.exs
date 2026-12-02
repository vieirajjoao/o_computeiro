defmodule Computeiro.Repo.Migrations.CreateInvites do
  use Ecto.Migration

  def change do
    create table(:invites) do
      add :code, :string, null: false
      add :inviter_id, references(:users, on_delete: :delete_all), null: false
      add :used_by_id, references(:users, on_delete: :nilify_all)
      add :expires_at, :utc_datetime, null: false
      add :used_at, :utc_datetime

      timestamps(type: :utc_datetime)
    end

    create unique_index(:invites, [:code])
    create index(:invites, [:inviter_id])
    create index(:invites, [:used_by_id])
  end
end
