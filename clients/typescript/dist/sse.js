/**
 * Parse a Server-Sent Events body into discrete events.
 * Spec-tolerant: ignores comments, requires `event:` + `data:` pairs.
 */
export function* parseSse(body) {
    const blocks = body.replace(/\r\n/g, "\n").split("\n\n");
    for (const block of blocks) {
        if (!block.trim() || block.trimStart().startsWith(":"))
            continue;
        let name = "message";
        const dataLines = [];
        for (const line of block.split("\n")) {
            if (line.startsWith("event:"))
                name = line.slice(6).trim();
            else if (line.startsWith("data:"))
                dataLines.push(line.slice(5).trimStart());
        }
        if (!dataLines.length)
            continue;
        const raw = dataLines.join("\n");
        let data = raw;
        try {
            data = JSON.parse(raw);
        }
        catch {
            /* keep string */
        }
        yield { event: name, data };
    }
}
