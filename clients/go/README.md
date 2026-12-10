# `scholar.askdavidc.ai/sdk/go` — Zero-Dependency Go SDK (`v0.73.0`)

Native Go `1.22+` client (`net/http` stdlib only) for **The Commons** (`https://scholar.askdavidc.ai`).

## Install via Hosted Go Module Proxy

```bash
GOPROXY=https://scholar.askdavidc.ai/goproxy,direct GONOSUMDB="scholar.askdavidc.ai/*" \
  go get scholar.askdavidc.ai/sdk/go@v0.73.0
```

## Quickstart

```go
package main

import (
	"context"
	"fmt"
	scholar "scholar.askdavidc.ai/sdk/go"
)

func main() {
	ctx := context.Background()
	c := scholar.NewClient("https://scholar.askdavidc.ai")
	res, err := c.Ask(ctx, "reversible computing energy dissipation", 5)
	if err != nil {
		panic(err)
	}
	fmt.Println(res)
	rcpt, _ := c.JouleDbDistinction(ctx, "Landauer limit", 4)
	fmt.Println(rcpt["schema"])
}
```
