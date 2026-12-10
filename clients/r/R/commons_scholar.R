# Commons Scholar — Native R SDK v0.73.0 (`https://scholar.askdavidc.ai`)
# Zero mandatory CRAN dependencies; uses `jsonlite::fromJSON` automatically when installed.

SCHOLAR_SDK_VERSION <- "0.73.0"

scholar_base_url <- function() {
  Sys.getenv("COMMONS_SCHOLAR_URL", unset = "https://scholar.askdavidc.ai")
}

scholar_get_raw <- function(route, query = list(), base_url = scholar_base_url()) {
  base <- sub("/+$", "", base_url)
  path <- if (startsWith(route, "/")) route else paste0("/", route)
  qs <- ""
  if (length(query) > 0) {
    parts <- vapply(names(query), function(k) {
      val <- query[[k]]
      if (is.null(val) || identical(val, "")) return("")
      paste0(utils::URLencode(k, reserved = TRUE), "=", utils::URLencode(as.character(val), reserved = TRUE))
    }, character(1))
    parts <- parts[nzchar(parts)]
    if (length(parts) > 0) qs <- paste0("?", paste(parts, collapse = "&"))
  }
  con <- url(paste0(base, path, qs), open = "rb")
  on.exit(close(con), add = TRUE)
  paste(readLines(con, warn = FALSE, encoding = "UTF-8"), collapse = "\n")
}

scholar_parse <- function(raw_json) {
  if (requireNamespace("jsonlite", quietly = TRUE)) {
    jsonlite::fromJSON(raw_json, simplifyVector = TRUE)
  } else {
    raw_json
  }
}

scholar_ask <- function(q, top = 6L, base_url = scholar_base_url()) {
  scholar_parse(scholar_get_raw("/api/ask", list(q = q, top = as.integer(top)), base_url = base_url))
}

commons_scholar_ask <- scholar_ask

scholar_handbook_df <- function(q = "", domain = "") {
  raw_csv <- scholar_get_raw("/api/reference/handbook", list(q = q, domain = domain, format = "csv"))
  utils::read.csv(text = raw_csv, stringsAsFactors = FALSE)
}

scholar_reference <- function(slug, q = "") {
  clean <- sub("^/+", "", slug)
  scholar_parse(scholar_get_raw(paste0("/api/reference/", clean), list(q = q)))
}

scholar_bench <- function(q = "", leaderboard = FALSE, live_eval = FALSE) {
  if (isTRUE(leaderboard)) {
    scholar_parse(scholar_get_raw("/api/reference/scholar-bench", list(mode = "leaderboard", q = q)))
  } else {
    scholar_parse(scholar_get_raw("/api/reference/scholar-bench", list(q = q, live_eval = if (isTRUE(live_eval)) "1" else "")))
  }
}

scholar_walden_lineage <- function(q = "") {
  scholar_reference("walden-lineage", q = q)
}

scholar_tufazip_codec <- function(q = "") {
  scholar_reference("tufazip-codec", q = q)
}

scholar_wai1_tufa_archive <- function(q = "") {
  scholar_reference("wai1-tufa-archive", q = q)
}

scholar_multimodal_mdl_scheduler <- function(q = "") {
  scholar_reference("multimodal-mdl-scheduler", q = q)
}

scholar_training_commons <- function(q = "") {
  scholar_reference("training-commons", q = q)
}

scholar_sdk_registry <- function() {
  scholar_reference("sdk-registry", q = "")
}

scholar_channels <- function(slug = "", base_url = scholar_base_url()) {
  clean <- sub("^/+|/+$", "", slug)
  route <- if (nzchar(clean)) paste0("/api/channels/", clean) else "/api/channels"
  scholar_parse(scholar_get_raw(route, list(), base_url = base_url))
}

scholar_jouledb_distinction <- function(q, top = 6L, base_url = scholar_base_url()) {
  scholar_parse(scholar_get_raw("/api/jouledb/distinction", list(q = q, top = as.integer(top)), base_url = base_url))
}

