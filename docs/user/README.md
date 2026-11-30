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
