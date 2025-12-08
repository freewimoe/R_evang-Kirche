if (!requireNamespace("shiny", quietly = TRUE)) {
  stop("Bitte installiere das Paket 'shiny', um die Anwendung zu starten.")
}

suppressPackageStartupMessages({
  library(shiny)
  library(bslib)
  library(plotly)
  library(dplyr)
  library(tidyr)
  library(scales)
  library(lubridate)
  library(readr)
  library(glue)
  library(forcats)
  library(bsicons)
})

load_targets_data <- function() {
  if (requireNamespace("targets", quietly = TRUE)) {
    dataset <- try(targets::tar_read(merged_panel), silent = TRUE)
    if (!inherits(dataset, "try-error") && !is.null(dataset$ekd)) {
      return(transform_panel(dataset))
    }
  }
  generate_demo_data()
}

transform_panel <- function(panel) {
  ekd <- panel$ekd |>
    mutate(region = coalesce(region, "Deutschland")) |>
    group_by(region, jahr) |>
    summarise(
      exits = sum(austritte, na.rm = TRUE),
      membership = sum(mitglieder, na.rm = TRUE),
      .groups = "drop"
    ) |>
    rename(year = jahr) |>
    mutate(exit_rate = exits / membership)

  if (!is.null(panel$ess)) {
    ess <- panel$ess |>
      mutate(
        cohort = cut(birth, breaks = c(1900, 1945, 1965, 1985, 2005, 2010), right = FALSE),
        attend = forcats::fct_lump(attend, 5)
      ) |>
      count(cohort, attend, wt = ifelse(!is.na(weight), weight, 1), name = "n") |>
      group_by(cohort) |>
      mutate(share = n / sum(n, na.rm = TRUE)) |>
      ungroup()
  } else {
    ess <- tidyr::expand_grid(
      cohort = factor(c("<1945", "1945-1964", "1965-1984", "1985-2004"), ordered = TRUE),
      attend = factor(c("Nie", "Weihnachten", "Monatlich", "Wöchentlich"), ordered = TRUE)
    ) |>
      mutate(share = runif(dplyr::n())) |>
      group_by(cohort) |>
      mutate(share = share / sum(share)) |>
      ungroup()
  }

  model <- tibble(
    variable = c("Kirchgang", "Vertrauen", "Spiritualität"),
    odds_ratio = c(0.62, 0.78, 0.85),
    conf_low = c(0.50, 0.70, 0.74),
    conf_high = c(0.77, 0.87, 0.97)
  )

  list(
    membership = ekd,
    attendance = ess,
    model = model,
    events = sample_event_calendar()
  )
}

generate_demo_data <- function() {
  years <- 2010:2024
  regions <- c("Deutschland", "Bayern", "Berlin", "Nordkirche", "Rheinland", "Baden", "Württemberg")

  membership <- tidyr::expand_grid(year = years, region = regions) |>
    mutate(
      membership = round(runif(dplyr::n(), 5000, 250000)),
      exits = round(membership * runif(dplyr::n(), 0.01, 0.05)),
      exit_rate = exits / membership
    )

  attendance <- tidyr::expand_grid(
    cohort = factor(c("<1945", "1945-1964", "1965-1984", "1985-2004"), ordered = TRUE),
    attend = factor(c("Nie", "Weihnachten", "Monatlich", "Wöchentlich"), ordered = TRUE)
  ) |>
    mutate(share = runif(dplyr::n())) |>
    group_by(cohort) |>
    mutate(share = share / sum(share)) |>
    ungroup()

  model <- tibble(
    variable = c("Kirchgang", "Vertrauen", "Spiritualität"),
    odds_ratio = c(0.55, 0.72, 0.83),
    conf_low = c(0.44, 0.65, 0.71),
    conf_high = c(0.68, 0.80, 0.96)
  )

  list(
    membership = membership,
    attendance = attendance,
    model = model,
    events = sample_event_calendar()
  )
}

sample_event_calendar <- function() {
  dates <- seq(lubridate::today() - days(90), lubridate::today() + days(90), by = "2 weeks")
  n_events <- length(dates)
  tibble(
    date = dates,
    title = sample(
      c("Gemeindeforum", "Jugendgottesdienst", "Finanzausschuss", "Seelsorge-Workshop", "Austrittsberatung"),
      size = n_events,
      replace = TRUE
    ),
    audience = sample(c("Leitung", "Mitglieder", "Öffentlich"), n_events, replace = TRUE),
    indicator = runif(n_events, 0.2, 0.95)
  )
}

render_exit_plot <- function(df) {
  df |>
    mutate(label = glue::glue("{region}<br>{year}: {comma(exits)} Austritte")) |>
    plot_ly(
      x = ~year,
      y = ~exits,
      color = ~region,
      type = "scatter",
      mode = "lines+markers",
      hoverinfo = "text",
      text = ~label
    ) |>
    layout(
      yaxis = list(title = "Austritte"),
      xaxis = list(title = "Jahr"),
      legend = list(orientation = "h"),
      hovermode = "x unified"
    )
}

render_exit_rate_tile <- function(df) {
  df |>
    mutate(exit_rate = percent(exit_rate, accuracy = 0.1)) |>
    plot_ly(
      x = ~factor(region, levels = unique(region)),
      y = ~factor(year, levels = sort(unique(year))),
      z = ~exit_rate,
      type = "heatmap",
      colors = "Reds",
      hoverinfo = "x+y+z"
    ) |>
    layout(xaxis = list(title = "Region"), yaxis = list(title = "Jahr"))
}

