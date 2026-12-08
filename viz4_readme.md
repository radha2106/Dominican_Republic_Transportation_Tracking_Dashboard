# Dominican Republic Transportation — Ridership & Revenue Dashboard

An end-to-end data analytics project modeling the public transportation system of the **Dominican Republic** (metro, bus, monorail, and cable car) across all of its provinces and regions: synthetic data generation in **Python (pandas)**, a relational data model in **MySQL**, and a Spanish-language, two-page **Power BI** report with year-over-year logic built on reusable DAX functions.

🔗 **Live Dashboard:** [Here](https://app.powerbi.com/view?r=eyJrIjoiOGEzZGQ0YTctM2FhOS00MzUzLTg4NjYtYWYwNTAyMmZjYjMwIiwidCI6IjQ4MjkzMjgyLTgzMmQtNGQwYi05ZTBmLTVmMmFmYTg5YTFlNCIsImMiOjJ9)

> ⚠️ **About the data:** all figures are synthetic and for portfolio purposes. Not every province or city in the country has every transportation mode, so the capacity inputs are a simplified model of the network, not official ridership or revenue numbers.

---

## 📊 What the Dashboard Shows

The report is written in Spanish (*Rendimiento General del Transporte de la República Dominicana*) for a local audience, with a year selector and a navigation switch between two pages. A footer note, built by a measure, always states the period covered (e.g. "Periodo actualizado desde enero 2024 hasta diciembre 2024").

| Page | What it's for |
|---|---|
| **Resumen (Summary)** | The national snapshot: four KPI cards (total revenue, average revenue, total passengers, average passengers), each with a year-over-year change line. Below them, a province-by-province table (revenue, average revenue, passengers, average passengers, change), a monthly revenue bar chart, a donut of passengers by transport mode (metro, bus, monorail, cable car), and revenue by region (Este, Norte, Sur). |
| **Regiones (Regions)** | The geographic view: an interactive map of the country's provinces with a region dropdown, KPI cards that update with the selected area, one-click buttons to filter by transport mode (bus, metro, monorail, cable car), a monthly revenue chart, passengers by day of the week, and a detailed province table. |

---
**A detail worth noticing:** the monthly revenue bars are color-coded automatically — **green** when a month earned more than the month before, **muted red** when it earned less, and **grey** for January, which has no previous month to compare with.

---

## 🧱 How It's Built — Architecture

```
Python / pandas (synthetic data)  →  CSV files  →  MySQL (schema + foreign keys)  →  Power BI (report)
```

A lean star schema: three dimension tables (calendar, transport methods, provinces) feed one fact table that records passengers and revenue.

### 1. Python — Data Generation

There's no official dataset behind this project, so two scripts build one from scratch:

**Calendar script** — builds a daily calendar for the chosen date range (2024 here). Everything is controlled by three parameters at the top (start date, end date, first index number), so extending it to more years is a one-line change. It produces year, month, month name, weekday, quarter, month-end, week start/end, a Weekday/Weekend flag, ISO week number, a `Mon-YY` label, Spanish month initials, and "latest year / month / week" helper values, plus a week offset that counts weeks relative to the most recent one.

**Main process script** — turns the calendar and a capacity table into the fact data:

1. Loads the calendar and a `capacity_by_metodos` file that lists, for each province and transport method, the number of units available and the minimum and maximum capacity per unit.
2. Keeps **working days only** (Monday–Friday) and drops ISO week 1.
3. Cross-joins every remaining date with every province/transport combination, so each combination gets a row for each day.
4. Calculates the capacity range for the day (units × capacity), then draws a random passenger count between the minimum and maximum with a **fixed random seed**, so the dataset is exactly reproducible.
5. Multiplies passengers by a fare that depends on the transport method (two price levels) to get revenue.
6. Exports the result as `full_transporte.csv`.

### 2. MySQL — Database (`drtransporte`)

A compact, clean model, written in plain-language terms:

**Dimension tables** (the lookups):
- `calendar` — the date table, with a unique constraint on each date and an index on month and month name for faster filtering.
- `metodos` — the transport methods (`vias`, unique) and their fare (`precios`).
- `provincias` — province code, province name, and the region it belongs to.

**Fact table** (what happened):
- `fullinfo` — one row per date, province, and transport method, with the passengers carried and the revenue earned.

Foreign keys link every fact row to a real date, province, and transport method, with `ON UPDATE CASCADE` and `ON DELETE RESTRICT`: if a lookup value is renamed the change flows through, but a lookup row can't be deleted while data depends on it. The data is loaded from the CSV files with `LOAD DATA LOCAL INFILE`.

### 3. Power BI — Reporting Layer

The model is intentionally small — a `main_table` fact table plus the `calendar` — and the measures live in a `_medidas` table. The most interesting piece is a **reusable DAX user-defined function**:

**`udf_last_year_result(measure)`** takes any measure and compares it with the previous year:
- It finds the selected year and the earliest year in the whole calendar; if the selected year *is* the earliest one, there is nothing to compare with and it returns blank.
- Otherwise it evaluates the measure for the previous year (`PREVIOUSYEAR`) and calculates the percentage change.
- It returns the change formatted as text with an up or down arrow (for example `+4.2%` with an up arrow).

Four measures call it — `ap_ganancias`, `ap_pasajeros`, `ap_avg_ganancias`, `ap_avg_pasajeros` (*ap* = *año pasado*, "last year") — so every year-over-year figure on the dashboard comes from one formula. This is why the cards currently read "cambio a año actual: --": the data covers only 2024, so there is no earlier year to compare against. The logic is already in place and lights up as soon as more years are loaded.

**The other measures:**
- `total_ganancias` and `total_pasajeros` — the base sums of revenue and passengers.
- `avg_ganancias` and `avg_pasajeros` — the average revenue and passengers per record of the main table.
- `past_month_color` — the color logic behind the monthly bars: grey for January, green when the month beat the previous one, muted red when it fell short.
- `subtitle` — builds the "period updated from … to …" footer, formatting the month names in Spanish (`es-ES`) from the earliest and latest dates in the selection.
- `ap_label` — the small caption text ("cambio a año actual:") shown on the cards.

---

## 🛠️ Tech Stack

- **Python** (pandas, numpy) — synthetic data generation with a reproducible random seed
- **MySQL** — schema design, indexing, foreign keys, CSV bulk loading
- **Power BI** — two-page report, map visual, DAX measures, and a user-defined function

---

## 💡 Ideas for Future Enhancements

- **Multi-year data** — generate 2023 and 2025 so the year-over-year logic already built into `udf_last_year_result` starts showing real changes.
- **Real data** — replace the synthetic capacities with figures published by the national transport authorities.
- **Capacity utilization** — compare passengers against available capacity to flag over-crowded or under-used routes.
- **Cost and profit** — add operating costs to turn revenue into margin per mode and region.
- **Weekend and holiday effects** — model weekend ridership and holiday dips, which the current generator leaves out.
- **Forecasting** — project next month's ridership and revenue from the seasonal pattern.
- **Language toggle** — a Spanish/English switch for the labels so the report reaches a wider audience.

---

## 📁 Repo Structure

```
├── python_calendar.py                 # Builds the calendar CSV
├── python_process.py                  # Builds the passengers/revenue fact CSV
├── drtransporte.sql                   # MySQL schema, constraints, and load template
├── dax_measures_and_functions.txt     # DAX measures and the udf_last_year_result function
└── README.md
```

## ⚠️ Known Limitations

This is a portfolio/demo project, so a few things are simplified or need attention before running it end to end:
- All data is synthetic. Not every province or city has every transport mode in real life; the capacity table is a simplified model, not an official one.
- File paths in the scripts point to a local folder, and the `LOAD DATA` statement is a template (file path, table name, and column list are left blank) — fill them in for your environment.
- The Python output uses different column names from the SQL table (`idx_date`, `id_provincias`, `id_metodos`, `price` vs. `id_date`, `id_province`, `id_transp`, `revenue`), and the calendar's `month` column is `months` in SQL. Map them in the `LOAD DATA` column list.
- The generator keeps Monday–Friday only and drops ISO week 1, so the first days of January are under-represented; the report's day-of-week chart also shows Saturday and Sunday values, so check that the data loaded matches the version of the script you run.
- The `provincias` and `metodos` lookups and the `capacity_by_metodos` input are prepared separately, not generated by these scripts. The script also defines a `month_year_capacity.csv` file name that it never exports.
- The doc comment above `udf_last_year_result` says "last month" but the function compares years.
- With a single year of data, all year-over-year indicators show "--" by design.

---