defmodule SalaAberta.MixProject do
  use Mix.Project

  def project do
    [app: :sala_aberta, version: "0.1.0-dev", elixir: "~> 1.17", deps: []]
  end

  def application, do: [extra_applications: [:logger, :crypto]]
end
