// CommonsScholarClient.cs — Zero-Dependency Native C# / .NET SDK (v0.73.0)
using System.Net.Http.Headers;
using System.Text;
using System.Text.Json;

namespace CommonsScholar;

public sealed class CommonsScholarClient
{
    public const string SdkVersion = "0.73.0";
    private readonly HttpClient _http;
    public string BaseUrl { get; }

    public CommonsScholarClient(string baseUrl = "https://scholar.askdavidc.ai", string? bearerToken = null, HttpClient? httpClient = null)
    {
        BaseUrl = string.IsNullOrWhiteSpace(baseUrl) ? "https://scholar.askdavidc.ai" : baseUrl.TrimEnd('/');
        _http = httpClient ?? new HttpClient { Timeout = TimeSpan.FromSeconds(30) };
        _http.DefaultRequestHeaders.Accept.Add(new MediaTypeWithQualityHeaderValue("application/json"));
        _http.DefaultRequestHeaders.UserAgent.ParseAdd("commons-scholar-dotnet/0.73.0");
        if (!string.IsNullOrWhiteSpace(bearerToken))
        {
            _http.DefaultRequestHeaders.Authorization = new AuthenticationHeaderValue("Bearer", bearerToken);
        }
    }

    public string BuildUrl(string route, IDictionary<string, string>? query = null)
    {
        var path = route.StartsWith('/') ? route : "/" + route;
        if (query is null || query.Count == 0) return BaseUrl + path;
        var pairs = query
            .Where(kv => !string.IsNullOrEmpty(kv.Value))
            .Select(kv => $"{Uri.EscapeDataString(kv.Key)}={Uri.EscapeDataString(kv.Value)}")
            .ToArray();
        return pairs.Length == 0 ? BaseUrl + path : $"{BaseUrl}{path}?{string.Join("&", pairs)}";
    }

    public async Task<JsonDocument> GetJsonAsync(string route, IDictionary<string, string>? query = null, CancellationToken ct = default)
    {
        using var resp = await _http.GetAsync(BuildUrl(route, query), ct).ConfigureAwait(false);
        resp.EnsureSuccessStatusCode();
        var stream = await resp.Content.ReadAsStreamAsync(ct).ConfigureAwait(false);
        return await JsonDocument.ParseAsync(stream, cancellationToken: ct).ConfigureAwait(false);
    }

    public async Task<JsonDocument> PostJsonAsync(string route, object payload, CancellationToken ct = default)
    {
        var raw = JsonSerializer.Serialize(payload);
        using var content = new StringContent(raw, Encoding.UTF8, "application/json");
        using var resp = await _http.PostAsync(BuildUrl(route), content, ct).ConfigureAwait(false);
        resp.EnsureSuccessStatusCode();
        var stream = await resp.Content.ReadAsStreamAsync(ct).ConfigureAwait(false);
        return await JsonDocument.ParseAsync(stream, cancellationToken: ct).ConfigureAwait(false);
    }

    public Task<JsonDocument> AskAsync(string query, int top = 6, CancellationToken ct = default) =>
        GetJsonAsync("/api/ask", new Dictionary<string, string> { ["q"] = query, ["top"] = top.ToString() }, ct);

    public Task<JsonDocument> ChatCompletionsAsync(string prompt, string model = "scholar-grounded", CancellationToken ct = default) =>
        PostJsonAsync("/v1/chat/completions", new
        {
            model,
            messages = new[] { new { role = "user", content = prompt } },
            stream = false
        }, ct);

    public Task<JsonDocument> A2ASendAsync(string text, string skillId = "commons_ask", CancellationToken ct = default) =>
        PostJsonAsync("/a2a", new
        {
            jsonrpc = "2.0",
            id = 1,
            method = "message/send",
            @params = new
            {
                skillId,
                message = new { role = "user", parts = new[] { new { kind = "text", text } } }
            }
        }, ct);

    public Task<JsonDocument> ReferenceAsync(string slug, string query = "", object? customBody = null, CancellationToken ct = default)
    {
        var route = "/api/reference/" + slug.Trim('/');
        return customBody is not null
            ? PostJsonAsync(route, customBody, ct)
            : GetJsonAsync(route, new Dictionary<string, string> { ["q"] = query }, ct);
    }

    public Task<JsonDocument> ScholarBenchAsync(string query = "", object? customBody = null, CancellationToken ct = default) =>
        ReferenceAsync("scholar-bench", query, customBody, ct);

    public Task<JsonDocument> ScholarBenchLeaderboardAsync(string query = "", CancellationToken ct = default) =>
        GetJsonAsync("/api/reference/scholar-bench", new Dictionary<string, string> { ["mode"] = "leaderboard", ["q"] = query }, ct);

