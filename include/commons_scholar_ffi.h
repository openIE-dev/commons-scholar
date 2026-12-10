#ifndef COMMONS_SCHOLAR_FFI_H
#define COMMONS_SCHOLAR_FFI_H

#include <stdint.h>

#ifdef __cplusplus
extern "C" {
#endif

/** Returns static version string ("0.73.0"). Do NOT pass to commons_ffi_string_free. */
const char* commons_ffi_version(void);

/**
 * Runs offline Unicode/CJK/Thai/Indic/Arabic bigram BM25 retrieval.
 * Passing NULL or empty docs_json uses the bundled grounded seed corpus.
 * Caller MUST free the returned pointer with commons_ffi_string_free().
 */
char* commons_ffi_search_offline_json(const char* docs_json, const char* query, uint32_t top_k);

/**
 * Extracts YouTube/PeerTube/arXiv/DOI references from HN/discourse comments JSON,
 * enforces strict Sybil-resistant 1-vote-per-distinct-author deduplication, attaches
 * neutral 50% mid-talk keyframes (hq2.jpg) + publisher thumbnails + "Why?" excerpts,
 * and screens DOIs with truth.lock (non_arbiter = true).
 * Caller MUST free the returned pointer with commons_ffi_string_free().
 */
char* commons_ffi_rank_picks_json(const char* comments_json);

/**
 * Computes scholar-plate/1 4-layer registered (L0..L3) coordinates for GPU scrollytelling
 * and spatial Apple visionOS / Meta Quest 3 depth rendering at scroll_progress_milli [0..1000].
 * Caller MUST free the returned pointer with commons_ffi_string_free().
 */
char* commons_ffi_plate_layers_json(const char* plate_id, uint32_t scroll_progress_milli);

/**
 * Verifies a .bib or plain-text DOI list offline against truth.lock integrity rules.
 * Caller MUST free the returned pointer with commons_ffi_string_free().
 */
char* commons_ffi_truth_lock_bib_json(const char* bib_text);

/**
 * Returns the 36-station global Dial. FM radio & ethnomusicology directory JSON,
 * optionally filtered by macro-region or mood (passing NULL/empty returns all 36).
 * Caller MUST free the returned pointer with commons_ffi_string_free().
 */
char* commons_ffi_dial_stations_json(const char* region, const char* mood);

/** Frees any non-NULL heap string returned by commons_ffi_* functions. */
void commons_ffi_string_free(char* ptr);

#ifdef __cplusplus
}
#endif

#endif /* COMMONS_SCHOLAR_FFI_H */
