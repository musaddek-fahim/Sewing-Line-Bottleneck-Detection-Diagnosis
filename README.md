<div align="center">

# 🧵 Sewing-Line Bottleneck Detection — LINE-01

**Which operation is choking the line, and why?**
An end-to-end analytics project on a garment sewing line: Excel → SQL → Python → Tableau → Report.

![Excel](https://img.shields.io/badge/Excel-217346?style=for-the-badge&logo=microsoftexcel&logoColor=white)
![PostgreSQL](https://img.shields.io/badge/PostgreSQL-4169E1?style=for-the-badge&logo=postgresql&logoColor=white)
![Python](https://img.shields.io/badge/Python-3776AB?style=for-the-badge&logo=python&logoColor=white)
![Tableau](https://img.shields.io/badge/Tableau-E97627?style=for-the-badge&logo=tableau&logoColor=white)

[📊 Live Dashboard](<ADD-TABLEAU-PUBLIC-URL>) · [📄 Full Report (PDF)](report/LINE-01_Sewing_Bottleneck_Report.pdf) · [🗃️ SQL](sql/sewing_line_analysis.sql)

</div>

> ⚠️ **Data disclosure:** all data is **synthetic**, built on realistic garment-manufacturing assumptions (SMV, staffing, targets, defect and downtime patterns). It is not real factory data. Absolute numbers illustrate the method, not a real line.

---

## 🎯 The Problem

A sewing line is a chain: the slowest operation sets the pace for everything after it. When a line "runs behind", the real question is **where** and **why**. This project answers three questions for LINE-01 (Basic Crew-Neck T-Shirt, 8 sequential operations, target 80 pcs/hr):

1. Which single operation limits total output?
2. Is the cause operational (downtime, defects) or structural (capacity, staffing)?
3. How big is the opportunity if the constraint is fixed?

## 🔑 Key Findings

| Metric | Result |
|---|---|
|  Primary bottleneck | **OP05 – Sleeve Attachment**, flagged in **37 of 40** hours |
|  Secondary constraint | OP03 – Neck Rib Attachment (6 flagged hours) |
|  OP05 achievement vs 80 pcs/hr target | **78.9%** (lowest on the line), at **96.2% utilisation** |
|  OP05 theoretical capacity | **76.9 pcs/hr**, already below the 80 pcs/hr target |
|  WIP queue ahead of OP05 | 93 → 495 pcs over the week (**~5.3×**) |
|  Pieces not finished | OP01 processed 3,422; OP08 finished 2,571 → **24.9%** still in-line as WIP |
|  Total downtime | 279 of 19,200 machine-minutes (**1.45%**) → not the cause |

**Conclusion:** the bottleneck is **structural** — OP05 has the highest SMV (0.78 min/pc), the lowest capacity and a single operator. It is not a downtime or quality problem.

**Scenario estimate:** lifting OP05 to 95% of target (≈76 pcs/hr, from 63.15) would raise output at the constraining station by **≈ 20.3%**. This is a projection from the data, not a measured result.

## 📈 Charts (Python)

| Output vs Target | Utilisation |
|:---:|:---:|
| ![Output vs target](images/chart1_output_vs_target.png) | ![Utilisation](images/chart3_utilisation.png) |
| **Closing WIP (where work piles up)** | **Bottleneck-flagged hours** |
| ![Closing WIP](images/chart2_closing_wip.png) | ![Bottleneck hours](images/chart4_bottleneck_count.png) |

## 🔬 Operation-Level Summary

| Op | Operation | SMV | Capacity (pcs/hr) | Avg Output | Achievement | Utilisation | Bottleneck hrs |
|---|---|---|---|---|---|---|---|
| OP01 | Shoulder Join | 0.55 | 109.1 | 85.55 | 106.9% | 93.8% | 0 |
| OP02 | Neck Rib Preparation | 0.45 | 133.3 | 85.93 | 107.4% | 75.5% | 0 |
| OP03 | Neck Rib Attachment | 0.68 | 88.2 | 74.78 | 93.5% | 95.3% | **6** |
| OP04 | Sleeve Hem | 0.50 | 120.0 | 75.15 | 93.9% | 72.5% | 0 |
| **OP05** | **Sleeve Attachment** | **0.78** | **76.9** | **63.15** | **78.9%** | **96.2%** | **37** |
| OP06 | Side Seam | 0.60 | 100.0 | 63.53 | 79.4% | 72.7% | 0 |
| OP07 | Bottom Hem | 0.65 | 92.3 | 63.90 | 79.9% | 81.1% | 0 |
| OP08 | Final Inspect & Fold | 0.52 | 115.4 | 64.28 | 80.3% | 62.4% | 0 |

High utilisation + low achievement at OP03 and OP05 is the signature of a capacity ceiling, not idle or understaffed stations.

## 💡 Recommendations

| # | Action | Target | Effort |
|---|---|---|---|
| 1 | Add a second operator / helper at Sleeve Attachment | OP05 | Low |
| 2 | Method study to cut SMV from 0.78 toward ~0.60–0.65 min | OP05 | Medium |
| 3 | WIP ceiling / andon alert ahead of OP05 (e.g. flag above 100 pcs) | OP05 | Low |
| 4 | Cross-train OP04 / OP06 operators (~72% utilised) as floaters | OP04, OP06 | Low |
| 5 | Same WIP monitoring on Neck Rib Attachment, the next constraint | OP03 | Low |
| 6 | Track achievement % daily, not weekly | All | Low |

## 🛠️ Methodology

```mermaid
flowchart LR
    A[Excel<br/>build & validate<br/>320 records] --> B[PostgreSQL<br/>views & ranking]
    B --> C[Python<br/>pandas + matplotlib]
    C --> D[Tableau Public<br/>4-sheet dashboard]
    D --> E[Report<br/>findings & actions]
```

1. **Excel** – built and validated the dataset (8 operations × 8 hours × 5 days = 320 hourly records).
2. **SQL (PostgreSQL)** – loaded `operations` and `hourly_data`; the view `operation_bottleneck_summary` aggregates achievement, utilisation, WIP change, downtime, defects and bottleneck-hour counts; a CASE rule labels each operation (3+ bottleneck hours = *Main Bottleneck*).
3. **Python** – exploratory analysis and the four charts above.
4. **Tableau Public** – four sheets: Avg Output by Operation, Output Gap by Operation, Hourly Trend, Day × Operation Heatmap.

## 📁 Repository Structure

```
sewing-line-bottleneck-analysis/
├── README.md
├── data/
│   ├── raw/            operations.csv, hourly_data.csv, source Excel workbook
│   └── processed/      sql_bottleneck_summary.csv, Python exports
├── sql/                sewing_line_analysis.sql
├── python/             analysis notebook
├── images/             charts used in this README and the report
├── tableau/            LINE-01_Sewing_Bottleneck_Dashboard.twb
└── report/             final report (.pdf and .docx)
```

## ▶️ How to Reproduce

1. Create the schema and tables with `sql/sewing_line_analysis.sql`.
2. In the `COPY` statements, replace `C:/Sewing_Project/...` with the path to `data/raw/operations.csv` and `data/raw/hourly_data.csv`.
3. Run the view and the ranking query. The output should match `data/processed/sql_bottleneck_summary.csv`.

## ⚖️ Limitations

- **Synthetic data** over a single 5-day window: no seasonality, style changes or multi-week trends.
- **No cost fields**, so impact is in units and percentages only. No currency savings are claimed.
- The higher defect rates at OP03/OP05 coincide with capacity pressure; this is observed, not proven.
- The Tableau `.twb` points to a local CSV path. Use the live dashboard link to view it.

## 👤 Author

**Fahim** — Industrial & Production Engineering, Islamic University of Technology (IUT)
[LinkedIn](<ADD-LINKEDIN-URL>) · [GitHub](<ADD-GITHUB-URL>)
