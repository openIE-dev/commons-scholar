//! Commons Scholar — Native Zig SDK (`commons_scholar.zig`, v0.73.0, Zig 0.14–0.17+).
//! Zero external dependencies; allocator-explicit URL, JSON-RPC, A2A, ACP, OpenAI /v1,
//! 8-Ecosystem Channels, JouleDB Distinction Receipts, Sandboxed Capsules, ScholarBench & Walden Lineage builders.

const std = @import("std");

pub const SdkVersion = "0.73.0";
pub const DefaultBaseUrl = "https://scholar.askdavidc.ai";

pub const ScholarClient = struct {
    allocator: std.mem.Allocator,
    base_url: []const u8,
    bearer_token: ?[]const u8 = null,

    pub fn init(allocator: std.mem.Allocator, base_url: []const u8) ScholarClient {
        const trimmed = std.mem.trimEnd(u8, base_url, "/");
        return .{
            .allocator = allocator,
            .base_url = if (trimmed.len == 0) DefaultBaseUrl else trimmed,
            .bearer_token = null,
        };
    }

    pub fn buildAskUrl(self: ScholarClient, query: []const u8, top: usize) ![]u8 {
        var list: std.ArrayListUnmanaged(u8) = .empty;
        errdefer list.deinit(self.allocator);
        try list.appendSlice(self.allocator, self.base_url);
        try list.appendSlice(self.allocator, "/api/ask?q=");
        try appendPercentEncoded(self.allocator, &list, query);
        var buf: [32]u8 = undefined;
        const top_str = try std.fmt.bufPrint(&buf, "&top={d}", .{top});
        try list.appendSlice(self.allocator, top_str);
        return list.toOwnedSlice(self.allocator);
    }

    pub fn buildOpenAiChatBody(self: ScholarClient, model: []const u8, prompt: []const u8) ![]u8 {
        var list: std.ArrayListUnmanaged(u8) = .empty;
        errdefer list.deinit(self.allocator);
        const eff_model = if (model.len == 0) "scholar-grounded" else model;
        try list.appendSlice(self.allocator, "{\"model\":\"");
        try appendJsonEscaped(self.allocator, &list, eff_model);
        try list.appendSlice(self.allocator, "\",\"messages\":[{\"role\":\"user\",\"content\":\"");
        try appendJsonEscaped(self.allocator, &list, prompt);
        try list.appendSlice(self.allocator, "\"}],\"stream\":false}");
        return list.toOwnedSlice(self.allocator);
    }

    pub fn buildA2aSendBody(self: ScholarClient, skill_id: []const u8, text: []const u8) ![]u8 {
        var list: std.ArrayListUnmanaged(u8) = .empty;
        errdefer list.deinit(self.allocator);
        const eff_skill = if (skill_id.len == 0) "commons_ask" else skill_id;
        try list.appendSlice(self.allocator, "{\"jsonrpc\":\"2.0\",\"id\":1,\"method\":\"message/send\",\"params\":{\"skillId\":\"");
        try appendJsonEscaped(self.allocator, &list, eff_skill);
        try list.appendSlice(self.allocator, "\",\"message\":{\"role\":\"user\",\"parts\":[{\"kind\":\"text\",\"text\":\"");
        try appendJsonEscaped(self.allocator, &list, text);
        try list.appendSlice(self.allocator, "\"}]}}}");
        return list.toOwnedSlice(self.allocator);
    }

    pub fn buildReferenceUrl(self: ScholarClient, slug: []const u8, query: []const u8) ![]u8 {
        var list: std.ArrayListUnmanaged(u8) = .empty;
        errdefer list.deinit(self.allocator);
        try list.appendSlice(self.allocator, self.base_url);
        try list.appendSlice(self.allocator, "/api/reference/");
        try list.appendSlice(self.allocator, std.mem.trim(u8, slug, "/"));
        if (query.len > 0) {
            try list.appendSlice(self.allocator, "?q=");
            try appendPercentEncoded(self.allocator, &list, query);
        }
        return list.toOwnedSlice(self.allocator);
    }

    pub fn buildScholarBenchUrl(self: ScholarClient, query: []const u8, leaderboard: bool) ![]u8 {
        if (!leaderboard) return self.buildReferenceUrl("scholar-bench", query);
        var list: std.ArrayListUnmanaged(u8) = .empty;
        errdefer list.deinit(self.allocator);
        try list.appendSlice(self.allocator, self.base_url);
        try list.appendSlice(self.allocator, "/api/reference/scholar-bench?mode=leaderboard");
        if (query.len > 0) {
            try list.appendSlice(self.allocator, "&q=");
            try appendPercentEncoded(self.allocator, &list, query);
        }
        return list.toOwnedSlice(self.allocator);
    }

    pub fn buildWaldenLineageUrl(self: ScholarClient, query: []const u8) ![]u8 {
        return self.buildReferenceUrl("walden-lineage", query);
    }

    pub fn buildTufazipCodecUrl(self: ScholarClient, query: []const u8) ![]u8 {
        return self.buildReferenceUrl("tufazip-codec", query);
    }

    pub fn buildWai1TufaArchiveUrl(self: ScholarClient, query: []const u8) ![]u8 {
        return self.buildReferenceUrl("wai1-tufa-archive", query);
    }

    pub fn buildMultimodalMdlUrl(self: ScholarClient, query: []const u8) ![]u8 {
        return self.buildReferenceUrl("multimodal-mdl-scheduler", query);
    }

    pub fn buildTrainingCommonsUrl(self: ScholarClient, query: []const u8) ![]u8 {
        return self.buildReferenceUrl("training-commons", query);
    }

    pub fn buildSdkRegistryUrl(self: ScholarClient) ![]u8 {
        return self.buildReferenceUrl("sdk-registry", "");
    }

    pub fn buildChannelsUrl(self: ScholarClient, slug: []const u8) ![]u8 {
        var list: std.ArrayListUnmanaged(u8) = .empty;
        errdefer list.deinit(self.allocator);
        try list.appendSlice(self.allocator, self.base_url);
        const clean = std.mem.trim(u8, slug, "/");
        if (clean.len > 0) {
            try list.appendSlice(self.allocator, "/api/channels/");
            try list.appendSlice(self.allocator, clean);
        } else {
            try list.appendSlice(self.allocator, "/api/channels");
        }
        return list.toOwnedSlice(self.allocator);
    }

    pub fn buildJouleDbDistinctionUrl(self: ScholarClient, query: []const u8, top: usize) ![]u8 {
        var list: std.ArrayListUnmanaged(u8) = .empty;
        errdefer list.deinit(self.allocator);
        try list.appendSlice(self.allocator, self.base_url);
        try list.appendSlice(self.allocator, "/api/jouledb/distinction?q=");
        try appendPercentEncoded(self.allocator, &list, query);
        var buf: [32]u8 = undefined;
        const top_str = try std.fmt.bufPrint(&buf, "&top={d}", .{top});
        try list.appendSlice(self.allocator, top_str);
        return list.toOwnedSlice(self.allocator);
    }

    pub fn buildDistinctionReceiptUrl(self: ScholarClient, query: []const u8, top: usize) ![]u8 {
        var list: std.ArrayListUnmanaged(u8) = .empty;
        errdefer list.deinit(self.allocator);
        try list.appendSlice(self.allocator, self.base_url);
        try list.appendSlice(self.allocator, "/api/distinction-receipt?q=");
        try appendPercentEncoded(self.allocator, &list, query);
        const eff_top: usize = if (top == 0) 8 else top;
        var buf: [32]u8 = undefined;
        const top_str = try std.fmt.bufPrint(&buf, "&top={d}", .{eff_top});
        try list.appendSlice(self.allocator, top_str);
        return list.toOwnedSlice(self.allocator);
    }

    pub fn buildPricePerDistinctionUrl(self: ScholarClient, query: []const u8, top: usize) ![]u8 {
        return self.buildDistinctionReceiptUrl(query, top);
    }

    pub fn buildCapsulesUrl(self: ScholarClient, ecosystem: []const u8) ![]u8 {
        var list: std.ArrayListUnmanaged(u8) = .empty;
        errdefer list.deinit(self.allocator);
        try list.appendSlice(self.allocator, self.base_url);
        try list.appendSlice(self.allocator, "/api/capsules");
        if (ecosystem.len > 0) {
            try list.appendSlice(self.allocator, "?ecosystem=");
            try appendPercentEncoded(self.allocator, &list, ecosystem);
        }
        return list.toOwnedSlice(self.allocator);
    }

    pub fn buildCodingNucleusUrl(self: ScholarClient, stratum: []const u8) ![]u8 {
        var list: std.ArrayListUnmanaged(u8) = .empty;
        errdefer list.deinit(self.allocator);
        try list.appendSlice(self.allocator, self.base_url);
        try list.appendSlice(self.allocator, "/api/nucleus");
        if (stratum.len > 0) {
            try list.appendSlice(self.allocator, "?stratum=");
            try appendPercentEncoded(self.allocator, &list, stratum);
        }
        return list.toOwnedSlice(self.allocator);
    }

    pub fn buildSoftwareFactoryUrl(self: ScholarClient) ![]u8 {
        var list: std.ArrayListUnmanaged(u8) = .empty;
        errdefer list.deinit(self.allocator);
        try list.appendSlice(self.allocator, self.base_url);
        try list.appendSlice(self.allocator, "/api/factory");
        return list.toOwnedSlice(self.allocator);
    }

    pub fn buildLegacyLiftUrl(self: ScholarClient, code: []const u8, dialect: []const u8) ![]u8 {
        var list: std.ArrayListUnmanaged(u8) = .empty;
        errdefer list.deinit(self.allocator);
        try list.appendSlice(self.allocator, self.base_url);
        try list.appendSlice(self.allocator, "/api/nucleus/legacy-lift?code=");
        try appendPercentEncoded(self.allocator, &list, code);
        if (dialect.len > 0) {
            try list.appendSlice(self.allocator, "&dialect=");
            try appendPercentEncoded(self.allocator, &list, dialect);
        }
        return list.toOwnedSlice(self.allocator);
    }

    pub fn buildPostGitVcsUrl(self: ScholarClient, tribe: []const u8) ![]u8 {
        var list: std.ArrayListUnmanaged(u8) = .empty;
        errdefer list.deinit(self.allocator);
        try list.appendSlice(self.allocator, self.base_url);
        try list.appendSlice(self.allocator, "/api/vcs");
        if (tribe.len > 0) {
            try list.appendSlice(self.allocator, "?tribe=");
            try appendPercentEncoded(self.allocator, &list, tribe);
        }
        return list.toOwnedSlice(self.allocator);
    }

    pub fn buildKeplerZeroLlmUrl(self: ScholarClient, era: []const u8) ![]u8 {
        var list: std.ArrayListUnmanaged(u8) = .empty;
        errdefer list.deinit(self.allocator);
        try list.appendSlice(self.allocator, self.base_url);
        try list.appendSlice(self.allocator, "/api/kepler");
        if (era.len > 0) {
            try list.appendSlice(self.allocator, "?era=");
            try appendPercentEncoded(self.allocator, &list, era);
        }
        return list.toOwnedSlice(self.allocator);
    }

    pub fn buildOmniCleanroomUrl(self: ScholarClient, family: []const u8) ![]u8 {
        var list: std.ArrayListUnmanaged(u8) = .empty;
        errdefer list.deinit(self.allocator);
        try list.appendSlice(self.allocator, self.base_url);
        try list.appendSlice(self.allocator, "/api/omni");
        if (family.len > 0) {
            try list.appendSlice(self.allocator, "?family=");
            try appendPercentEncoded(self.allocator, &list, family);
        }
        return list.toOwnedSlice(self.allocator);
    }

    pub fn buildAppBlueprintUrl(self: ScholarClient, camp: []const u8) ![]u8 {
        var list: std.ArrayListUnmanaged(u8) = .empty;
        errdefer list.deinit(self.allocator);
        try list.appendSlice(self.allocator, self.base_url);
        try list.appendSlice(self.allocator, "/api/blueprint");
        if (camp.len > 0) {
            try list.appendSlice(self.allocator, "?camp=");
            try appendPercentEncoded(self.allocator, &list, camp);
        }
        return list.toOwnedSlice(self.allocator);
    }

    pub fn buildFlightSreUrl(self: ScholarClient, camp: []const u8) ![]u8 {
        var list: std.ArrayListUnmanaged(u8) = .empty;
        errdefer list.deinit(self.allocator);
        try list.appendSlice(self.allocator, self.base_url);
        try list.appendSlice(self.allocator, "/api/flight");
        if (camp.len > 0) {
            try list.appendSlice(self.allocator, "?camp=");
            try appendPercentEncoded(self.allocator, &list, camp);
        }
        return list.toOwnedSlice(self.allocator);
    }

    pub fn buildSurfaceSyncUrl(self: ScholarClient, camp: []const u8) ![]u8 {
        var list: std.ArrayListUnmanaged(u8) = .empty;
        errdefer list.deinit(self.allocator);
        try list.appendSlice(self.allocator, self.base_url);
        try list.appendSlice(self.allocator, "/api/surface");
        if (camp.len > 0) {
            try list.appendSlice(self.allocator, "?camp=");
            try appendPercentEncoded(self.allocator, &list, camp);
        }
        return list.toOwnedSlice(self.allocator);
    }

    pub fn buildFormCleanroomUrl(self: ScholarClient, kernel: []const u8) ![]u8 {
        var list: std.ArrayListUnmanaged(u8) = .empty;
        errdefer list.deinit(self.allocator);
        try list.appendSlice(self.allocator, self.base_url);
        if (kernel.len > 0) {
            try list.appendSlice(self.allocator, "/api/form/verify?kernel=");
            try appendPercentEncoded(self.allocator, &list, kernel);
        } else {
            try list.appendSlice(self.allocator, "/api/form");
        }
        return list.toOwnedSlice(self.allocator);
    }

    pub fn buildHourglassV1Url(self: ScholarClient, kernel: []const u8) ![]u8 {
        var list: std.ArrayListUnmanaged(u8) = .empty;
        errdefer list.deinit(self.allocator);
        try list.appendSlice(self.allocator, self.base_url);
        if (kernel.len > 0) {
            try list.appendSlice(self.allocator, "/api/hourglass/verify?kernel=");
            try appendPercentEncoded(self.allocator, &list, kernel);
        } else {
            try list.appendSlice(self.allocator, "/api/hourglass");
        }
        return list.toOwnedSlice(self.allocator);
    }

    pub fn buildCospanInterfacesUrl(self: ScholarClient, preset: []const u8) ![]u8 {
        var list: std.ArrayListUnmanaged(u8) = .empty;
        errdefer list.deinit(self.allocator);
        try list.appendSlice(self.allocator, self.base_url);
        if (preset.len > 0) {
            try list.appendSlice(self.allocator, "/api/cospan/verify?preset=");
            try appendPercentEncoded(self.allocator, &list, preset);
        } else {
            try list.appendSlice(self.allocator, "/api/cospan");
        }
        return list.toOwnedSlice(self.allocator);
    }

    pub fn buildFabricR1R5Url(self: ScholarClient, preset: []const u8) ![]u8 {
        var list: std.ArrayListUnmanaged(u8) = .empty;
        errdefer list.deinit(self.allocator);
        try list.appendSlice(self.allocator, self.base_url);
        if (preset.len > 0) {
            try list.appendSlice(self.allocator, "/api/fabric/verify?preset=");
            try appendPercentEncoded(self.allocator, &list, preset);
        } else {
            try list.appendSlice(self.allocator, "/api/fabric");
        }
        return list.toOwnedSlice(self.allocator);
    }

    pub fn buildOpenStandardsUrl(self: ScholarClient, preset: []const u8) ![]u8 {
        var list: std.ArrayListUnmanaged(u8) = .empty;
        errdefer list.deinit(self.allocator);
        try list.appendSlice(self.allocator, self.base_url);
        if (preset.len > 0) {
            try list.appendSlice(self.allocator, "/api/standards/verify?preset=");
            try appendPercentEncoded(self.allocator, &list, preset);
        } else {
            try list.appendSlice(self.allocator, "/api/standards");
        }
        return list.toOwnedSlice(self.allocator);
    }

    pub fn buildSubstrate24Url(self: ScholarClient, preset: []const u8) ![]u8 {
        var list: std.ArrayListUnmanaged(u8) = .empty;
        errdefer list.deinit(self.allocator);
        try list.appendSlice(self.allocator, self.base_url);
        if (preset.len > 0) {
            try list.appendSlice(self.allocator, "/api/substrate/verify?preset=");
            try appendPercentEncoded(self.allocator, &list, preset);
        } else {
            try list.appendSlice(self.allocator, "/api/substrate");
        }
        return list.toOwnedSlice(self.allocator);
    }

    pub fn buildLiquidSiliconUrl(self: ScholarClient, preset: []const u8) ![]u8 {
        var list: std.ArrayListUnmanaged(u8) = .empty;
        errdefer list.deinit(self.allocator);
        try list.appendSlice(self.allocator, self.base_url);
        if (preset.len > 0) {
            try list.appendSlice(self.allocator, "/api/silicon/verify?preset=");
            try appendPercentEncoded(self.allocator, &list, preset);
        } else {
            try list.appendSlice(self.allocator, "/api/silicon");
        }
        return list.toOwnedSlice(self.allocator);
    }

    pub fn buildQuantumSpiceUrl(self: ScholarClient, preset: []const u8) ![]u8 {
        var list: std.ArrayListUnmanaged(u8) = .empty;
        errdefer list.deinit(self.allocator);
        try list.appendSlice(self.allocator, self.base_url);
        if (preset.len > 0) {
            try list.appendSlice(self.allocator, "/api/quantum/verify?preset=");
            try appendPercentEncoded(self.allocator, &list, preset);
        } else {
            try list.appendSlice(self.allocator, "/api/quantum");
        }
        return list.toOwnedSlice(self.allocator);
    }

    pub fn buildFormulaicDreamingUrl(self: ScholarClient, preset: []const u8) ![]u8 {
        var list: std.ArrayListUnmanaged(u8) = .empty;
        errdefer list.deinit(self.allocator);
        try list.appendSlice(self.allocator, self.base_url);
        if (preset.len > 0) {
            try list.appendSlice(self.allocator, "/api/dreaming/verify?preset=");
            try appendPercentEncoded(self.allocator, &list, preset);
        } else {
            try list.appendSlice(self.allocator, "/api/dreaming");
        }
        return list.toOwnedSlice(self.allocator);
    }

    pub fn buildUcbBondingUrl(self: ScholarClient, preset: []const u8) ![]u8 {
        var list: std.ArrayListUnmanaged(u8) = .empty;
        errdefer list.deinit(self.allocator);
        try list.appendSlice(self.allocator, self.base_url);
        if (preset.len > 0) {
            try list.appendSlice(self.allocator, "/api/bonding/verify?preset=");
            try appendPercentEncoded(self.allocator, &list, preset);
        } else {
            try list.appendSlice(self.allocator, "/api/bonding");
        }
        return list.toOwnedSlice(self.allocator);
    }

    pub fn buildUcbThreebodyUrl(self: ScholarClient, preset: []const u8) ![]u8 {
        var list: std.ArrayListUnmanaged(u8) = .empty;
        errdefer list.deinit(self.allocator);
        try list.appendSlice(self.allocator, self.base_url);
        if (preset.len > 0) {
            try list.appendSlice(self.allocator, "/api/threebody/verify?preset=");
            try appendPercentEncoded(self.allocator, &list, preset);
        } else {
            try list.appendSlice(self.allocator, "/api/threebody");
        }
        return list.toOwnedSlice(self.allocator);
    }

    pub fn buildUcbLstarUrl(self: ScholarClient, preset: []const u8) ![]u8 {
        var list: std.ArrayListUnmanaged(u8) = .empty;
        errdefer list.deinit(self.allocator);
        try list.appendSlice(self.allocator, self.base_url);
        if (preset.len > 0) {
            try list.appendSlice(self.allocator, "/api/lstar/verify?preset=");
            try appendPercentEncoded(self.allocator, &list, preset);
        } else {
            try list.appendSlice(self.allocator, "/api/lstar");
        }
        return list.toOwnedSlice(self.allocator);
    }

    pub fn buildGlobalCoverageUrl(self: ScholarClient, preset: []const u8) ![]u8 {
        var list: std.ArrayListUnmanaged(u8) = .empty;
        errdefer list.deinit(self.allocator);
        try list.appendSlice(self.allocator, self.base_url);
        if (preset.len > 0) {
            try list.appendSlice(self.allocator, "/api/global-coverage/verify?preset_id=");
            try appendPercentEncoded(self.allocator, &list, preset);
        } else {
            try list.appendSlice(self.allocator, "/api/global-coverage");
        }
        return list.toOwnedSlice(self.allocator);
    }

    pub fn buildUcbLiquidUrl(self: ScholarClient, preset: []const u8) ![]u8 {
        var list: std.ArrayListUnmanaged(u8) = .empty;
        errdefer list.deinit(self.allocator);
        try list.appendSlice(self.allocator, self.base_url);
        if (preset.len > 0) {
            try list.appendSlice(self.allocator, "/api/liquid/verify?preset=");
            try appendPercentEncoded(self.allocator, &list, preset);
        } else {
            try list.appendSlice(self.allocator, "/api/liquid");
        }
        return list.toOwnedSlice(self.allocator);
    }

    pub fn buildUcbTreesitterUrl(self: ScholarClient, preset: []const u8) ![]u8 {
        var list: std.ArrayListUnmanaged(u8) = .empty;
        errdefer list.deinit(self.allocator);
        try list.appendSlice(self.allocator, self.base_url);
        if (preset.len > 0) {
            try list.appendSlice(self.allocator, "/api/treesitter/verify?preset=");
            try appendPercentEncoded(self.allocator, &list, preset);
        } else {
            try list.appendSlice(self.allocator, "/api/treesitter");
        }
        return list.toOwnedSlice(self.allocator);
    }

    pub fn buildScholarPicksUrl(self: *const ScholarClient) ![]u8 {
        return std.fmt.allocPrint(self.allocator, "{s}/api/picks", .{self.base_url});
    }

    pub fn buildScientificPlatesUrl(self: *const ScholarClient, plate_id: []const u8) ![]u8 {
        var list = std.ArrayListUnmanaged(u8){};
        errdefer list.deinit(self.allocator);
        try list.appendSlice(self.allocator, self.base_url);
        if (plate_id.len > 0) {
            try list.appendSlice(self.allocator, "/api/plates?plate_id=");
            try appendPercentEncoded(self.allocator, &list, plate_id);
        } else {
            try list.appendSlice(self.allocator, "/api/plates");
        }
        return list.toOwnedSlice(self.allocator);
    }

    pub fn buildNativeAppsUrl(self: *const ScholarClient) ![]u8 {
        return std.fmt.allocPrint(self.allocator, "{s}/api/apps", .{self.base_url});
    }

    pub fn buildDialStationsUrl(self: *const ScholarClient, region: []const u8) ![]u8 {
        var list = std.ArrayListUnmanaged(u8){};
        errdefer list.deinit(self.allocator);
        try list.appendSlice(self.allocator, self.base_url);
        if (region.len > 0) {
            try list.appendSlice(self.allocator, "/api/dial?region=");
            try appendPercentEncoded(self.allocator, &list, region);
        } else {
            try list.appendSlice(self.allocator, "/api/dial");
        }
        return list.toOwnedSlice(self.allocator);
    }

    pub fn buildDialVerifyUrl(self: *const ScholarClient) ![]u8 {
        return std.fmt.allocPrint(self.allocator, "{s}/api/dial/verify", .{self.base_url});
    }
};

