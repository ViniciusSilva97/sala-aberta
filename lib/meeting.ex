defmodule SalaAberta.Meeting do
  @moduledoc """
  Uma reunião local. A chave do anfitrião administra o convite de um convidado.
  O processo serializa a troca de convites e a consulta dos dados protegidos.
  """
  alias SalaAberta.Room

  def start_link(chat_hours, file_hours) do
    host = token()

    with {:ok, room} <- Room.new(chat_hours, file_hours),
         {:ok, pid} <-
           Agent.start_link(fn ->
             %{room: room, host: hash(host), guest: nil}
           end) do
      {:ok, pid, host}
    end
  end

  @doc "Emite um novo convite e invalida o anterior."
  def invite(pid, host) do
    Agent.get_and_update(pid, fn state ->
      if matches?(state.host, host) and is_nil(state.room.closed_at) do
        guest = token()
        {{:ok, guest}, %{state | guest: hash(guest)}}
      else
        {{:error, :denied}, state}
      end
    end)
  end

  def revoke(pid, host) do
    Agent.get_and_update(pid, fn state ->
      if matches?(state.host, host) do
        {:ok, %{state | guest: nil}}
      else
        {{:error, :denied}, state}
      end
    end)
  end

  def close(pid, host) do
    Agent.get_and_update(pid, fn state ->
      if matches?(state.host, host) do
        {:ok, %{state | room: Room.close(state.room, DateTime.utc_now())}}
      else
        {{:error, :denied}, state}
      end
    end)
  end

  @doc "Consulta a política da sala com a credencial apresentada em cada operação."
  def policy(pid, credential) do
    Agent.get(pid, fn state ->
      if matches?(state.host, credential) or matches?(state.guest, credential) do
        {:ok, %{hours: state.room.hours, closed_at: state.room.closed_at}}
      else
        {:error, :denied}
      end
    end)
  end

  defp token, do: :crypto.strong_rand_bytes(32) |> Base.url_encode64(padding: false)
  defp hash(value), do: :crypto.hash(:sha256, value)

  defp matches?(digest, value) when is_binary(digest) and is_binary(value),
    do: :crypto.hash_equals(digest, hash(value))

  defp matches?(_, _), do: false
end
