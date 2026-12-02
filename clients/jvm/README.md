# `ai.openie.scholar:commons-scholar` — Zero-Dependency Java / Kotlin / JVM SDK (`v0.64.0`)

Native Java `11+` / Kotlin / Scala (`java.net.http.HttpClient`) client for **The Commons** (`https://scholar.askdavidc.ai`).

## Maven v2 Repository or Single-File Vendor

Repository URL: `https://scholar.askdavidc.ai/maven` (`ai.openie.scholar:commons-scholar:0.64.0`)

```bash
curl -fsSL https://scholar.askdavidc.ai/sdk/jvm -o CommonsScholarClient.java
```

```java
var client = new ai.openie.scholar.CommonsScholarClient("https://scholar.askdavidc.ai");
String askJson = client.askRaw("Landauer limit", 5);
String channelsJson = client.channelsRaw("biology");
String receiptJson = client.jouleDbDistinctionRaw("reversible computing", 4);
String capsulesJson = client.capsulesRaw("science");
```
