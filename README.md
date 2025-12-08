# KirchenKompass: Analyse von Kirchenaustritten

Willkommen beim **KirchenKompass**. Dieses Projekt ist eine datengestützte Analyseplattform, um Trends bei Kirchenaustritten in der Evangelischen Kirche in Deutschland (EKD) zu verstehen und zu visualisieren.

Es verbindet interne Statistiken (Mitgliederzahlen) mit externen sozialwissenschaftlichen Daten (European Social Survey, European Values Study), um Zusammenhänge zwischen gesellschaftlichem Wandel und kirchlicher Bindung zu erforschen.

## 🎯 Zielsetzung

*   **Monitoring:** Wie entwickeln sich die Austrittszahlen in verschiedenen Landeskirchen (z.B. Bayern, Rheinland, Baden, Württemberg)?
*   **Analyse:** Welche Faktoren (Alter, Vertrauen in Institutionen, Kirchgangshäufigkeit) korrelieren mit der Wahrscheinlichkeit eines Austritts?
*   **Prognose:** Wie könnte sich die Mitgliederzahl in den nächsten Jahren entwickeln?

## 🚀 Schnellstart

### Voraussetzungen
Sie benötigen eine aktuelle Installation von **R** (Version 4.2+) und idealerweise **RStudio** oder **VS Code**.

### Installation

1.  Laden Sie dieses Projekt herunter (Clone oder Download als ZIP).
2.  Öffnen Sie das Projekt in Ihrer Entwicklungsumgebung.
3.  Installieren Sie die notwendigen Pakete. In der R-Konsole:
    ```r
    install.packages("renv")
    renv::restore() # Installiert alle exakten Paketversionen
    ```

### App starten

Um das Dashboard zu öffnen, führen Sie folgenden Befehl in der R-Konsole aus:

```r
shiny::runApp("app")
```

Alternativ im Terminal:
```bash
Rscript -e "shiny::runApp('app')"
```

## 📊 Datenquellen & Bedienung

Das Dashboard ist interaktiv. Sie können:
*   **Filtern:** Wählen Sie oben links eine oder mehrere Landeskirchen aus (z.B. "Baden" und "Württemberg").
*   **Zeitraum:** Nutzen Sie den Schieberegler unten links, um den Analysezeitraum einzugrenzen.
*   **Tabs:** Wechseln Sie zwischen "Übersicht" (KPIs), "Analyse" (Statistische Modelle) und "Prognose".

### Eigene Daten einbinden

Standardmäßig läuft die App mit **Demo-Daten**, damit Sie sofort starten können. Um echte Daten zu nutzen:

1.  Erstellen Sie eine Excel-Datei (`ekd_jahreszahlen.xlsx`) mit den Spalten `Region`, `Jahr`, `Mitglieder`, `Austritte`.
2.  Speichern Sie diese Datei im Ordner `data/raw/`.
3.  Führen Sie die Daten-Pipeline aus, um die Datenbank zu aktualisieren:
    ```r
    targets::tar_make()
    ```
4.  Starten Sie die App neu.

## 🛠️ Technische Struktur

Das Projekt folgt professionellen Standards für Reproduzierbarkeit:

*   **`app/`**: Enthält den Quellcode für das Shiny-Dashboard.
*   **`R/`**: Enthält wiederverwendbare Funktionen für Datenimport (`data_utils.R`), Modellierung (`modeling.R`) und Grafik (`visuals.R`).
*   **`_targets.R`**: Definiert die Daten-Pipeline. Hier wird festgelegt, welche Schritte in welcher Reihenfolge ausgeführt werden müssen.
*   **`config/`**: Konfigurationsdateien für Datenquellen.

## ❓ Hilfe & Support

Bei technischen Problemen (z.B. "Rscript not found") schauen Sie bitte in die Datei `production.md` (nur für Entwickler sichtbar) oder kontaktieren Sie den Maintainer.
