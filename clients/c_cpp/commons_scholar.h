/* commons_scholar.h — Single-Header C11 / C++20 Native SDK for Commons Scholar (v0.73.0)
 * Zero external dependencies (pure POSIX TCP sockets; compiles cleanly as C11 and C++20).
 * Supports /api/ask, /api/distinction-receipt, /api/channels, /api/jouledb/distinction, /api/capsules, /api/prior-art,
 * /v1/chat/completions, /a2a, /acp/runs, /api/reference/scholar-bench, /api/reference/walden-lineage, and /api/hourglass.
 */
#ifndef COMMONS_SCHOLAR_H
#define COMMONS_SCHOLAR_H

#if !defined(_POSIX_C_SOURCE) || _POSIX_C_SOURCE < 200809L
#undef _POSIX_C_SOURCE
#define _POSIX_C_SOURCE 200809L
#endif

#define COMMONS_SCHOLAR_SDK_VERSION "0.73.0"

#include <ctype.h>
#include <netdb.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <sys/socket.h>
#include <unistd.h>

#ifdef __cplusplus
extern "C" {
#endif

#if defined(__GNUC__) || defined(__clang__)
#define SCHOLAR_API static inline __attribute__((unused))
#else
#define SCHOLAR_API static inline
#endif

SCHOLAR_API size_t scholar_url_encode(const char *src, char *dst, size_t dst_cap) {
    static const char hex[] = "0123456789ABCDEF";
    size_t w = 0;
    for (size_t i = 0; src[i] != '\0'; ++i) {
        unsigned char c = (unsigned char)src[i];
        if (isalnum(c) || c == '-' || c == '_' || c == '.' || c == '~') {
            if (w + 1 >= dst_cap) break;
            dst[w++] = (char)c;
        } else {
            if (w + 3 >= dst_cap) break;
            dst[w++] = '%';
            dst[w++] = hex[(c >> 4) & 0x0F];
            dst[w++] = hex[c & 0x0F];
        }
    }
    if (dst_cap > 0) dst[w] = '\0';
    return w;
}

/* Perform a plain HTTP/1.1 GET or POST over TCP (ideal for local/VPC `commons serve`).
 * Caller owns returned heap `char*` (free with `free()`). Returns NULL on connection error. */
SCHOLAR_API char *scholar_http_request(
    const char *host,
    const char *port_str,
    const char *method,
    const char *path_and_query,
    const char *json_body,
    int *out_status
) {
    struct addrinfo hints, *res = NULL;
    memset(&hints, 0, sizeof(hints));
    hints.ai_family = AF_UNSPEC;
    hints.ai_socktype = SOCK_STREAM;
    if (getaddrinfo(host, port_str, &hints, &res) != 0 || !res) return NULL;

    int fd = socket(res->ai_family, res->ai_socktype, res->ai_protocol);
    if (fd < 0) {
        freeaddrinfo(res);
        return NULL;
    }
    if (connect(fd, res->ai_addr, res->ai_addrlen) != 0) {
        close(fd);
        freeaddrinfo(res);
        return NULL;
    }
    freeaddrinfo(res);

    size_t body_len = json_body ? strlen(json_body) : 0;
    size_t req_cap = strlen(method) + strlen(path_and_query) + strlen(host) + body_len + 256;
    char *req = (char *)malloc(req_cap);
    if (!req) {
        close(fd);
        return NULL;
    }
    int n = snprintf(
        req,
        req_cap,
        "%s %s HTTP/1.1\r\nHost: %s\r\nAccept: application/json\r\nUser-Agent: commons-scholar-c/0.73.0\r\n%sContent-Length: %zu\r\nConnection: close\r\n\r\n%s",
        method,
        path_and_query,
        host,
        body_len > 0 ? "Content-Type: application/json\r\n" : "",
        body_len,
        json_body ? json_body : ""
    );
    (void)send(fd, req, (size_t)n, 0);
    free(req);

    size_t cap = 8192, len = 0;
    char *buf = (char *)malloc(cap);
    if (!buf) {
        close(fd);
        return NULL;
    }
    for (;;) {
        if (len + 4096 >= cap) {
            cap *= 2;
            char *nb = (char *)realloc(buf, cap);
            if (!nb) {
                free(buf);
                close(fd);
                return NULL;
            }
            buf = nb;
        }
        ssize_t r = recv(fd, buf + len, 4096, 0);
        if (r <= 0) break;
        len += (size_t)r;
    }
    buf[len] = '\0';
    close(fd);

    if (out_status) {
        *out_status = 0;
        const char *sp = strchr(buf, ' ');
        if (sp) *out_status = atoi(sp + 1);
    }
    char *sep = strstr(buf, "\r\n\r\n");
    if (!sep) return buf;
    char *payload = strdup(sep + 4);
    free(buf);
    return payload;
}

SCHOLAR_API char *scholar_reference_get(
    const char *host,
    const char *port_str,
    const char *slug,
    const char *query,
    int *out_status
) {
    char q_enc[512];
    char path[768];
    scholar_url_encode(query ? query : "", q_enc, sizeof(q_enc));
    snprintf(path, sizeof(path), "/api/reference/%s?q=%s", slug, q_enc);
    return scholar_http_request(host, port_str, "GET", path, NULL, out_status);
}

SCHOLAR_API char *scholar_bench_get(const char *host, const char *port_str, int leaderboard, int *out_status) {
    const char *p = leaderboard ? "/api/reference/scholar-bench?mode=leaderboard" : "/api/reference/scholar-bench?live_eval=1";
    return scholar_http_request(host, port_str, "GET", p, NULL, out_status);
}

SCHOLAR_API char *scholar_walden_lineage_get(const char *host, const char *port_str, const char *query, int *out_status) {
    return scholar_reference_get(host, port_str, "walden-lineage", query, out_status);
}

SCHOLAR_API char *scholar_tufazip_codec_get(const char *host, const char *port_str, const char *query, int *out_status) {
    return scholar_reference_get(host, port_str, "tufazip-codec", query, out_status);
}

SCHOLAR_API char *scholar_channels_get(const char *host, const char *port_str, const char *slug, int *out_status) {
    char path[256];
    if (slug && slug[0] != '\0') {
        snprintf(path, sizeof(path), "/api/channels/%s", slug);
    } else {
        snprintf(path, sizeof(path), "/api/channels");
    }
    return scholar_http_request(host, port_str, "GET", path, NULL, out_status);
}

SCHOLAR_API char *scholar_jouledb_distinction_get(const char *host, const char *port_str, const char *query, int top, int *out_status) {
    char q_enc[512];
    char path[768];
    scholar_url_encode(query ? query : "", q_enc, sizeof(q_enc));
    snprintf(path, sizeof(path), "/api/jouledb/distinction?q=%s&top=%d", q_enc, top > 0 ? top : 6);
    return scholar_http_request(host, port_str, "GET", path, NULL, out_status);
}

SCHOLAR_API char *scholar_distinction_receipt_get(const char *host, const char *port_str, const char *query, int top, int *out_status) {
    char q_enc[512];
    char path[768];
    scholar_url_encode(query ? query : "", q_enc, sizeof(q_enc));
    snprintf(path, sizeof(path), "/api/distinction-receipt?q=%s&top=%d", q_enc, top > 0 ? top : 8);
    return scholar_http_request(host, port_str, "GET", path, NULL, out_status);
}

SCHOLAR_API char *scholar_price_per_distinction_get(const char *host, const char *port_str, const char *query, int top, int *out_status) {
    return scholar_distinction_receipt_get(host, port_str, query, top, out_status);
}

SCHOLAR_API char *scholar_capsules_get(const char *host, const char *port_str, const char *ecosystem, int *out_status) {
    char e_enc[128];
    char path[256];
    scholar_url_encode(ecosystem ? ecosystem : "", e_enc, sizeof(e_enc));
    snprintf(path, sizeof(path), "/api/capsules?ecosystem=%s", e_enc);
    return scholar_http_request(host, port_str, "GET", path, NULL, out_status);
}

SCHOLAR_API char *scholar_coding_nucleus_get(const char *host, const char *port_str, const char *stratum, int *out_status) {
    char s_enc[128];
    char path[256];
    if (stratum && stratum[0] != '\0') {
        scholar_url_encode(stratum, s_enc, sizeof(s_enc));
        snprintf(path, sizeof(path), "/api/nucleus?stratum=%s", s_enc);
    } else {
        snprintf(path, sizeof(path), "/api/nucleus");
    }
    return scholar_http_request(host, port_str, "GET", path, NULL, out_status);
}

SCHOLAR_API char *scholar_software_factory_get(const char *host, const char *port_str, int *out_status) {
    return scholar_http_request(host, port_str, "GET", "/api/factory", NULL, out_status);
}

SCHOLAR_API char *scholar_legacy_lift_get(const char *host, const char *port_str, const char *code, const char *dialect, int *out_status) {
    char c_enc[512];
    char d_enc[64];
    char path[768];
    scholar_url_encode(code ? code : "", c_enc, sizeof(c_enc));
    scholar_url_encode(dialect ? dialect : "", d_enc, sizeof(d_enc));
    snprintf(path, sizeof(path), "/api/nucleus/legacy-lift?code=%s&dialect=%s", c_enc, d_enc);
    return scholar_http_request(host, port_str, "GET", path, NULL, out_status);
}

SCHOLAR_API char *scholar_post_git_vcs_get(const char *host, const char *port_str, int *out_status) {
    return scholar_http_request(host, port_str, "GET", "/api/vcs", NULL, out_status);
}

SCHOLAR_API char *scholar_kepler_zero_llm_get(const char *host, const char *port_str, int *out_status) {
    return scholar_http_request(host, port_str, "GET", "/api/kepler", NULL, out_status);
}

SCHOLAR_API char *scholar_omni_cleanroom_get(const char *host, const char *port_str, int *out_status) {
    return scholar_http_request(host, port_str, "GET", "/api/omni", NULL, out_status);
}

SCHOLAR_API char *scholar_app_blueprint_get(const char *host, const char *port_str, int *out_status) {
    return scholar_http_request(host, port_str, "GET", "/api/blueprint", NULL, out_status);
}

SCHOLAR_API char *scholar_flight_sre_get(const char *host, const char *port_str, int *out_status) {
    return scholar_http_request(host, port_str, "GET", "/api/flight", NULL, out_status);
}

SCHOLAR_API char *scholar_surface_sync_get(const char *host, const char *port_str, int *out_status) {
    return scholar_http_request(host, port_str, "GET", "/api/surface", NULL, out_status);
}

SCHOLAR_API char *scholar_form_cleanroom_get(const char *host, const char *port_str, int *out_status) {
    return scholar_http_request(host, port_str, "GET", "/api/form", NULL, out_status);
}

SCHOLAR_API char *scholar_hourglass_v1_get(const char *host, const char *port_str, int *out_status) {
    return scholar_http_request(host, port_str, "GET", "/api/hourglass", NULL, out_status);
}

SCHOLAR_API char *scholar_cospan_interfaces_get(const char *host, const char *port_str, int *out_status) {
    return scholar_http_request(host, port_str, "GET", "/api/cospan", NULL, out_status);
}

SCHOLAR_API char *scholar_fabric_r1_r5_get(const char *host, const char *port_str, int *out_status) {
    return scholar_http_request(host, port_str, "GET", "/api/fabric", NULL, out_status);
}

SCHOLAR_API char *scholar_open_standards_get(const char *host, const char *port_str, int *out_status) {
    return scholar_http_request(host, port_str, "GET", "/api/standards", NULL, out_status);
}

SCHOLAR_API char *scholar_substrate_24_get(const char *host, const char *port_str, int *out_status) {
    return scholar_http_request(host, port_str, "GET", "/api/substrate", NULL, out_status);
}

SCHOLAR_API char *scholar_liquid_silicon_get(const char *host, const char *port_str, int *out_status) {
    return scholar_http_request(host, port_str, "GET", "/api/silicon", NULL, out_status);
}

SCHOLAR_API char *scholar_quantum_spice_get(const char *host, const char *port_str, int *out_status) {
    return scholar_http_request(host, port_str, "GET", "/api/quantum", NULL, out_status);
}

SCHOLAR_API char *scholar_formulaic_dreaming_get(const char *host, const char *port_str, int *out_status) {
    return scholar_http_request(host, port_str, "GET", "/api/dreaming", NULL, out_status);
}

SCHOLAR_API char *scholar_ucb_bonding_get(const char *host, const char *port_str, int *out_status) {
    return scholar_http_request(host, port_str, "GET", "/api/bonding", NULL, out_status);
}

SCHOLAR_API char *scholar_ucb_threebody_get(const char *host, const char *port_str, int *out_status) {
    return scholar_http_request(host, port_str, "GET", "/api/threebody", NULL, out_status);
}

SCHOLAR_API char *scholar_ucb_lstar_get(const char *host, const char *port_str, int *out_status) {
    return scholar_http_request(host, port_str, "GET", "/api/lstar", NULL, out_status);
}

SCHOLAR_API char *scholar_global_coverage_get(const char *host, const char *port_str, int *out_status) {
    return scholar_http_request(host, port_str, "GET", "/api/global-coverage", NULL, out_status);
}

SCHOLAR_API char *scholar_ucb_liquid_get(const char *host, const char *port_str, int *out_status) {
    return scholar_http_request(host, port_str, "GET", "/api/liquid", NULL, out_status);
}

SCHOLAR_API char *scholar_ucb_treesitter_get(const char *host, const char *port_str, int *out_status) {
    return scholar_http_request(host, port_str, "GET", "/api/treesitter", NULL, out_status);
}

SCHOLAR_API char *scholar_picks_get(const char *host, const char *port_str, int *out_status) {
    return scholar_http_request(host, port_str, "GET", "/api/picks", NULL, out_status);
}

SCHOLAR_API char *scholar_plates_get(const char *host, const char *port_str, int *out_status) {
    return scholar_http_request(host, port_str, "GET", "/api/plates", NULL, out_status);
}

SCHOLAR_API char *scholar_native_apps_get(const char *host, const char *port_str, int *out_status) {
    return scholar_http_request(host, port_str, "GET", "/api/apps", NULL, out_status);
}

SCHOLAR_API char *scholar_dial_get(const char *host, const char *port_str, int *out_status) {
    return scholar_http_request(host, port_str, "GET", "/api/dial", NULL, out_status);
}

SCHOLAR_API char *scholar_dial_verify_get(const char *host, const char *port_str, int *out_status) {
    return scholar_http_request(host, port_str, "GET", "/api/dial/verify", NULL, out_status);
}

#ifdef __cplusplus
} /* extern "C" */

