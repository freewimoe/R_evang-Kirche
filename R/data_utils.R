download_ekd <- function(cfg) {
  fs::dir_create(fs::path_dir(cfg$download_path))
  # Placeholder: manual download until automated scraping is added
  fs::file_create(cfg$download_path)
  cfg$download_path
}

download_destatis <- function(cfg) {
  fs::dir_create(fs::path_dir(cfg$download_path))
  creds <- load_credentials("destatis")
  client <- request(cfg$api) |>
    req_url_path_append("data") |>
    req_url_path_append(cfg$dataset) |>
    req_url_query(region = cfg$region_key, format = "csv") |>
    {
      if (!is.null(creds)) {
        req_auth_basic(., creds$username, creds$password)
      } else {
        .
      }
    } |>
    req_perform()
  writeBin(resp_body_raw(client), cfg$download_path)
  cfg$download_path
}

download_ess <- function(cfg) {
  creds <- load_credentials("ess")
  if (!is.null(creds)) {
    esssurvey::set_ess_config(creds$email, creds$password)
  }
  raw <- esssurvey::import_rounds(rounds = cfg$rounds, countries = cfg$countries)
  haven::write_dta(raw, cfg$download_path)
  cfg$download_path
}

download_evs <- function(cfg) {
  raw <- evs_download(release = cfg$release, countries = cfg$countries)
  haven::write_dta(raw, cfg$download_path)
  cfg$download_path
}

clean_ekd <- function(path) {
  readxl::read_excel(path) |>
    clean_names()
}

clean_destatis <- function(path) {
  readr::read_csv(path, show_col_types = FALSE) |>
    clean_names()
}

clean_ess <- function(path) {
  haven::read_dta(path) |>
    as_tibble() |>
    clean_names()
}

clean_evs <- function(path) {
  haven::read_dta(path) |>
    as_tibble() |>
    clean_names()
}

merge_sources <- function(ekd, destatis, ess, evs) {
  list(ekd = ekd, destatis = destatis, ess = ess, evs = evs)
}

load_credentials <- function(service) {
  path <- "config/credentials.yml"
  if (!fs::file_exists(path)) {
    return(NULL)
  }
  yaml <- config::get(file = path, config = "default")
  yaml[[service]]
}