scholar_distinction_receipt <- function(q, top = 8L, base_url = scholar_base_url()) {
  scholar_parse(scholar_get_raw("/api/distinction-receipt", list(q = q, top = as.integer(top)), base_url = base_url))
}

scholar_price_per_distinction <- scholar_distinction_receipt

scholar_capsules <- function(ecosystem = "", base_url = scholar_base_url()) {
  scholar_parse(scholar_get_raw("/api/capsules", list(ecosystem = ecosystem), base_url = base_url))
}

scholar_coding_nucleus <- function(stratum = "", base_url = scholar_base_url()) {
  params <- if (nzchar(stratum)) list(stratum = stratum) else list()
  scholar_parse(scholar_get_raw("/api/nucleus", params, base_url = base_url))
}

scholar_nucleus_decompose <- function(code, lang = "rust", base_url = scholar_base_url()) {
  scholar_parse(scholar_get_raw("/api/nucleus/decompose", list(code = code, lang = lang), base_url = base_url))
}

scholar_software_factory <- function(base_url = scholar_base_url()) {
  scholar_parse(scholar_get_raw("/api/factory", list(), base_url = base_url))
}

scholar_legacy_lift <- function(code, dialect = "", base_url = scholar_base_url()) {
  scholar_parse(scholar_get_raw("/api/nucleus/legacy-lift", list(code = code, dialect = dialect), base_url = base_url))
}

scholar_post_git_vcs <- function(tribe = "", base_url = scholar_base_url()) {
  params <- if (nzchar(tribe)) list(tribe = tribe) else list()
  scholar_parse(scholar_get_raw("/api/vcs", params, base_url = base_url))
}

scholar_post_git_vcs_simulate <- function(op = "merge", base_url = scholar_base_url()) {
  scholar_parse(scholar_get_raw("/api/vcs/simulate", list(op = op), base_url = base_url))
}

scholar_kepler_zero_llm <- function(era = "", base_url = scholar_base_url()) {
  params <- if (nzchar(era)) list(era = era) else list()
  scholar_parse(scholar_get_raw("/api/kepler", params, base_url = base_url))
}

scholar_kepler_synthesize <- function(symbol = "rail_pd_500hz", base_url = scholar_base_url()) {
  scholar_parse(scholar_get_raw("/api/kepler/synthesize", list(symbol = symbol), base_url = base_url))
}

scholar_omni_cleanroom <- function(family = "", base_url = scholar_base_url()) {
  params <- if (nzchar(family)) list(family = family) else list()
  scholar_parse(scholar_get_raw("/api/omni", params, base_url = base_url))
}

scholar_omni_compile <- function(kernel = "k0-fma-dot", base_url = scholar_base_url()) {
  scholar_parse(scholar_get_raw("/api/omni/compile", list(kernel = kernel), base_url = base_url))
}

scholar_app_blueprint <- function(camp = "", base_url = scholar_base_url()) {
  params <- if (nzchar(camp)) list(camp = camp) else list()
  scholar_parse(scholar_get_raw("/api/blueprint", params, base_url = base_url))
}

scholar_app_blueprint_compile <- function(blueprint = "b0-clinical-trial-ledger", base_url = scholar_base_url()) {
  scholar_parse(scholar_get_raw("/api/blueprint/compile", list(blueprint = blueprint), base_url = base_url))
}

scholar_flight_sre <- function(camp = "", base_url = scholar_base_url()) {
  params <- if (nzchar(camp)) list(camp = camp) else list()
  scholar_parse(scholar_get_raw("/api/flight", params, base_url = base_url))
}

scholar_flight_simulate <- function(topology = "payment-webhook-saga", base_url = scholar_base_url()) {
  scholar_parse(scholar_get_raw("/api/flight/simulate", list(topology = topology), base_url = base_url))
}

scholar_surface_sync <- function(camp = "", base_url = scholar_base_url()) {
  params <- if (nzchar(camp)) list(camp = camp) else list()
  scholar_parse(scholar_get_raw("/api/surface", params, base_url = base_url))
}