fn isUnreserved(b: u8) bool {
    return (b >= 'a' and b <= 'z') or
        (b >= 'A' and b <= 'Z') or
        (b >= '0' and b <= '9') or
        b == '-' or b == '_' or b == '.' or b == '~';
}

fn appendPercentEncoded(allocator: std.mem.Allocator, list: *std.ArrayListUnmanaged(u8), s: []const u8) !void {
    const hex = "0123456789ABCDEF";
    for (s) |b| {
        if (isUnreserved(b)) {
            try list.append(allocator, b);
        } else {
            try list.appendSlice(allocator, &[_]u8{ '%', hex[b >> 4], hex[b & 0x0F] });
        }
    }
}

fn appendJsonEscaped(allocator: std.mem.Allocator, list: *std.ArrayListUnmanaged(u8), s: []const u8) !void {
    for (s) |b| {
        switch (b) {
            '"' => try list.appendSlice(allocator, "\\\""),
            '\\' => try list.appendSlice(allocator, "\\\\"),
            '\n' => try list.appendSlice(allocator, "\\n"),
            '\r' => try list.appendSlice(allocator, "\\r"),
            '\t' => try list.appendSlice(allocator, "\\t"),
            else => try list.append(allocator, b),
        }
    }
}

test "ScholarClient v0.73.0 builds Ask, OpenAI /v1, A2A, ScholarBench & Walden Lineage URLs" {
    const client = ScholarClient.init(std.testing.allocator, "https://scholar.askdavidc.ai/");

    const ask_url = try client.buildAskUrl("40 nm RRAM", 6);
    defer std.testing.allocator.free(ask_url);
    try std.testing.expectEqualStrings("https://scholar.askdavidc.ai/api/ask?q=40%20nm%20RRAM&top=6", ask_url);

    const sb_url = try client.buildScholarBenchUrl("Landauer", true);
    defer std.testing.allocator.free(sb_url);
    try std.testing.expectEqualStrings("https://scholar.askdavidc.ai/api/reference/scholar-bench?mode=leaderboard&q=Landauer", sb_url);

    const wl_url = try client.buildWaldenLineageUrl("nature10872");
    defer std.testing.allocator.free(wl_url);
    try std.testing.expectEqualStrings("https://scholar.askdavidc.ai/api/reference/walden-lineage?q=nature10872", wl_url);

    const ppd_url = try client.buildPricePerDistinctionUrl("Landauer limit", 8);
    defer std.testing.allocator.free(ppd_url);
    try std.testing.expectEqualStrings("https://scholar.askdavidc.ai/api/distinction-receipt?q=Landauer%20limit&top=8", ppd_url);
}