#include <string>

namespace scholar {
class Client {
public:
    std::string host;
    std::string port;
    explicit Client(std::string h = "127.0.0.1", std::string p = "8788")
        : host(std::move(h)), port(std::move(p)) {}

    std::string get(const std::string &path_and_query, int *status = nullptr) const {
        char *raw = scholar_http_request(host.c_str(), port.c_str(), "GET", path_and_query.c_str(), nullptr, status);
        if (!raw) return {};
        std::string out(raw);
        free(raw);
        return out;
    }

    std::string post_json(const std::string &path, const std::string &json_body, int *status = nullptr) const {
        char *raw = scholar_http_request(host.c_str(), port.c_str(), "POST", path.c_str(), json_body.c_str(), status);
        if (!raw) return {};
        std::string out(raw);
        free(raw);
        return out;
    }

    std::string reference(const std::string &slug, const std::string &query = "", int *status = nullptr) const {
        char *raw = scholar_reference_get(host.c_str(), port.c_str(), slug.c_str(), query.c_str(), status);
        if (!raw) return {};
        std::string out(raw);
        free(raw);
        return out;
    }

    std::string scholar_bench(bool leaderboard = false, int *status = nullptr) const {
        char *raw = scholar_bench_get(host.c_str(), port.c_str(), leaderboard ? 1 : 0, status);
        if (!raw) return {};
        std::string out(raw);
        free(raw);
        return out;
    }