scholar_surface_compile <- function(surface = "s0-evidence-search-desk", base_url = scholar_base_url()) {
  scholar_parse(scholar_get_raw("/api/surface/compile", list(surface = surface), base_url = base_url))
}

scholar_form_cleanroom <- function(base_url = scholar_base_url()) {
  scholar_parse(scholar_get_raw("/api/form", list(), base_url = base_url))
}

scholar_form_verify <- function(kernel = "k0-fma-dot", sensor = "INA228-DC-Shunt", base_url = scholar_base_url()) {
  scholar_parse(scholar_get_raw("/api/form/verify", list(kernel = kernel, sensor = sensor), base_url = base_url))
}

scholar_hourglass_v1 <- function(base_url = scholar_base_url()) {
  scholar_parse(scholar_get_raw("/api/hourglass", list(), base_url = base_url))
}

scholar_hourglass_verify <- function(kernel = "k0-fma-dot", cut_point = 17L, base_url = scholar_base_url()) {
  scholar_parse(scholar_get_raw("/api/hourglass/verify", list(kernel = kernel, cut_point = as.integer(cut_point)), base_url = base_url))
}

scholar_cospan_interfaces <- function(base_url = scholar_base_url()) {
  scholar_parse(scholar_get_raw("/api/cospan", list(), base_url = base_url))
}

scholar_cospan_verify <- function(preset = "mars-orbiter-lbfs", base_url = scholar_base_url()) {
  scholar_parse(scholar_get_raw("/api/cospan/verify", list(preset = preset), base_url = base_url))
}

scholar_fabric_r1_r5 <- function(base_url = scholar_base_url()) {
  scholar_parse(scholar_get_raw("/api/fabric", list(), base_url = base_url))
}

scholar_fabric_verify <- function(preset = "rtos-1khz-servo", base_url = scholar_base_url()) {
  scholar_parse(scholar_get_raw("/api/fabric/verify", list(preset = preset), base_url = base_url))
}

scholar_open_standards <- function(base_url = scholar_base_url()) {
  scholar_parse(scholar_get_raw("/api/standards", list(), base_url = base_url))
}

scholar_standards_verify <- function(preset = "clean-jcr1-s5-arl7", base_url = scholar_base_url()) {
  scholar_parse(scholar_get_raw("/api/standards/verify", list(preset = preset), base_url = base_url))
}

scholar_substrate_24 <- function(base_url = scholar_base_url()) {
  scholar_parse(scholar_get_raw("/api/substrate", list(), base_url = base_url))
}

scholar_substrate_verify <- function(preset = "clean-24of24-jouleplan-pool-mesh", base_url = scholar_base_url()) {
  scholar_parse(scholar_get_raw("/api/substrate/verify", list(preset = preset), base_url = base_url))
}

scholar_liquid_silicon <- function(base_url = scholar_base_url()) {
  scholar_parse(scholar_get_raw("/api/silicon", list(), base_url = base_url))
}

scholar_liquid_silicon_verify <- function(preset = "clean-9target-fpos-vault16-wai2", base_url = scholar_base_url()) {
  scholar_parse(scholar_get_raw("/api/silicon/verify", list(preset = preset), base_url = base_url))
}

scholar_quantum_spice <- function(base_url = scholar_base_url()) {
  scholar_parse(scholar_get_raw("/api/quantum", list(), base_url = base_url))
}

scholar_quantum_verify <- function(preset = "clean-lrat-qir-spice-trojan-moq", base_url = scholar_base_url()) {
  scholar_parse(scholar_get_raw("/api/quantum/verify", list(preset = preset), base_url = base_url))
}

scholar_formulaic_dreaming <- function(base_url = scholar_base_url()) {
  scholar_parse(scholar_get_raw("/api/dreaming", list(), base_url = base_url))
}

scholar_dreaming_verify <- function(preset = "clean-fdm6tier-pec-pauli-radhard-dma-dbsp", base_url = scholar_base_url()) {
  scholar_parse(scholar_get_raw("/api/dreaming/verify", list(preset = preset), base_url = base_url))
}