    public Task<JsonDocument> WaldenLineageAsync(string query = "", object? customBody = null, CancellationToken ct = default) =>
        ReferenceAsync("walden-lineage", query, customBody, ct);

    public Task<JsonDocument> TufazipCodecAsync(string query = "", object? customBody = null, CancellationToken ct = default) =>
        ReferenceAsync("tufazip-codec", query, customBody, ct);

    public Task<JsonDocument> Wai1TufaArchiveAsync(string query = "", object? customBody = null, CancellationToken ct = default) =>
        ReferenceAsync("wai1-tufa-archive", query, customBody, ct);

    public Task<JsonDocument> MultimodalMdlSchedulerAsync(string query = "", object? customBody = null, CancellationToken ct = default) =>
        ReferenceAsync("multimodal-mdl-scheduler", query, customBody, ct);

    public Task<JsonDocument> TrainingCommonsAsync(string query = "", object? customBody = null, CancellationToken ct = default) =>
        ReferenceAsync("training-commons", query, customBody, ct);

    public Task<JsonDocument> SdkRegistryAsync(CancellationToken ct = default) =>
        ReferenceAsync("sdk-registry", "", null, ct);

    public Task<JsonDocument> PriorArtAsync(string query, int n = 12, CancellationToken ct = default) =>
        GetJsonAsync("/api/prior-art", new Dictionary<string, string> { ["q"] = query, ["n"] = n.ToString() }, ct);

    public Task<JsonDocument> TruthLockAuditAsync(string refs, CancellationToken ct = default) =>
        PostJsonAsync("/api/truth-lock/audit", new { refs }, ct);

    public Task<JsonDocument> ChannelsAsync(string query = "", CancellationToken ct = default) =>
        GetJsonAsync("/api/channels", new Dictionary<string, string> { ["q"] = query }, ct);

    public Task<JsonDocument> ChannelAsync(string slug, string query = "", int limit = 24, CancellationToken ct = default) =>
        GetJsonAsync("/api/channels/" + slug.Trim('/'), new Dictionary<string, string> { ["q"] = query, ["limit"] = limit.ToString() }, ct);

    public Task<JsonDocument> WatchAsync(string mediaId, string channel = "", CancellationToken ct = default) =>
        GetJsonAsync("/api/watch", new Dictionary<string, string> { ["v"] = mediaId, ["ch"] = channel }, ct);

    public Task<JsonDocument> JouleDbDistinctionAsync(string query, int top = 6, CancellationToken ct = default) =>
        GetJsonAsync("/api/jouledb/distinction", new Dictionary<string, string> { ["q"] = query, ["top"] = top.ToString() }, ct);

    public Task<JsonDocument> DistinctionReceiptAsync(string query, int top = 8, CancellationToken ct = default) =>
        GetJsonAsync("/api/distinction-receipt", new Dictionary<string, string> { ["q"] = query, ["top"] = top.ToString() }, ct);

    public Task<JsonDocument> PricePerDistinctionAsync(string query, int top = 8, CancellationToken ct = default) =>
        DistinctionReceiptAsync(query, top, ct);

    public Task<JsonDocument> CapsulesAsync(string ecosystem = "", CancellationToken ct = default) =>
        GetJsonAsync("/api/capsules", new Dictionary<string, string> { ["ecosystem"] = ecosystem }, ct);

    public Task<JsonDocument> IdentityAsync(string handle, CancellationToken ct = default) =>
        GetJsonAsync("/api/identity/" + handle.Trim().TrimStart('@'), null, ct);

    public Task<JsonDocument> CodingNucleusAsync(string stratum = "", bool full = false, CancellationToken ct = default)
    {
        var q = new Dictionary<string, string>();
        if (!string.IsNullOrEmpty(stratum)) q["stratum"] = stratum;
        if (full) q["full"] = "1";
        return GetJsonAsync("/api/nucleus", q, ct);
    }

    public Task<JsonDocument> NucleusDecomposeAsync(string code, string lang = "rust", CancellationToken ct = default) =>
        PostJsonAsync("/api/nucleus/decompose", new { code, lang }, ct);

    public Task<JsonDocument> NucleusSweepAsync(object files, CancellationToken ct = default) =>
        PostJsonAsync("/api/nucleus/sweep", new { files }, ct);

    public Task<JsonDocument> NucleusRepairAsync(object files, CancellationToken ct = default) =>
        PostJsonAsync("/api/nucleus/repair", new { files }, ct);

    public Task<JsonDocument> LegacyLiftAsync(string code, string dialect = "", CancellationToken ct = default) =>
        PostJsonAsync("/api/nucleus/legacy-lift", new { code, dialect }, ct);

