# E-Commerce Logistics Performance & Optimization | 2026

An end-to-end data analytics portfolio project combining **Python, SQL, statistical analysis, machine learning, mathematical optimization, and Tableau** to assess delivery performance and explore improved carrier allocation.

[View the interactive Tableau workbook](https://public.tableau.com/views/E-CommerceLogisticsPerformanceandOptimization2026/LogisticsOptimization) · [Analysis notebook](notebooks/) · [SQL queries](sql/) · [Dataset information](data/README.md)

> **Key result:** The selected optimization scenario reduces the model-estimated late delivery rate from 53.96% to 49.37%, a reduction of 4.60 percentage points (8.52% relative to the baseline). These are simulated outcomes, not realized operational improvements.

## Business objectives

- Evaluate delivery reliability across carriers, shipping methods, warehouses, and order months.
- Identify factors associated with delays, shipping costs, customer satisfaction, and returns.
- Estimate late delivery risk and shipping costs using predictive models.
- Explore cost-risk trade-offs in carrier allocation under assumed capacity constraints.

## Dataset

[E-Commerce Delivery Analytics Dataset](https://www.kaggle.com/datasets/datascikhan/e-commerce-delivery-and-shipping-data-2026) by Shair Khan, available on Kaggle under CC0 (Public Domain).

| Metric | Value |
|---|---:|
| Orders | 50,000 |
| Unique customers | 6,348 |
| Delivered orders | 44,184 |
| Countries | 17 |
| Carriers | 8 |
| Warehouses | 10 |
| Original / engineered columns | 30 / 42 |
| Order period | January–December 2026 |

The dataset contains synthetic records. Raw data is downloaded programmatically in the notebook rather than stored in this repository.

## Interactive dashboards

Open the [Tableau Public workbook](https://public.tableau.com/views/E-CommerceLogisticsPerformanceandOptimization2026/LogisticsOptimization) and use the dashboard tabs to switch between the two views.

### 1. Logistics Performance

Executive KPIs, on-time performance by carrier, monthly trends, and interactive country filtering. Delivery reliability metrics are calculated over completed deliveries.

![Logistics Performance dashboard](dashboards/Logistics%20Performance.png)

### 2. Logistics Optimization

Baseline versus optimized expected late rates, scenario comparisons, carrier allocation, and capacity sensitivity.

![Logistics Optimization dashboard](dashboards/Logistics%20Optimization.png)

## Analytical workflow

| Stage | Approach |
|---|---|
| Data preparation | Missing-value treatment, consistency checks, outlier assessment, feature engineering |
| SQL business analysis | 14 analytical queries in SQLite using aggregates, CTEs, joins, subqueries, and window functions |
| Exploratory analysis | Distributions, carrier and monthly comparisons, cost patterns, customer ratings |
| Statistical analysis | Pearson and Spearman correlations, chi-square tests, Mann–Whitney U test, effect sizes |
| Predictive modeling | Logistic regression for late risk; random forest regression for shipping cost |
| Optimization | Normalized cost-risk objective, linear programming, unique assignment and capacity constraints |
| Visualization | Two interactive Tableau dashboards |

## Key findings

- **Delivery reliability:** 45.90% of completed deliveries arrived on time; 54.10% arrived late.
- **Carrier performance:** SwiftShip achieves the highest overall on-time rate (54.62%), while GlobalExpress has the lowest (36.78%). Service mix and distance matter when comparing carriers.
- **Shipping cost:** Distance is strongly associated with cost (Pearson correlation = 0.8172; Spearman correlation = 0.8685).
- **Customer experience:** 92.41% of on-time deliveries receive four or five stars, compared with 13.71% of late deliveries.
- **Weather:** Its observed association with lateness is stronger than that of carrier identity (Cramér's V = 0.4060 vs. 0.1110).

These findings describe associations in simulated data, not causal effects.

## Predictive modeling

Both models use a customer-grouped training/test split on delivered orders: 35,475 training orders and 8,709 test orders, with zero overlapping customers.

### Late delivery risk — Logistic regression

| Metric | Result |
|---|---:|
| Majority-class baseline accuracy | 53.98% |
| Accuracy | 78.84% |
| Precision | 80.52% |
| Recall | 80.20% |
| F1-score | 0.8036 |
| ROC-AUC | 0.8847 |
| Brier score | 0.1387 |

### Shipping cost — Random forest regression

| Metric | Result |
|---|---:|
| Baseline MAE | $82.77 |
| Model MAE | $6.22 |
| RMSE | $10.25 |
| R² | 0.9909 |

The high regression fit may reflect the synthetic cost-generation mechanism. Performance on real shipments has not been established.

## Mathematical optimization

The carrier allocation model evaluates 69,672 possible assignments for 8,709 test orders and eight carriers. It minimizes a normalized weighted combination of predicted shipping cost and expected late deliveries.

Constraints require one carrier per order and compliance with assumed carrier capacity. The base capacity is set at 120% of each carrier's observed test workload (rounded up). Five cost-risk scenarios are evaluated using SciPy linear programming, with feasibility and integrality checks.

### Selected scenario — Cost Priority (75% cost, 25% risk)

| Metric | Baseline | Optimized |
|---|---:|---:|
| Estimated shipping cost | $1,035,352 | $1,035,012 |
| Expected late deliveries | 4,699.81 | 4,299.34 |
| Expected late rate | 53.96% | 49.37% |

- Relative expected-risk reduction: **8.52%**.
- Expected late-rate reduction: **4.60 percentage points**.
- Estimated cost reduction: about **0.033%**, too small to claim meaningful savings given model uncertainty.
- Reassigned orders: **7,602 (87.29%)**.

### Capacity sensitivity

| Capacity multiplier | Expected late rate |
|---|---:|
| 1.0 | 50.46% |
| 1.1 | 49.86% |
| 1.2 | 49.37% |
| 1.3 | 48.96% |
| 1.5 | 48.32% |

Greater assumed capacity reduces expected lateness in these simulated scenarios. The cost of acquiring additional capacity is not modeled.

## Business recommendations

1. Monitor on-time delivery rates by carrier and shipping method rather than relying on overall rankings alone.
2. Prioritize high-risk shipments for review using validated risk scores and known weather and route information.
3. Benchmark shipping costs by service and distance, and investigate extreme cost ratios.
4. Pilot carrier reassignment on a limited scale, adding eligibility rules, switching costs, and reassignment limits before deployment.
5. Track customer ratings and return requests alongside delivery KPIs.

## Limitations

- The source data is synthetic; results do not represent actual company operations.
- Predictive models are evaluated on delivered orders and a customer-grouped split, not a forward-in-time operational validation.
- Carrier-substitution predictions are simulated counterfactuals, not verified causal carrier effects.
- Carrier capacities and eligibility are assumptions; contracts, temporal capacity limits, and switching costs are omitted.
- The high reassignment rate indicates the need for operational stability constraints. No realized cost savings or service improvements are claimed.

## Repository structure

```text
ecommerce-logistics-performance-analysis/
├── dashboards/      # Tableau dashboard images
├── data/          # Dataset source and documentation
├── notebooks/     # End-to-end Jupyter analysis
├── sql/           # SQL business questions
├── .gitignore
├── requirements.txt
└── README.md
```

## How to reproduce

1. Clone or download this repository.
2. Open the notebook in Google Colab or a Python 3 Jupyter environment.
3. Install dependencies if needed:

   ```bash
   pip install -r requirements.txt
   ```

4. Run the notebook from top to bottom. It downloads the Kaggle dataset, cleans data, populates SQLite, trains models, solves allocation scenarios, and exports results for Tableau.
5. Run the SQL files against the generated SQLite database and its `orders` table, or review the SQL outputs in the notebook.

The notebook contains saved results and plots. Dependency versions are not pinned; dataset or library updates can change results.

---

**Portfolio focus:** Data Analytics · Business Intelligence · Statistics · Operations Research · Mathematical Optimization
