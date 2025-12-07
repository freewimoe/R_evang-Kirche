build_model_inputs <- function(panel) {
  panel
}

run_modeling_suite <- function(inputs) {
  list(
    logistic = broom::tidy(glm(
      formula = membership_exit ~ attendance + age + gender + trust_inst,
      data = inputs$ess,
      family = binomial()
    )),
    multilevel = NULL
  )
}

run_diagnostics <- function(models) {
  purrr::map(models, ~ .x)
}
