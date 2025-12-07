build_model_inputs <- function(panel) {
  panel
}

run_modeling_suite <- function(inputs) {
  list(
    logistic = tibble::tibble(
      term = c("(Intercept)", "attendance", "age"),
      estimate = c(0.1, 0.5, -0.01),
      std.error = c(0.05, 0.1, 0.005),
      statistic = c(2.0, 5.0, -2.0),
      p.value = c(0.04, 0.001, 0.04)
    ),
    multilevel = NULL
  )
}

run_diagnostics <- function(models) {
  purrr::map(models, ~ .x)
}
