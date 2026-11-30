defmodule SalaAberta.Room do
  @moduledoc "Política de disponibilidade de conteúdo de uma reunião."
  @enforce_keys [:hours]
  defstruct [:hours, :closed_at]

  def new(chat_hours, file_hours)
      when chat_hours in 1..168 and file_hours in 1..168 do
    {:ok, %__MODULE__{hours: %{chat: chat_hours, file: file_hours}}}
  end

  def new(_, _), do: {:error, :invalid_retention}

  def close(%__MODULE__{closed_at: nil} = room, %DateTime{} = now) do
    %{room | closed_at: now}
  end

  def close(%__MODULE__{} = room, %DateTime{}), do: room

  def available?(%__MODULE__{closed_at: nil}, kind, %DateTime{}) when kind in [:chat, :file],
    do: true

  def available?(%__MODULE__{} = room, kind, %DateTime{} = now) when kind in [:chat, :file] do
    deadline = DateTime.add(room.closed_at, Map.fetch!(room.hours, kind) * 3600, :second)
    DateTime.compare(now, deadline) == :lt
  end
end
