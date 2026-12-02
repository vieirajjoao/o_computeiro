defmodule Computeiro.Accounts.Invite do
  use Ecto.Schema
  import Ecto.Changeset

  alias Computeiro.Accounts.User

  @code_bytes 12
  @default_expiration_days 7
  schema "invites" do
    field :code, :string
    field :expires_at, :utc_datetime
    field :used_at, :utc_datetime

    belongs_to :inviter, User
    belongs_to :used_by, User

    timestamps(type: :utc_datetime)
  end

  @doc """
  Gera um código aleatório seguro e amigável para URLs (ex:"xK9pQ2mN7vR1aB4c").
  """
  def generate_code do
    @code_bytes
    |> :crypto.strong_rand_bytes()
    |> Base.url_encode64(padding: false)
  end

  @doc """
  Changeset para criação de um novo convite.
  Define `code` e `expires_at` automaticamente se não forem informados.
  """
  def create_changeset(invite, attrs \\ %{}) do
    invite
    |> cast(attrs, [:inviter_id, :expires_at, :code])
    |> maybe_put_code()
    |> maybe_put_expires_at()
    |> validate_required([:code, :inviter_id, :expires_at])
    |> unique_constraint(:code)
    |> foreign_key_constraint(:inviter_id)
  end

  @doc """
  Changeset para marcar um convite como utilizado por um usuário.
  """
  def use_changeset(invite, %User{id: user_id}, now \\ DateTime.utc_now(:second)) do
    invite
    |> change(%{used_by_id: user_id, used_at: now})
    |> validate_required([:used_by_id])
    |> foreign_key_constraint(:used_by_id)
  end

  @doc """
  Função pur que verifica se o convite ainda pode ser usado.
  """
  def valid?(invite, now \\ DateTime.utc_now(:second))

  def valid?(%__MODULE__{used_at: nil, expires_at: %DateTime{} = expires_at}, now) do
    DateTime.compare(expires_at, now) == :gt
  end

  def valid?(%__MODULE__{}, _now), do: false

  defp maybe_put_code(changeset) do
    case get_field(changeset, :code) do
      nil -> put_change(changeset, :code, generate_code())
      _ -> changeset
    end
  end

  defp maybe_put_expires_at(changeset) do
    case get_field(changeset, :expires_at) do
      nil ->
        expires_at =
          DateTime.utc_now(:second)
          |> DateTime.add(@default_expiration_days, :day)

        put_change(changeset, :expires_at, expires_at)

      _ ->
        changeset
    end
  end
end