    std::string walden_lineage(const std::string &query = "", int *status = nullptr) const {
        return reference("walden-lineage", query, status);
    }

    std::string tufazip_codec(const std::string &query = "", int *status = nullptr) const {
        return reference("tufazip-codec", query, status);
    }

    std::string training_commons(const std::string &query = "", int *status = nullptr) const {
        return reference("training-commons", query, status);
    }

    std::string channels(const std::string &slug = "", int *status = nullptr) const {
        char *raw = scholar_channels_get(host.c_str(), port.c_str(), slug.c_str(), status);
        if (!raw) return {};
        std::string out(raw);
        free(raw);
        return out;
    }

    std::string jouledb_distinction(const std::string &query, int top = 6, int *status = nullptr) const {
        char *raw = scholar_jouledb_distinction_get(host.c_str(), port.c_str(), query.c_str(), top, status);
        if (!raw) return {};
        std::string out(raw);
        free(raw);
        return out;
    }

    std::string distinction_receipt(const std::string &query, int top = 8, int *status = nullptr) const {
        char *raw = scholar_distinction_receipt_get(host.c_str(), port.c_str(), query.c_str(), top, status);
        if (!raw) return {};
        std::string out(raw);
        free(raw);
        return out;
    }

    std::string price_per_distinction(const std::string &query, int top = 8, int *status = nullptr) const {
        return distinction_receipt(query, top, status);
    }