    public Task<JsonDocument> SoftwareFactoryAsync(CancellationToken ct = default) =>
        GetJsonAsync("/api/factory", null, ct);

    public Task<JsonDocument> SoftwareFactoryRunAsync(object payload, CancellationToken ct = default) =>
        PostJsonAsync("/api/factory/run", payload, ct);

    public Task<JsonDocument> PostGitVcsAsync(string tribe = "", CancellationToken ct = default) =>
        GetJsonAsync("/api/vcs", string.IsNullOrEmpty(tribe) ? null : new Dictionary<string, string> { ["tribe"] = tribe }, ct);

    public Task<JsonDocument> PostGitVcsSimulateAsync(object payload, CancellationToken ct = default) =>
        PostJsonAsync("/api/vcs/simulate", payload, ct);

    public Task<JsonDocument> KeplerZeroLlmAsync(string era = "", CancellationToken ct = default) =>
        GetJsonAsync("/api/kepler", string.IsNullOrEmpty(era) ? null : new Dictionary<string, string> { ["era"] = era }, ct);

    public Task<JsonDocument> KeplerSynthesizeAsync(object payload, CancellationToken ct = default) =>
        PostJsonAsync("/api/kepler/synthesize", payload, ct);

    public Task<JsonDocument> OmniCleanroomAsync(string family = "", CancellationToken ct = default) =>
        GetJsonAsync("/api/omni", string.IsNullOrEmpty(family) ? null : new Dictionary<string, string> { ["family"] = family }, ct);

    public Task<JsonDocument> OmniCompileAsync(object payload, CancellationToken ct = default) =>
        PostJsonAsync("/api/omni/compile", payload, ct);

    public Task<JsonDocument> AppBlueprintAsync(string camp = "", CancellationToken ct = default) =>
        GetJsonAsync("/api/blueprint", string.IsNullOrEmpty(camp) ? null : new Dictionary<string, string> { ["camp"] = camp }, ct);

    public Task<JsonDocument> AppBlueprintCompileAsync(object payload, CancellationToken ct = default) =>
        PostJsonAsync("/api/blueprint/compile", payload, ct);

    public Task<JsonDocument> FlightSreAsync(string camp = "", CancellationToken ct = default) =>
        GetJsonAsync("/api/flight", string.IsNullOrEmpty(camp) ? null : new Dictionary<string, string> { ["camp"] = camp }, ct);

    public Task<JsonDocument> FlightSimulateAsync(object payload, CancellationToken ct = default) =>
        PostJsonAsync("/api/flight/simulate", payload, ct);

    public Task<JsonDocument> SurfaceSyncAsync(string camp = "", CancellationToken ct = default) =>
        GetJsonAsync("/api/surface", string.IsNullOrEmpty(camp) ? null : new Dictionary<string, string> { ["camp"] = camp }, ct);

    public Task<JsonDocument> SurfaceCompileAsync(object payload, CancellationToken ct = default) =>
        PostJsonAsync("/api/surface/compile", payload, ct);

    public Task<JsonDocument> FormCleanroomAsync(CancellationToken ct = default) =>
        GetJsonAsync("/api/form", null, ct);

    public Task<JsonDocument> FormVerifyAsync(object payload, CancellationToken ct = default) =>
        PostJsonAsync("/api/form/verify", payload, ct);

    public Task<JsonDocument> HourglassV1Async(CancellationToken ct = default) =>
        GetJsonAsync("/api/hourglass", null, ct);

    public Task<JsonDocument> HourglassVerifyAsync(object payload, CancellationToken ct = default) =>
        PostJsonAsync("/api/hourglass/verify", payload, ct);

    public Task<JsonDocument> CospanInterfacesAsync(CancellationToken ct = default) =>
        GetJsonAsync("/api/cospan", null, ct);

    public Task<JsonDocument> CospanVerifyAsync(object payload, CancellationToken ct = default) =>
        PostJsonAsync("/api/cospan/verify", payload, ct);

    public Task<JsonDocument> FabricR1R5Async(CancellationToken ct = default) =>
        GetJsonAsync("/api/fabric", null, ct);

    public Task<JsonDocument> FabricVerifyAsync(object payload, CancellationToken ct = default) =>
        PostJsonAsync("/api/fabric/verify", payload, ct);

    public Task<JsonDocument> OpenStandardsAsync(CancellationToken ct = default) =>
        GetJsonAsync("/api/standards", null, ct);

    public Task<JsonDocument> StandardsVerifyAsync(object payload, CancellationToken ct = default) =>
        PostJsonAsync("/api/standards/verify", payload, ct);

    public Task<JsonDocument> Substrate24Async(CancellationToken ct = default) =>
        GetJsonAsync("/api/substrate", null, ct);