scholar_ucb_bonding <- function(base_url = scholar_base_url()) {
  scholar_parse(scholar_get_raw("/api/bonding", list(), base_url = base_url))
}

scholar_bonding_verify <- function(preset = "clean-bondword-arrive334-landauer40-accept24-qec", base_url = scholar_base_url()) {
  scholar_parse(scholar_get_raw("/api/bonding/verify", list(preset = preset), base_url = base_url))
}

scholar_ucb_threebody <- function(base_url = scholar_base_url()) {
  scholar_parse(scholar_get_raw("/api/threebody", list(), base_url = base_url))
}

scholar_threebody_verify <- function(preset = "clean-threebody-landauer-v3-weyl-perm-dct2-surf-350", base_url = scholar_base_url()) {
  scholar_parse(scholar_get_raw("/api/threebody/verify", list(preset = preset), base_url = base_url))
}

scholar_ucb_lstar <- function(base_url = scholar_base_url()) {
  scholar_parse(scholar_get_raw("/api/lstar", list(), base_url = base_url))
}

scholar_lstar_verify <- function(preset = "clean-lstar-8floors-21tracks-ruler12117-reseed-mcp-jouledb040-366", base_url = scholar_base_url()) {
  scholar_parse(scholar_get_raw("/api/lstar/verify", list(preset = preset), base_url = base_url))
}

scholar_global_coverage <- function(base_url = scholar_base_url()) {
  scholar_parse(scholar_get_raw("/api/global-coverage", list(), base_url = base_url))
}

scholar_global_coverage_verify <- function(preset = "clean-global-55lang-36doc-10ui-rtl-wcag22-4diamond-oa", base_url = scholar_base_url()) {
  scholar_parse(scholar_get_raw("/api/global-coverage/verify", list(preset_id = preset), base_url = base_url))
}

scholar_ucb_liquid <- function(base_url = scholar_base_url()) {
  scholar_parse(scholar_get_raw("/api/liquid", list(), base_url = base_url))
}

scholar_liquid_verify <- function(preset = "clean-liquid-5tier-liqb1-antihist-lstar24-clutch", base_url = scholar_base_url()) {
  scholar_parse(scholar_get_raw("/api/liquid/verify", list(preset = preset), base_url = base_url))
}

scholar_ucb_treesitter <- function(base_url = scholar_base_url()) {
  scholar_parse(scholar_get_raw("/api/treesitter", list(), base_url = base_url))
}

scholar_treesitter_verify <- function(preset = "clean-treesitter-cst6-census411-sense7-raid-lcc-fp61", base_url = scholar_base_url()) {
  scholar_parse(scholar_get_raw("/api/treesitter/verify", list(preset = preset), base_url = base_url))
}

scholar_picks <- function(base_url = scholar_base_url()) {
  scholar_parse(scholar_get_raw("/api/picks", list(), base_url = base_url))
}

scholar_picks_verify <- function(preset = "clean-hn-distinct-author-50pct-frame-truth-lock", base_url = scholar_base_url()) {
  scholar_parse(scholar_get_raw("/api/picks/verify", list(preset_id = preset), base_url = base_url))
}

scholar_plates <- function(plate_id = "rram-40nm-landauer", base_url = scholar_base_url()) {
  scholar_parse(scholar_get_raw("/api/plates", list(plate_id = plate_id), base_url = base_url))
}

scholar_native_apps <- function(base_url = scholar_base_url()) {
  scholar_parse(scholar_get_raw("/api/apps", list(), base_url = base_url))
}

scholar_dial_stations <- function(region = "", base_url = scholar_base_url()) {
  params <- if (nzchar(region)) list(region = region) else list()
  scholar_parse(scholar_get_raw("/api/dial", params, base_url = base_url))
}

scholar_dial_verify <- function(preset = "clean-dial-36-stations-7-regions-10-moods", base_url = scholar_base_url()) {
  scholar_parse(scholar_get_raw("/api/dial/verify", list(preset_id = preset), base_url = base_url))
}
