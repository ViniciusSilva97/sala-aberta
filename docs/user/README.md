# Política de retenção

Em `iex -S mix`, experimente:

```elixir
alias SalaAberta.Room
{:ok, room} = Room.new(24, 48)
now = DateTime.utc_now()
closed = Room.close(room, now)
Room.available?(closed, :chat, DateTime.add(now, 86400)) # false
Room.available?(closed, :file, DateTime.add(now, 86400)) # true
```

## Convite individual

Na raiz, abra `iex -S mix` e execute:

```elixir
alias SalaAberta.Meeting
{:ok, sala, anfitriao} = Meeting.start_link(24, 48)
{:ok, convite} = Meeting.invite(sala, anfitriao)
Meeting.policy(sala, convite)
Meeting.revoke(sala, anfitriao)
Meeting.policy(sala, convite) # {:error, :denied}
```

Cada emissão substitui o convite anterior. Encerrar com `Meeting.close/2` fixa o início dos prazos e mantém a consulta da política pelo convidado enquanto seu convite estiver vigente. A revogação funciona também após o encerramento. Esta versão usa memória do processo e uma interface IEx. Reiniciar a aplicação encerra as salas locais.