    public Task<JsonDocument> SubstrateVerifyAsync(object payload, CancellationToken ct = default) =>
        PostJsonAsync("/api/substrate/verify", payload, ct);

    public Task<JsonDocument> LiquidSiliconAsync(CancellationToken ct = default) =>
        GetJsonAsync("/api/silicon", null, ct);

    public Task<JsonDocument> LiquidSiliconVerifyAsync(object payload, CancellationToken ct = default) =>
        PostJsonAsync("/api/silicon/verify", payload, ct);

    public Task<JsonDocument> QuantumSpiceAsync(CancellationToken ct = default) =>
        GetJsonAsync("/api/quantum", null, ct);

    public Task<JsonDocument> QuantumVerifyAsync(object payload, CancellationToken ct = default) =>
        PostJsonAsync("/api/quantum/verify", payload, ct);

    public Task<JsonDocument> FormulaicDreamingAsync(CancellationToken ct = default) =>
        GetJsonAsync("/api/dreaming", null, ct);

    public Task<JsonDocument> DreamingVerifyAsync(object payload, CancellationToken ct = default) =>
        PostJsonAsync("/api/dreaming/verify", payload, ct);

    public Task<JsonDocument> UcbBondingAsync(CancellationToken ct = default) =>
        GetJsonAsync("/api/bonding", null, ct);

    public Task<JsonDocument> BondingVerifyAsync(object payload, CancellationToken ct = default) =>
        PostJsonAsync("/api/bonding/verify", payload, ct);

    public Task<JsonDocument> UcbThreebodyAsync(CancellationToken ct = default) =>
        GetJsonAsync("/api/threebody", null, ct);

    public Task<JsonDocument> ThreebodyVerifyAsync(object payload, CancellationToken ct = default) =>
        PostJsonAsync("/api/threebody/verify", payload, ct);

    public Task<JsonDocument> UcbLstarAsync(CancellationToken ct = default) =>
        GetJsonAsync("/api/lstar", null, ct);

    public Task<JsonDocument> LstarVerifyAsync(object payload, CancellationToken ct = default) =>
        PostJsonAsync("/api/lstar/verify", payload, ct);

    public Task<JsonDocument> GlobalCoverageAsync(CancellationToken ct = default) =>
        GetJsonAsync("/api/global-coverage", null, ct);

    public Task<JsonDocument> GlobalCoverageVerifyAsync(object payload, CancellationToken ct = default) =>
        PostJsonAsync("/api/global-coverage/verify", payload, ct);

    public Task<JsonDocument> UcbLiquidAsync(CancellationToken ct = default) =>
        GetJsonAsync("/api/liquid", null, ct);

    public Task<JsonDocument> LiquidVerifyAsync(object payload, CancellationToken ct = default) =>
        PostJsonAsync("/api/liquid/verify", payload, ct);

    public Task<JsonDocument> UcbTreesitterAsync(CancellationToken ct = default) =>
        GetJsonAsync("/api/treesitter", null, ct);

    public Task<JsonDocument> TreesitterVerifyAsync(object payload, CancellationToken ct = default) =>
        PostJsonAsync("/api/treesitter/verify", payload, ct);

    public Task<JsonDocument> ScholarPicksAsync(CancellationToken ct = default) =>
        GetJsonAsync("/api/picks", null, ct);

    public Task<JsonDocument> PicksVerifyAsync(object payload, CancellationToken ct = default) =>
        PostJsonAsync("/api/picks/verify", payload, ct);

    public Task<JsonDocument> ScientificPlatesAsync(string? plateId = null, CancellationToken ct = default) =>
        GetJsonAsync(string.IsNullOrEmpty(plateId) ? "/api/plates" : $"/api/plates?plate_id={Uri.EscapeDataString(plateId)}", null, ct);

    public Task<JsonDocument> NativeAppsAsync(CancellationToken ct = default) =>
        GetJsonAsync("/api/apps", null, ct);

    public Task<JsonDocument> DialStationsAsync(string? region = null, string? mood = null, CancellationToken ct = default)
    {
        var qs = new List<string>();
        if (!string.IsNullOrEmpty(region)) qs.Add($"region={Uri.EscapeDataString(region)}");
        if (!string.IsNullOrEmpty(mood)) qs.Add($"mood={Uri.EscapeDataString(mood)}");
        var path = qs.Count == 0 ? "/api/dial" : "/api/dial?" + string.Join("&", qs);
        return GetJsonAsync(path, null, ct);
    }

    public Task<JsonDocument> DialVerifyAsync(object payload, CancellationToken ct = default) =>
        PostJsonAsync("/api/dial/verify", payload, ct);
}
