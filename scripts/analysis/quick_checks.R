#!/usr/bin/env Rscript

source("R/packages.R")

if (!targets::tar_exists(merged_panel)) {
  stop("Bitte zuerst targets::tar_make() ausfuehren.")
}

panel <- targets::tar_read(merged_panel)

str(panel)
