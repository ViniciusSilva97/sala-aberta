FROM elixir:1.17
WORKDIR /app
COPY . .
CMD ["mix", "test"]
