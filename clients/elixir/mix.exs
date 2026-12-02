defmodule CommonsScholar.MixProject do
  use Mix.Project

  @version "0.67.0"

  def project do
    [
      app: :commons_scholar,
      version: @version,
      elixir: "~> 1.15",
      start_permanent: Mix.env() == :prod,
      description: "Zero-dependency Elixir / OTP BEAM SDK for Commons Scholar (Ask, L0, OpenAI /v1, A2A, ACP, ScholarBench-2026, OpenAlex Walden Lineage, Tufazip & Croissant 1.1).",
      package: package(),
      deps: []
    ]
  end

  def application do
    [extra_applications: [:logger, :inets, :ssl]]
  end

  defp package do
    [
      licenses: ["AGPL-3.0-or-later"],
      links: %{
        "Docs" => "https://scholar.askdavidc.ai/docs",
        "OpenAPI" => "https://scholar.askdavidc.ai/openapi.yaml"
      }
    ]
  end
end
