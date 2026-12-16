# Sewing-Line Bottleneck Detection — LINE-01 (Basic Crew-Neck T-Shirt)

End-to-end analytics project: **Excel → SQL (PostgreSQL) → Python → Tableau**, finishing with a written report.
Goal: find which operation limits total output on an 8-operation sewing line, and whether the cause is operational (downtime, defects) or structural (capacity, staffing).

> **Data disclosure:** all data is **synthetic**, built on realistic garment-manufacturing assumptions (SMV, staffing, targets, defect and downtime patterns). It is not real factory data. Absolute numbers illustrate the method; they are not measurements of a real line.

## Key findings

| Metric | Result |
|---|---|
| Primary bottleneck | **OP05 – Sleeve Attachment**, flagged in **37 of 40** operating hours |
| Secondary constraint | OP03 – Neck Rib Attachment (6 flagged hours) |
| OP05 achievement vs 80 pcs/hr target | **78.9%** (lowest on the line) at 96.2% utilisation |
| OP05 theoretical capacity | 76.9 pcs/hr, already below the 80 pcs/hr target |
| WIP queue ahead of OP05 | 93 pcs (end Day 1) → 495 pcs (end Day 5), ~5.3x |
| Input vs finished output | OP01 processed 3,422 pcs; OP08 finished 2,571 pcs (24.9% still in-line as WIP) |
| Total downtime | 279 of 19,200 machine-minutes (1.45%) – not the cause |
| Scenario estimate | Lifting OP05 to 95% of target (≈76 pcs/hr) = ≈ +20.3% output at the constraining station |

**Conclusion:** the bottleneck is structural (highest SMV, lowest capacity, single operator), not a downtime or quality problem. The +20.3% is a scenario estimate from the data, not a measured result.

## Charts (Python)

| | |
|---|---|
| ![Output vs target](images/chart1_output_vs_target.png) | ![Utilisation](images/chart3_utilisation.png) |
| ![Closing WIP](images/chart2_closing_wip.png) | ![Bottleneck hours](images/chart4_bottleneck_count.png) |

## Repository structure

```
sewing-line-bottleneck-analysis/
├── README.md
├── data/
│   ├── raw/            operations.csv, hourly_data.csv, source Excel workbook
│   └── processed/      SQL and Python outputs (summary tables)
├── sql/                sewing_line_analysis.sql
├── python/             notebook (HTML export)
├── images/             four charts used in the report
├── tableau/            LINE-01_Sewing_Bottleneck_Dashboard.twb
└── report/             final report (.docx and .pdf)
```

## Methodology

1. **Excel** – built and validated the dataset (8 operations × 8 hours × 5 days = 320 hourly records).
2. **SQL (PostgreSQL)** – loaded `operations` and `hourly_data`; the view `operation_bottleneck_summary` aggregates achievement, utilisation, WIP change, downtime, defects and bottleneck-hour counts per operation; a CASE rule assigns the final status (3+ bottleneck hours = Main Bottleneck).
3. **Python (pandas, matplotlib)** – exploratory analysis and the four charts above.
4. **Tableau Public** – four-sheet dashboard: Avg Output by Operation, Output Gap by Operation, Hourly Trend, Day × Operation Heatmap. Link: **<ADD TABLEAU PUBLIC URL>**

## How to reproduce

1. Create the schema and tables with `sql/sewing_line_analysis.sql`.
2. In the `COPY` statements, change `C:/Sewing_Project/...` to the location of `data/raw/operations.csv` and `data/raw/hourly_data.csv`.
3. Run the view and ranking query; the output matches `data/processed/sql_bottleneck_summary.csv`.

## Limitations

- Synthetic data; one 5-day window, so no seasonality, style-change or multi-week effects.
- No cost fields, so impact is stated in units and percentages only – no currency savings are claimed.
- Defect-rate link to capacity pressure (OP03/OP05 have the highest defect rates) is observed, not proven.
- The Tableau `.twb` points to a local CSV path; use the Tableau Public link to view the dashboard.

## Report

Full write-up: [`report/LINE-01_Sewing_Bottleneck_Report.pdf`](report/LINE-01_Sewing_Bottleneck_Report.pdf) (Word version alongside).
