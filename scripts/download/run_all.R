#!/usr/bin/env Rscript

source("R/packages.R")
source("R/data_utils.R")

cfg <- config::get(file = "config/data_sources.yml")

download_ekd(cfg$ekd)
download_destatis(cfg$destatis)
download_ess(cfg$ess)
download_evs(cfg$evs)