    std::string capsules(const std::string &ecosystem = "", int *status = nullptr) const {
        char *raw = scholar_capsules_get(host.c_str(), port.c_str(), ecosystem.c_str(), status);
        if (!raw) return {};
        std::string out(raw);
        free(raw);
        return out;
    }

    std::string coding_nucleus(const std::string &stratum = "", int *status = nullptr) const {
        char *raw = scholar_coding_nucleus_get(host.c_str(), port.c_str(), stratum.c_str(), status);
        if (!raw) return {};
        std::string out(raw);
        free(raw);
        return out;
    }

    std::string software_factory(int *status = nullptr) const {
        char *raw = scholar_software_factory_get(host.c_str(), port.c_str(), status);
        if (!raw) return {};
        std::string out(raw);
        free(raw);
        return out;
    }

    std::string post_git_vcs(int *status = nullptr) const {
        char *raw = scholar_post_git_vcs_get(host.c_str(), port.c_str(), status);
        if (!raw) return {};
        std::string out(raw);
        free(raw);
        return out;
    }

    std::string kepler_zero_llm(int *status = nullptr) const {
        char *raw = scholar_kepler_zero_llm_get(host.c_str(), port.c_str(), status);
        if (!raw) return {};
        std::string out(raw);
        free(raw);
        return out;
    }

