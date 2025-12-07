library(targets)
library(tarchetypes)

source("R/packages.R")
source("R/data_utils.R")
source("R/modeling.R")
source("R/visuals.R")

options(tidyverse.quiet = TRUE)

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
    destatis_raw,
    download_destatis(config_sources$destatis),
    cue = tar_cue(mode = "always")
  ),
  tar_target(
    ess_raw,
    download_ess(config_sources$ess),
    cue = tar_cue(mode = "always")
  ),
  tar_target(
    evs_raw,
    download_evs(config_sources$evs),
    cue = tar_cue(mode = "always")
  ),
  tar_target(
    ekd_clean,
    clean_ekd(ekd_raw)
  ),
  tar_target(
    destatis_clean,
    clean_destatis(destatis_raw)
  ),
  tar_target(
    ess_clean,
    clean_ess(ess_raw)
  ),
  tar_target(
    evs_clean,
    clean_evs(evs_raw)
  ),
  tar_target(
    merged_panel,
    merge_sources(ekd_clean, destatis_clean, ess_clean, evs_clean)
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
  ),
  tar_target(
    publish_report,
    render_report(model_results, diagnostics)
  )
)
