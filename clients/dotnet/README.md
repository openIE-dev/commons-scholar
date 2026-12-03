# `CommonsScholar` — Zero-Dependency C# / .NET 8+ SDK (`v0.68.0`)

Native `.NET 8+` (`System.Net.Http`) client for **The Commons** (`https://scholar.askdavidc.ai`).

## Install via Hosted NuGet v3 Feed

```bash
dotnet add package CommonsScholar --version 0.68.0 \
  --source https://scholar.askdavidc.ai/nuget/v3/index.json
```

## Quickstart

```csharp
using CommonsScholar;

var client = new CommonsScholarClient("https://scholar.askdavidc.ai");
var json = await client.AskAsync("Landauer limit at 300 K", top: 5);
var channels = await client.ChannelsAsync();
var receipt = await client.JouleDbDistinctionAsync("reversible computing", top: 4);
var capsules = await client.CapsulesAsync("science");
```