    std::string omni_cleanroom(int *status = nullptr) const {
        char *raw = scholar_omni_cleanroom_get(host.c_str(), port.c_str(), status);
        if (!raw) return {};
        std::string out(raw);
        free(raw);
        return out;
    }

    std::string app_blueprint(int *status = nullptr) const {
        char *raw = scholar_app_blueprint_get(host.c_str(), port.c_str(), status);
        if (!raw) return {};
        std::string out(raw);
        free(raw);
        return out;
    }

    std::string flight_sre(int *status = nullptr) const {
        char *raw = scholar_flight_sre_get(host.c_str(), port.c_str(), status);
        if (!raw) return {};
        std::string out(raw);
        free(raw);
        return out;
    }

    std::string surface_sync(int *status = nullptr) const {
        char *raw = scholar_surface_sync_get(host.c_str(), port.c_str(), status);
        if (!raw) return {};
        std::string out(raw);
        free(raw);
        return out;
    }

    std::string form_cleanroom(int *status = nullptr) const {
        char *raw = scholar_form_cleanroom_get(host.c_str(), port.c_str(), status);
        if (!raw) return {};
        std::string out(raw);
        free(raw);
        return out;
    }

    std::string hourglass_v1(int *status = nullptr) const {
        char *raw = scholar_hourglass_v1_get(host.c_str(), port.c_str(), status);
        if (!raw) return {};
        std::string out(raw);
        free(raw);
        return out;
    }

    std::string cospan_interfaces(int *status = nullptr) const {
        char *raw = scholar_cospan_interfaces_get(host.c_str(), port.c_str(), status);
        if (!raw) return {};
        std::string out(raw);
        free(raw);
        return out;
    }

