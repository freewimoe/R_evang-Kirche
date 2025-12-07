library(targets)
library(tarchetypes)

source("R/packages.R")
source("R/data_utils.R")
source("R/modeling.R")
source("R/visuals.R")

options(tidyverse.quiet = TRUE)

tar_option_set(
  packages = c(
    "tidyverse",
    "jsonlite",
    "httr2",
    "readxl",
    "janitor",
    "lubridate",
    "fs",
    "haven",
    "broom",
    "scales",
    "arrow",
    "sf",
    "labelled",
    "config",
    "quarto"
  )
)

list(
  tar_target(
    config_sources,
    config::get(file = "config/data_sources.yml")
  ),
  tar_target(
    ekd_raw,
    download_ekd(config_sources$ekd),
    cue = tar_cue(mode = "always")
  ),



  tar_target(
    ekd_clean,
    clean_ekd(ekd_raw)
  ),



  tar_target(
    merged_panel,
    merge_sources(ekd_clean)
  ),
  tar_target(
    modeling_inputs,
    build_model_inputs(merged_panel)
  ),
  tar_target(
    model_results,
    run_modeling_suite(modeling_inputs)
  ),
  tar_target(
    diagnostics,
    run_diagnostics(model_results)
  )
)
