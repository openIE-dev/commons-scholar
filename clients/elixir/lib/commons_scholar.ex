defmodule CommonsScholar do
  @moduledoc """
  Zero-dependency Native Elixir / OTP BEAM client v0.48.0 for Commons Scholar (`https://scholar.askdavidc.ai`).
  Uses OTP `:httpc` for grounded 7-Axis Ask, L0 Competence, OpenAI `/v1`, A2A 1.0, ACP,
  ScholarBench-2026 Leaderboard (`Brier` + `ECE`), OpenAlex Walden Lineage (`DataCite 4.5`),
  Tufa-Micro Codec, WAI1-TUFA R2 Shards, and Croissant 1.1 Training Commons APIs.
  """

  @sdk_version "0.55.0"
  @default_base "https://scholar.askdavidc.ai"

  def sdk_version, do: @sdk_version

  def get_raw(route, query \\ [], base_url \\ @default_base) do
    :inets.start()
    :ssl.start()
    root = String.trim_trailing(base_url, "/")
    path = if String.starts_with?(route, "/"), do: route, else: "/" <> route
    qs = URI.encode_query(query)
    full = if qs == "", do: root <> path, else: root <> path <> "?" <> qs
    headers = [{~c"accept", ~c"application/json"}, {~c"user-agent", ~c"commons-scholar-elixir/0.55.0"}]

    case :httpc.request(:get, {String.to_charlist(full), headers}, [], body_format: :binary) do
      {:ok, {{_, code, _}, _, body}} when code in 200..299 -> {:ok, body}
      {:ok, {{_, code, _}, _, body}} -> {:error, {:http_status, code, body}}
      {:error, reason} -> {:error, reason}
    end
  end

  def post_raw(route, json_body, base_url \\ @default_base) do
    :inets.start()
    :ssl.start()
    root = String.trim_trailing(base_url, "/")
    path = if String.starts_with?(route, "/"), do: route, else: "/" <> route
    full = root <> path
    headers = [{~c"accept", ~c"application/json"}, {~c"user-agent", ~c"commons-scholar-elixir/0.55.0"}]
    req = {String.to_charlist(full), headers, ~c"application/json", json_body}

    case :httpc.request(:post, req, [], body_format: :binary) do
      {:ok, {{_, code, _}, _, body}} when code in 200..299 -> {:ok, body}
      {:ok, {{_, code, _}, _, body}} -> {:error, {:http_status, code, body}}
      {:error, reason} -> {:error, reason}
    end
  end

  def ask_raw(query, top \\ 6, base_url \\ @default_base) do
    get_raw("/api/ask", [q: query, top: Integer.to_string(top)], base_url)
  end

  def reference_raw(slug, query \\ "", base_url \\ @default_base) do
    clean = String.trim(slug, "/")
    get_raw("/api/reference/" <> clean, [q: query], base_url)
  end

  def scholar_bench_raw(query \\ "", leaderboard \\ false, base_url \\ @default_base) do
    if leaderboard do
      get_raw("/api/reference/scholar-bench", [mode: "leaderboard", q: query], base_url)
    else
      reference_raw("scholar-bench", query, base_url)
    end
  end

  def walden_lineage_raw(query \\ "", base_url \\ @default_base) do
    reference_raw("walden-lineage", query, base_url)
  end

  def tufazip_codec_raw(query \\ "", base_url \\ @default_base) do
    reference_raw("tufazip-codec", query, base_url)
  end

  def wai1_tufa_archive_raw(query \\ "", base_url \\ @default_base) do
    reference_raw("wai1-tufa-archive", query, base_url)
  end

  def multimodal_mdl_scheduler_raw(query \\ "", base_url \\ @default_base) do
    reference_raw("multimodal-mdl-scheduler", query, base_url)
  end

  def training_commons_raw(query \\ "", base_url \\ @default_base) do
    reference_raw("training-commons", query, base_url)
  end

  def sdk_registry_raw(base_url \\ @default_base) do
    reference_raw("sdk-registry", "", base_url)
  end
end