    std::string fabric_r1_r5(int *status = nullptr) const {
        char *raw = scholar_fabric_r1_r5_get(host.c_str(), port.c_str(), status);
        if (!raw) return {};
        std::string out(raw);
        free(raw);
        return out;
    }

    std::string open_standards(int *status = nullptr) const {
        char *raw = scholar_open_standards_get(host.c_str(), port.c_str(), status);
        if (!raw) return {};
        std::string out(raw);
        free(raw);
        return out;
    }

    std::string substrate_24(int *status = nullptr) const {
        char *raw = scholar_substrate_24_get(host.c_str(), port.c_str(), status);
        if (!raw) return {};
        std::string out(raw);
        free(raw);
        return out;
    }

    std::string liquid_silicon(int *status = nullptr) const {
        char *raw = scholar_liquid_silicon_get(host.c_str(), port.c_str(), status);
        if (!raw) return {};
        std::string out(raw);
        free(raw);
        return out;
    }

    std::string quantum_spice(int *status = nullptr) const {
        char *raw = scholar_quantum_spice_get(host.c_str(), port.c_str(), status);
        if (!raw) return {};
        std::string out(raw);
        free(raw);
        return out;
    }

    std::string formulaic_dreaming(int *status = nullptr) const {
        char *raw = scholar_formulaic_dreaming_get(host.c_str(), port.c_str(), status);
        if (!raw) return {};
        std::string out(raw);
        free(raw);
        return out;
    }

    std::string ucb_bonding(int *status = nullptr) const {
        char *raw = scholar_ucb_bonding_get(host.c_str(), port.c_str(), status);
        if (!raw) return {};
        std::string out(raw);
        free(raw);
        return out;
    }

    std::string ucb_threebody(int *status = nullptr) const {
        char *raw = scholar_ucb_threebody_get(host.c_str(), port.c_str(), status);
        if (!raw) return {};
        std::string out(raw);
        free(raw);
        return out;
    }

    std::string ucb_lstar(int *status = nullptr) const {
        char *raw = scholar_ucb_lstar_get(host.c_str(), port.c_str(), status);
        if (!raw) return {};
        std::string out(raw);
        free(raw);
        return out;
    }

    std::string global_coverage(int *status = nullptr) const {
        char *raw = scholar_global_coverage_get(host.c_str(), port.c_str(), status);
        if (!raw) return {};
        std::string out(raw);
        free(raw);
        return out;
    }

    std::string ucb_liquid(int *status = nullptr) const {
        char *raw = scholar_ucb_liquid_get(host.c_str(), port.c_str(), status);
        if (!raw) return {};
        std::string out(raw);
        free(raw);
        return out;
    }

    std::string ucb_treesitter(int *status = nullptr) const {
        char *raw = scholar_ucb_treesitter_get(host.c_str(), port.c_str(), status);
        if (!raw) return {};
        std::string out(raw);
        free(raw);
        return out;
    }

    std::string scholar_picks(int *status = nullptr) const {
        char *raw = scholar_picks_get(host.c_str(), port.c_str(), status);
        if (!raw) return {};
        std::string out(raw);
        free(raw);
        return out;
    }

    std::string scientific_plates(int *status = nullptr) const {
        char *raw = scholar_plates_get(host.c_str(), port.c_str(), status);
        if (!raw) return {};
        std::string out(raw);
        free(raw);
        return out;
    }

    std::string native_apps(int *status = nullptr) const {
        char *raw = scholar_native_apps_get(host.c_str(), port.c_str(), status);
        if (!raw) return {};
        std::string out(raw);
        free(raw);
        return out;
    }

    std::string dial_stations(int *status = nullptr) const {
        char *raw = scholar_dial_get(host.c_str(), port.c_str(), status);
        if (!raw) return {};
        std::string out(raw);
        free(raw);
        return out;
    }

    std::string dial_verify(int *status = nullptr) const {
        char *raw = scholar_dial_verify_get(host.c_str(), port.c_str(), status);
        if (!raw) return {};
        std::string out(raw);
        free(raw);
        return out;
    }
};
} /* namespace scholar */
#endif

#endif /* COMMONS_SCHOLAR_H */
