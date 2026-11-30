defmodule SalaAberta.RoomTest do
  use ExUnit.Case, async: true
  alias SalaAberta.Room

  test "retém cada tipo até o limite e preserva o primeiro encerramento" do
    start = ~U[2026-01-01 10:00:00Z]
    {:ok, room} = Room.new(1, 2)
    assert Room.available?(room, :chat, start)
    closed = Room.close(room, start)
    later = DateTime.add(start, 3600)
    assert Room.close(closed, later) == closed
    assert Room.available?(closed, :chat, DateTime.add(later, -1))
    refute Room.available?(closed, :chat, later)
    assert Room.available?(closed, :file, later)
    refute Room.available?(closed, :file, DateTime.add(start, 7200))
  end

  test "rejeita prazos fora do intervalo" do
    assert {:error, :invalid_retention} = Room.new(0, 1)
    assert {:error, :invalid_retention} = Room.new(1, 169)
  end
end
