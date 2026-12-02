defmodule Computeiro.Accounts.InviteTest do
  use Computeiro.DataCase, async: true

  alias Computeiro.Accounts.{Invite, User}

  import Computeiro.AccountsFixtures

  describe "generate_code/0" do
    test "retorna string não vazia, URL-safe e diferente entre chamadas consecutivas" do
      codes = for _ <- 1..20, do: Invite.generate_code()

      for code <- codes do
        assert is_binary(code)
        assert byte_size(code) > 0
        refute String.contains?(code, ["+", "/", "="])
        assert code =~ ~r/^[A-Za-z0-9_-]+$/
      end

      assert length(Enum.uniq(codes)) == length(codes)
    end
  end

  describe "create_changeset/2" do
    test "preenche automaticamente code e expires_at (~7 dias) quando omitidos" do
      inviter = user_fixture()
      before = DateTime.utc_now(:second)

      changeset = Invite.create_changeset(%Invite{}, %{inviter_id: inviter.id})

      assert changeset.valid?

      code = get_change(changeset, :code)
      expires_at = get_change(changeset, :expires_at)

      assert is_binary(code)
      assert byte_size(code) > 0
      refute String.contains?(code, ["+", "/", "="])

      expected_min = DateTime.add(before, 7, :day)
      expected_max = DateTime.add(DateTime.utc_now(:second), 7, :day)

      assert DateTime.compare(expires_at, expected_min) in [:gt, :eq]
      assert DateTime.compare(expires_at, expected_max) in [:lt, :eq]
    end

    test "respeita code e expires_at quando fornecidos explicitamente" do
      inviter = user_fixture()
      custom_expires_at = ~U[2027-01-15 18:30:00Z]
      custom_code = "codigo-manual-123"

      changeset =
        Invite.create_changeset(%Invite{}, %{
          inviter_id: inviter.id,
          code: custom_code,
          expires_at: custom_expires_at
        })

      assert changeset.valid?
      assert get_change(changeset, :code) == custom_code
      assert get_change(changeset, :expires_at) == custom_expires_at
    end

    test "falha quando inviter_id está ausente" do
      changeset = Invite.create_changeset(%Invite{}, %{})

      refute changeset.valid?
      assert "can't be blank" in errors_on(changeset).inviter_id
    end

    test "ignora mass assignment de used_by_id e used_at" do
      inviter = user_fixture()
      other_user = user_fixture()

      changeset =
        Invite.create_changeset(%Invite{}, %{
          inviter_id: inviter.id,
          used_by_id: other_user.id,
          used_at: ~U[2026-12-01 12:00:00Z]
        })

      assert changeset.valid?
      assert get_change(changeset, :used_by_id) == nil
      assert get_change(changeset, :used_at) == nil
    end

    test "falha via foreign_key_constraint ao inserir com inviter_id inexistente no banco" do
      changeset = Invite.create_changeset(%Invite{}, %{inviter_id: -1})

      assert {:error, changeset} = Repo.insert(changeset)
      assert "does not exist" in errors_on(changeset).inviter_id
    end

    test "falha via unique_constraint ao inserir dois convites com o mesmo code" do
      inviter = user_fixture()
      duplicate_code = "codigo-unico-repetido"

      invite_fixture(%{inviter_id: inviter.id, code: duplicate_code})

      changeset =
        Invite.create_changeset(%Invite{}, %{
          inviter_id: inviter.id,
          code: duplicate_code
        })

      assert {:error, changeset} = Repo.insert(changeset)
      assert "has already been taken" in errors_on(changeset).code
    end
  end

  describe "use_changeset/3" do
    test "preenche used_by_id e used_at corretamente e persiste no banco" do
      invite = invite_fixture()
      guest = user_fixture()
      used_at = ~U[2026-12-02 10:15:30Z]

      changeset = Invite.use_changeset(invite, guest, used_at)

      assert changeset.valid?
      assert get_change(changeset, :used_by_id) == guest.id
      assert get_change(changeset, :used_at) == used_at

      assert {:ok, updated_invite} = Repo.update(changeset)
      assert updated_invite.used_by_id == guest.id
      assert updated_invite.used_at == used_at
    end

    test "falha quando o usuário informado não possui id" do
      invite = invite_fixture()
      changeset = Invite.use_changeset(invite, %User{id: nil}, ~U[2026-12-02 10:15:30Z])

      refute changeset.valid?
      assert "can't be blank" in errors_on(changeset).used_by_id
    end

    test "falha via foreign_key_constraint quando used_by_id não existe no banco" do
      invite = invite_fixture()
      nonexistent_user = %User{id: -1}

      changeset = Invite.use_changeset(invite, nonexistent_user, ~U[2026-12-02 10:15:30Z])

      assert {:error, changeset} = Repo.update(changeset)
      assert "does not exist" in errors_on(changeset).used_by_id
    end
  end

  describe "valid?/2" do
    setup do
      %{now: ~U[2026-12-02 12:00:00Z]}
    end

    test "retorna true quando used_at é nil e expires_at está 1 segundo à frente de now", %{
      now: now
    } do
      invite = %Invite{used_at: nil, expires_at: DateTime.add(now, 1, :second)}
      assert Invite.valid?(invite, now)
    end

    test "retorna false na fronteira exata expires_at == now", %{now: now} do
      invite = %Invite{used_at: nil, expires_at: now}
      refute Invite.valid?(invite, now)
    end

    test "retorna false quando expires_at está 1 segundo no passado", %{now: now} do
      invite = %Invite{used_at: nil, expires_at: DateTime.add(now, -1, :second)}
      refute Invite.valid?(invite, now)
    end

    test "retorna false quando used_at está preenchido mesmo com expires_at no futuro", %{
      now: now
    } do
      invite = %Invite{
        used_at: DateTime.add(now, -60, :second),
        expires_at: DateTime.add(now, 3600, :second)
      }

      refute Invite.valid?(invite, now)
    end

    test "retorna false quando expires_at é nil", %{now: now} do
      invite = %Invite{used_at: nil, expires_at: nil}
      refute Invite.valid?(invite, now)
    end
  end

  describe "integridade referencial no banco (Postgres)" do
    test "deletar o inviter remove seus convites em cascata (on_delete: :delete_all)" do
      inviter = user_fixture()
      invite_1 = invite_fixture(%{inviter_id: inviter.id})
      invite_2 = invite_fixture(%{inviter_id: inviter.id})

      Repo.delete!(inviter)

      assert Repo.get(Invite, invite_1.id) == nil
      assert Repo.get(Invite, invite_2.id) == nil
    end

    test "deletar used_by mantém o convite com used_at preservado e used_by_id == nil (on_delete: :nilify_all)" do
      inviter = user_fixture()
      guest = user_fixture()
      used_at = ~U[2026-12-02 15:00:00Z]

      invite = invite_fixture(%{inviter_id: inviter.id})

      {:ok, used_invite} =
        invite
        |> Invite.use_changeset(guest, used_at)
        |> Repo.update()

      assert used_invite.used_by_id == guest.id
      assert used_invite.used_at == used_at

      Repo.delete!(guest)

      reloaded_invite = Repo.get!(Invite, used_invite.id)
      assert reloaded_invite.used_by_id == nil
      assert reloaded_invite.used_at == used_at
      assert reloaded_invite.inviter_id == inviter.id
    end
  end
end
