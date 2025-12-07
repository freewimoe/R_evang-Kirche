# Evangelische Kirche – Offenheitsanalyse

Repository scaffold for an R-based exploration of evangelische Kirche membership dynamics, exit behavior, and participation using open datasets (EKD/Destatis, ESS, EVS, and municipal portals).

## Projektüberblick

- **Fragestellungen**: Zeitliche und regionale Trends der Kirchenaustritte, individuelle Determinanten der Austrittsneigung, Spannungsfelder zwischen formaler Mitgliedschaft und gelebter Religionspraxis.
- **Datenquellen**: EKD-Jahreszahlen, Destatis-Regionalzahlen, European Social Survey, European Values Study, regionale Open-Data-Portale.
- **Outputs**: Reproduzierbare targets-Pipeline, explorative Notebooks, interaktive Quarto-Reporte.

## Struktur

```text
R/                     # Functions und Hilfsskripte
scripts/               # CLI-Skripte und Analyselogs
  download/            # Rohdatenimporte
  analysis/            # Ad-hoc-Auswertungen
notebooks/             # Quarto/Notebook-Analysen
reports/               # Präsentationen & Publikationsartefakte
config/                # Zugriffsschlüssel, Mapping-Tabellen (nicht im Repo verfolgen)
data/
  raw/                 # Unverarbeitete Dateien (nicht committen)
  processed/           # Aufbereitete Datenprodukte
  metadata/            # Datendokumentation, Dictionaries
tests/                 # testthat-basierte Checks
app/                   # Shiny-Anwendung "KirchenKompass"

```

## Getting Started

1. Stelle sicher, dass eine aktuelle R-Version installiert ist (>= 4.2) sowie Rtools unter Windows.
2. Öffne das Projekt in VS Code oder Positron/RStudio und installiere die empfohlenen Erweiterungen (siehe `.vscode/extensions.json`).
3. Initialisiere `renv` und installiere die Kernpakete:

   ```r
   renv::init()
   renv::install(c(
     "tidyverse", "janitor", "lubridate", "readxl", "httr2", "jsonlite",
     "targets", "tarchetypes", "arrow", "sf", "srvyr", "survey",
     "labelled", "stringi", "data.table", "duckdb",
     "essurvey", "evs", "quarto", "plotly", "highcharter", "flexdashboard"
   ))
   renv::snapshot()
   ```
4. Führe `targets::tar_make()` aus, sobald die Rohdaten-Skripte konfiguriert sind.
5. Nutze die Beispiel-Notebooks in `notebooks/` für explorative Analysen.
6. Starte die Shiny-App via `shiny::runApp("app")` oder `Rscript -e "shiny::runApp('app')"`.

## Hinweise

- Roh- und vertrauliche Daten unter `data/raw` sollten nicht eingecheckt werden; passe ggf. `.gitignore` an.
- Ergänze `config/credentials.yml` o.ä. für API-Schlüssel (nicht ins Repo).
- Dokumentiere Datenherkunft und Lizenzen in `reports/data_sources.md`.
- Die Shiny-App liefert getrennte Sichten für Leitung und Gemeinde; sie nutzt `targets`-Outputs, fällt bei fehlenden Daten jedoch auf Demo-Daten zurück.

Viel Erfolg beim Ausbau des Projekts!