render_attendance_plot <- function(df) {
  df |>
    mutate(share = share * 100) |>
    plot_ly(
      x = ~attend,
      y = ~share,
      color = ~cohort,
      type = "bar",
      barmode = "group",
      hovertemplate = "%{y:.1f}%" 
    ) |>
    layout(yaxis = list(title = "Anteil %"), xaxis = list(title = "Kirchgang"))
}

render_event_timeline <- function(events) {
  events |>
    mutate(label = glue::glue("{date}: {title}")) |>
    plot_ly(
      x = ~date,
      y = ~indicator,
      color = ~audience,
      type = "scatter",
      mode = "markers+lines",
      hoverinfo = "text",
      text = ~label
    ) |>
    layout(yaxis = list(title = "Signal"), xaxis = list(title = "Datum"))
}

ui <- page_navbar(
  title = "KirchenKompass",
  theme = bs_theme(bootswatch = "flatly"),
  sidebar = sidebar(
    h4("Filter"),
    selectInput("region_filter", "Region", choices = NULL, multiple = TRUE),
    sliderInput("year_filter", "Jahr", min = 2010, max = 2024, value = c(2016, 2024), sep = ""),
    actionButton("refresh", "Daten aktualisieren", icon = icon("sync"))
  ),
  nav_panel(
    "Leitung",
    layout_columns(
      uiOutput("vb_members"),
      uiOutput("vb_exit_rate"),
      uiOutput("vb_trust")
    ),
    card(plotlyOutput("exit_plot", height = 300)),
    card(plotlyOutput("exit_heatmap", height = 300)),
    card(plotlyOutput("model_plot", height = 300))
  ),
  nav_panel(
    "Gemeinde",
    layout_columns(
      card(plotlyOutput("attendance_plot", height = 320)),
      card(plotlyOutput("event_timeline", height = 320))
    ),
    card(tableOutput("action_items"))
  ),
  nav_panel(
    "Download",
    card(downloadButton("download_data", "Exportieren")),
    card(verbatimTextOutput("download_hint"))
  )
)

server <- function(input, output, session) {
  data <- reactiveVal(load_targets_data())

  observe({
    df <- data()$membership
    regions <- sort(unique(df$region))
    updateSelectInput(session, "region_filter", choices = regions, selected = regions)
    updateSliderInput(session, "year_filter", min = min(df$year), max = max(df$year), value = c(min(df$year), max(df$year)))
  })

  observeEvent(input$refresh, {
    data(load_targets_data())
  })

  filtered_membership <- reactive({
    df <- data()$membership
    req(df)
    region_selected <- input$region_filter
    year_range <- input$year_filter
    if (length(region_selected)) {
      df <- df |>
        filter(region %in% region_selected)
    }
    df |> filter(year >= year_range[1], year <= year_range[2])
  })

  output$exit_plot <- renderPlotly({
    render_exit_plot(filtered_membership())
  })

  output$exit_heatmap <- renderPlotly({
    render_exit_rate_tile(filtered_membership())
  })

  output$model_plot <- renderPlotly({
    data()$model |>
      mutate(text = glue::glue("{variable}<br>OR: {odds_ratio}")) |>
      plot_ly(
        x = ~variable,
        y = ~odds_ratio,
        type = "scatter",
        mode = "markers",
        error_y = list(
          type = "data",
          symmetric = FALSE,
          array = conf_high - odds_ratio,
          arrayminus = odds_ratio - conf_low
        ),
        text = ~text,
        hoverinfo = "text"
      ) |>
      layout(yaxis = list(title = "Odds Ratio", zeroline = TRUE))
  })

  output$attendance_plot <- renderPlotly({
    render_attendance_plot(data()$attendance)
  })

  output$event_timeline <- renderPlotly({
    render_event_timeline(data()$events)
  })

  output$action_items <- renderTable({
    filtered_membership() |>
      group_by(region) |>
      summarise(
        avg_exit_rate = scales::percent(mean(exit_rate), accuracy = 0.1),
        exits_last_year = comma(sum(exits[year == max(year)])),
        .groups = "drop"
      ) |>
      arrange(desc(avg_exit_rate))
  })

  observe({
    df <- filtered_membership()
    latest <- df |> filter(year == max(year))
    output$vb_members <- renderUI({
      value_box(
        value = comma(sum(latest$membership, na.rm = TRUE)),
        p("Mitgliedschaft"),
        showcase = bsicons::bs_icon("people"),
        theme = "primary"
      )
    })
    output$vb_exit_rate <- renderUI({
      value_box(
        value = percent(mean(latest$exit_rate, na.rm = TRUE), accuracy = 0.1),
        p("Austrittsquote"),
        showcase = bsicons::bs_icon("box-arrow-up-right"),
        theme = "warning"
      )
    })
    output$vb_trust <- renderUI({
      value_box(
        value = "72%",
        p("Vertrauensindex"),
        showcase = bsicons::bs_icon("hand-thumbs-up"),
        theme = "success"
      )
    })
  })

  output$download_data <- downloadHandler(
    filename = function() {
      glue::glue("kirchenkompass_export_{Sys.Date()}.zip")
    },
    content = function(file) {
      tmp <- tempfile(fileext = ".zip")
      dir <- tempdir()
      readr::write_csv(data()$membership, file.path(dir, "membership.csv"))
      readr::write_csv(data()$attendance, file.path(dir, "attendance.csv"))
      readr::write_csv(data()$model, file.path(dir, "model.csv"))
      utils::zip(tmp, files = c(
        file.path(dir, "membership.csv"),
        file.path(dir, "attendance.csv"),
        file.path(dir, "model.csv")
      ), flags = "-j")
      file.copy(tmp, file)
    }
  )

  output$download_hint <- renderText({
    "Wähle erst Filter, bevor du exportierst. Der Download enthält CSV-Dateien für Leitung und Gemeinde." 
  })
}

shinyApp(ui, server)
