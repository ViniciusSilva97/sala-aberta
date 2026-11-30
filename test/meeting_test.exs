defmodule SalaAberta.MeetingTest do
  use ExUnit.Case, async: true
  alias SalaAberta.Meeting

  test "convite individual com rotação e revogação imediatas" do
    {:ok, room, host} = Meeting.start_link(24, 48)
    {:ok, old} = Meeting.invite(room, host)
    assert {:ok, %{hours: %{chat: 24, file: 48}}} = Meeting.policy(room, old)
    {:ok, guest} = Meeting.invite(room, host)
    assert {:error, :denied} = Meeting.policy(room, old)

    for action <- [&Meeting.revoke/2, &Meeting.invite/2, &Meeting.close/2] do
      assert {:error, :denied} = action.(room, guest)
    end

    assert :ok = Meeting.revoke(room, host)
    assert :ok = Meeting.revoke(room, host)
    assert {:error, :denied} = Meeting.policy(room, guest)
    assert {:error, :denied} = Meeting.policy(room, nil)
  end

  test "salas isoladas e encerramento preserva consulta pelo convidado vigente" do
    {:ok, first, host} = Meeting.start_link(1, 1)
    {:ok, other, _host} = Meeting.start_link(1, 2)
    {:ok, guest} = Meeting.invite(first, host)
    assert {:error, :denied} = Meeting.policy(other, guest)
    assert {:error, :denied} = Meeting.invite(other, host)
    assert :ok = Meeting.close(first, host)
    assert {:ok, %{closed_at: %DateTime{} = ended}} = Meeting.policy(first, guest)
    assert :ok = Meeting.close(first, host)
    assert {:ok, %{closed_at: ^ended}} = Meeting.policy(first, host)
    assert {:error, :denied} = Meeting.invite(first, host)
    assert :ok = Meeting.revoke(first, host)
    assert {:error, :denied} = Meeting.policy(first, guest)
  end
end
