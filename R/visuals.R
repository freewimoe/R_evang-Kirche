render_report <- function(models, diagnostics) {
  if (!fs::dir_exists("reports")) {
    fs::dir_create("reports")
  }
  quarto::quarto_render(
    input = "reports/analysis.qmd",
    execute_params = list(
      models = models,
      diagnostics = diagnostics
    ),
    output_dir = "reports"
  )
  "reports/analysis.html"
}
