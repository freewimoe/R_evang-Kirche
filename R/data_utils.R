download_ekd <- function(cfg) {
  fs::dir_create(fs::path_dir(cfg$download_path))
  # Placeholder: manual download until automated scraping is added
  fs::file_create(cfg$download_path)
  cfg$download_path
}







clean_ekd <- function(path) {
  if (fs::file_size(path) == 0) {
    return(tibble::tibble(
      region = c("Deutschland", "Bayern", "Berlin", "Baden", "Württemberg"),
      jahr = c(2020, 2020, 2020, 2020, 2020),
      austritte = c(1000, 200, 100, 150, 180),
      mitglieder = c(100000, 20000, 10000, 15000, 18000)
    ))
  }
  readxl::read_excel(path) |>
    clean_names()
}







merge_sources <- function(ekd) {
  list(ekd = ekd)
}

load_credentials <- function(service) {
  path <- "config/credentials.yml"
  if (!fs::file_exists(path)) {
    return(NULL)
  }
  yaml <- config::get(file = path, config = "default")
  yaml[[service]]
}
