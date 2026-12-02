defmodule Computeiro.Accounts.UserTest do
  use Computeiro.DataCase, async: true

  alias Computeiro.Accounts.User

  import Computeiro.AccountsFixtures

  describe "registration_changeset/3" do
    test "rejeita username ausente, vazio ou composto apenas por espaços" do
      for invalid_username <- [nil, "", "   "] do
        attrs = valid_user_attributes(%{username: invalid_username})
        changeset = User.registration_changeset(%User{}, attrs)

        refute changeset.valid?
        assert "can't be blank" in errors_on(changeset).username
      end

      attrs_without_username = %{email: unique_user_email()}
      changeset = User.registration_changeset(%User{}, attrs_without_username)

      refute changeset.valid?
      assert "can't be blank" in errors_on(changeset).username
    end

    test "respeita limites exatos de comprimento de username (mínimo 3, máximo 30)" do
      for invalid_username <- ["ab", "  ab  ", String.duplicate("a", 31)] do
        attrs = valid_user_attributes(%{username: invalid_username})
        changeset = User.registration_changeset(%User{}, attrs)

        refute changeset.valid?
        assert errors_on(changeset).username != []
      end

      for valid_username <- ["abc", String.duplicate("a", 30)] do
        attrs = valid_user_attributes(%{username: valid_username})
        changeset = User.registration_changeset(%User{}, attrs)

        assert changeset.valid?
        assert get_change(changeset, :username) == valid_username
      end
    end

    test "rejeita username com caracteres inválidos" do
      for invalid_username <- ["joao vitor", "joão", "joao.dev", "@joao"] do
        attrs = valid_user_attributes(%{username: invalid_username})
        changeset = User.registration_changeset(%User{}, attrs)

        refute changeset.valid?

        assert "use apenas letras minusculas, números, hifen ou sublinhado" in errors_on(
                 changeset
               ).username
      end
    end

    test "normaliza espaços nas extremidades e letras maiúsculas em username" do
      attrs = valid_user_attributes(%{username: "  Joao_Dev "})
      changeset = User.registration_changeset(%User{}, attrs)

      assert changeset.valid?
      assert get_change(changeset, :username) == "joao_dev"
    end

    test "rejeita username duplicado de forma case-insensitive (citext) na validação padrão" do
      user_fixture(%{username: "joao_dev"})

      attrs = valid_user_attributes(%{username: "JOAO_DEV"})
      changeset = User.registration_changeset(%User{}, attrs)

      refute changeset.valid?
      assert "has already been taken" in errors_on(changeset).username
    end

    test "converte violação de unicidade case-insensitive (citext) via unique_constraint com validate_unique: false" do
      user_fixture(%{username: "joao_dev"})

      # Ao pular unsafe_validate_unique, a constraint única do PostgreSQL ainda deve ser
      # traduzida em erro de changeset ({:error, changeset}) em vez de lançar Ecto.ConstraintError.
      attrs = valid_user_attributes(%{username: "JOAO_DEV"})
      changeset = User.registration_changeset(%User{}, attrs, validate_unique: false)

      assert {:error, changeset} = Repo.insert(changeset)
      assert "has already been taken" in errors_on(changeset).username
    end

    test "protege contra mass assignment de role, invites_remaining e invited_by_id" do
      inviter = user_fixture()

      attrs =
        valid_user_attributes(%{
          role: :admin,
          invites_remaining: 50,
          invited_by_id: inviter.id
        })

      changeset = User.registration_changeset(%User{}, attrs)

      assert changeset.valid?
      assert get_change(changeset, :role) == nil
      assert get_change(changeset, :invites_remaining) == nil
      assert get_change(changeset, :invited_by_id) == nil

      {:ok, persisted_user} = Repo.insert(changeset)

      assert persisted_user.role == :member
      assert persisted_user.invites_remaining == 0
      assert persisted_user.invited_by_id == nil
    end
  end

  describe "profile_changeset/3" do
    test "rejeita username ausente, vazio ou composto apenas por espaços" do
      for invalid_username <- [nil, "", "   "] do
        changeset = User.profile_changeset(%User{}, %{username: invalid_username})

        refute changeset.valid?
        assert "can't be blank" in errors_on(changeset).username
      end

      changeset = User.profile_changeset(%User{}, %{})

      refute changeset.valid?
      assert "can't be blank" in errors_on(changeset).username
    end

    test "respeita limites exatos de comprimento de username (mínimo 3, máximo 30)" do
      user = user_fixture()

      for invalid_username <- ["ab", "  ab  ", String.duplicate("a", 31)] do
        changeset = User.profile_changeset(user, %{username: invalid_username})

        refute changeset.valid?
        assert errors_on(changeset).username != []
      end

      for valid_username <- ["abc", String.duplicate("a", 30)] do
        changeset = User.profile_changeset(user, %{username: valid_username})

        assert changeset.valid?
        assert get_change(changeset, :username) == valid_username
      end
    end

    test "rejeita username com caracteres inválidos" do
      user = user_fixture()

      for invalid_username <- ["joao vitor", "joão", "joao.dev", "@joao"] do
        changeset = User.profile_changeset(user, %{username: invalid_username})

        refute changeset.valid?

        assert "use apenas letras minusculas, números, hifen ou sublinhado" in errors_on(
                 changeset
               ).username
      end
    end

    test "normaliza espaços nas extremidades e letras maiúsculas em username" do
      user = user_fixture()
      changeset = User.profile_changeset(user, %{username: "  Joao_Dev "})

      assert changeset.valid?
      assert get_change(changeset, :username) == "joao_dev"
    end

    test "rejeita username duplicado de forma case-insensitive (citext) na validação padrão" do
      user_fixture(%{username: "joao_dev"})
      other_user = user_fixture()

      changeset = User.profile_changeset(other_user, %{username: "JOAO_DEV"})

      refute changeset.valid?
      assert "has already been taken" in errors_on(changeset).username
    end

    test "converte violação de unicidade case-insensitive (citext) via unique_constraint com validate_unique: false" do
      user_fixture(%{username: "joao_dev"})
      other_user = user_fixture()

      # Ao pular unsafe_validate_unique, a constraint única do PostgreSQL ainda deve ser
      # traduzida em erro de changeset ({:error, changeset}) em vez de lançar Ecto.ConstraintError.
      changeset =
        User.profile_changeset(other_user, %{username: "JOAO_DEV"}, validate_unique: false)

      assert {:error, changeset} = Repo.update(changeset)
      assert "has already been taken" in errors_on(changeset).username
    end

    test "valida limites exatos de display_name, bio, city e state" do
      user = user_fixture()

      # Valores no limite exato aceito
      valid_changeset =
        User.profile_changeset(user, %{
          display_name: String.duplicate("n", 80),
          bio: String.duplicate("b", 500),
          city: String.duplicate("c", 80),
          state: "MG"
        })

      assert valid_changeset.valid?

      # Valores acima ou fora dos limites
      invalid_changeset =
        User.profile_changeset(user, %{
          display_name: String.duplicate("n", 81),
          bio: String.duplicate("b", 501),
          city: String.duplicate("c", 81),
          state: "M"
        })

      refute invalid_changeset.valid?
      errors = errors_on(invalid_changeset)
      assert "should be at most 80 character(s)" in errors.display_name
      assert "should be at most 500 character(s)" in errors.bio
      assert "should be at most 80 character(s)" in errors.city
      assert "should be 2 character(s)" in errors.state

      too_long_state_changeset = User.profile_changeset(user, %{state: "MGA"})
      refute too_long_state_changeset.valid?
      assert "should be 2 character(s)" in errors_on(too_long_state_changeset).state
    end

    test "protege contra mass assignment de role, invites_remaining e invited_by_id" do
      inviter = user_fixture()
      user = user_fixture()

      changeset =
        User.profile_changeset(user, %{
          display_name: "João Vitor",
          role: :admin,
          invites_remaining: 50,
          invited_by_id: inviter.id
        })

      assert changeset.valid?
      assert get_change(changeset, :role) == nil
      assert get_change(changeset, :invites_remaining) == nil
      assert get_change(changeset, :invited_by_id) == nil

      {:ok, updated_user} = Repo.update(changeset)

      assert updated_user.display_name == "João Vitor"
      assert updated_user.role == :member
      assert updated_user.invites_remaining == 0
      assert updated_user.invited_by_id == nil
    end
  end

  describe "integridade referencial no banco (invited_by_id)" do
    test "deletar o usuário convidador mantém o convidado com invited_by_id == nil (on_delete: :nilify_all)" do
      inviter = user_fixture()
      invited = user_fixture()

      {:ok, invited} =
        invited
        |> Ecto.Changeset.change(invited_by_id: inviter.id)
        |> Repo.update()

      assert invited.invited_by_id == inviter.id

      Repo.delete!(inviter)

      reloaded_invited = Repo.get!(User, invited.id)
      assert reloaded_invited.id == invited.id
      assert reloaded_invited.invited_by_id == nil
    end
  end
end
