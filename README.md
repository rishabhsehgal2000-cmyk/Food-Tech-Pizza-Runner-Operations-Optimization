# 🍕 Pizza Runner — SQL Analytics & Power BI Dashboard Project

## 📋 Project Overview

Pizza Runner is a newly launched pizza delivery brand with an 80s retro theme. The founders built a mobile ordering app and assembled a team of runners for deliveries — but they had **no analytical visibility into what was actually happening operationally**. Raw data (Jan 2020 – Oct 2020) sat across 6 disconnected tables with heavily dirty fields: distances stored as text with "km" appended, durations as free text, cancellation reasons as unstructured strings, and extras/exclusions as comma-separated topping IDs buried in a single text column.

This project transitions the business from raw, unusable data to a **fully clean, query-ready analytical layer** powering four Power BI dashboards covering Sales, Delivery Performance, Topping Intelligence, and Runner Workforce — enabling non-technical stakeholders across marketing, operations, CRM, and management to self-serve answers to their core business questions.

| 🍕 2 Pizza Types | 🛵 10 Runner Records | 📦 14 Customer Orders | 🧅 12 Unique Toppings |
|---|---|---|---|
| Meatlovers & Vegetarian | Jan 2020 – Oct 2020 | Across 6 relational tables | With extras & exclusion tracking |

---

## 📊 Power BI Dashboards

Four self-serve dashboards built for non-technical business stakeholders:

| Dashboard | Business Purpose |
|---|---|
| 🍕 Pizza Sales Performance | Total orders, pizza popularity, peak hours, customer extras & exclusions trends |
| 🚴 Delivery Performance | Runner efficiency, avg delivery duration, cancellation rate, distance vs duration scatter |
| 🧅 Pizza Recipes & Toppings | Most added extras, most excluded toppings, avg toppings per pizza, topping trends |
| 👷 Runner Workforce | Runner registrations, deliveries per runner, performance ranking, active runner KPIs |

---

## 🎯 Business & Analytical Objectives

- **Sales Intelligence:** Identify which pizzas and toppings are selling, when peak order hours occur, and what customers are customising — enabling data-backed menu and promotional decisions.
- **Runner Performance Monitoring:** Determine which runners are underperforming on delivery time and cancellation rate — enabling operational interventions before customers churn.
- **Topping Intelligence:** Surface which toppings customers most frequently exclude or add as extras — signalling recipe issues, upsell opportunities, or default recipe update candidates.
- **Customer Retention:** Calculate churn rate using a 60-day activity window to identify customers who have stopped ordering — enabling targeted CRM win-back campaigns.
- **Workforce Planning:** Track runner registration growth vs. order volume to ensure supply-demand balance in delivery capacity.

---

## 📊 Dataset & Feature Architecture

Six relational tables in a case study dataset spanning January 2020 – October 2020:

| Table | Rows | Key Columns |
|---|---|---|
| `customer_orders` | 14 | order_id, customer_id, pizza_id, exclusions (text), extras (text), order_time |
| `runner_orders` | 10 | order_id, runner_id, pickup_time (text), distance (text+km), duration (text+min), cancellation |
| `runners` | 4 | runner_id, registration_date |
| `pizza_names` | 2 | pizza_id, pizza_name (Meatlovers / Vegetarian) |
| `pizza_recipes` | 2 | pizza_id, toppings (comma-separated CSV string) |
| `pizza_toppings` | 12 | topping_id, topping_name |

**Key Data Quality Issues:**
- `distance` and `duration` stored as `nvarchar` (e.g. `"20km"`, `"32 minutes"`) — required REPLACE + CAST before any numeric calculation
- `extras` and `exclusions` stored as comma-separated topping ID strings (e.g. `"1, 4"`) — required XML parsing to explode into individual rows
- `'null'` stored as a literal string vs actual `NULL` values — mixed throughout, required UPPER(LTRIM(RTRIM())) normalisation
- Cancellation field stored as free text — `NULL` = successfully delivered, non-NULL = cancelled

---

## ⚙️ Analytical Pipeline

### Phase 1 — Data Cleaning (SQL)

Created `*_new` cleaned tables from all 6 originals:

- Stripped `"km"` and `"minutes"` from `distance`/`duration` using `REPLACE + CAST` to convert to numeric types
- Normalised literal `'null'` strings to actual `NULL` using `UPPER(LTRIM(RTRIM()))` comparisons
- Standardised the `cancellation` field for consistent NULL-based delivery status filtering
- Built a multi-stage cleaning CTE with `LTRIM(RTRIM())` applied at the token level during XML parsing
- Used `PATINDEX('%[^0-9]%', val) = 0` as a final guard to reject non-numeric tokens before joining

### Phase 2 — SQL Analytics (30+ Queries)

**Order & Customer Analytics:**

| Query | Business Purpose |
|---|---|
| Total orders & unique customers | Top-line volume KPIs |
| Avg orders/customer, avg pizzas/customer | Loyalty & order size dynamics |
| Most ordered pizza (TOP 1) | Menu performance |
| Pizza popularity by day of week | Campaign scheduling intelligence |
| Customer-wise extras & exclusions count | Personalisation demand signal |
| Churn rate (60-day activity window) | CRM retention targeting |

**Runner Performance Analytics:**

| Query | Business Purpose |
|---|---|
| Total delivered orders (NULL cancellation filter) | Confirmed delivery count |
| Avg delivery duration (non-cancelled only) | Ops efficiency benchmark |
| Orders/runner, pizzas/runner | Runner throughput |
| Avg distance/runner | Route efficiency |
| Cancellation rate per runner | Individual reliability flagging |
| Deliveries per runner ranked | Performance leaderboard |

**Topping Intelligence (Advanced SQL — XML Parsing + PIVOT):**

Used `CROSS APPLY + XML parsing` to explode comma-separated topping IDs from both `extras` and `exclusions` columns into one row per topping. Built a `PIVOT` crosstab (`new_table`) with columns: `topping_name | Exclusion_Order_Count | Extra_Order_Count` — the source for most excluded/most added topping queries and Power BI stacked bar charts.

---

## 📈 Key Business Findings

- **Topping explosion revealed customer customisation patterns** — most frequently excluded toppings flagged a potential recipe issue; most added extras identified clear upsell opportunities and candidates for default recipe updates.
- **Cancellation rate varied significantly by runner** — per-runner cancellation analysis provided operations with an objective framework to flag underperforming runners before customer satisfaction is impacted.
- **Churn rate calculation using 60-day window** — identified which customers had stopped ordering, enabling precision CRM targeting for win-back campaigns.
- **Delivery duration vs. distance scatter** — surfaced runners whose delivery time was disproportionate to distance, indicating inefficient routing rather than simply longer routes.

---

## 🛠️ Core Technique — SQL XML Parsing for Topping Explosion

The `extras` and `exclusions` columns stored multiple topping IDs as a single comma-separated text string (e.g. `"1, 4"`). To count how often each individual topping was added or excluded, every row needed to be exploded into one row per topping ID.

**Approach used:** `CROSS APPLY + XML parsing` — wrapping the CSV in XML tags, then using `.nodes('/x')` to split each topping into its own row. The result was then `JOIN`ed to `pizza_toppings` to resolve IDs to names.

**Why not STRING_SPLIT()?** `STRING_SPLIT()` (SQL Server 2016+) is simpler but gives less control over whitespace handling. With messy real-world data — mixed spaces, `'null'` strings, potential semicolons — the XML CROSS APPLY approach allowed `LTRIM/RTRIM` at the token level and `PATINDEX` validation before joining. In production with clean, consistent data, `STRING_SPLIT()` would be the right call.

---

## 📐 KPI Definitions

| KPI | Formula | Business Use |
|---|---|---|
| Churn Rate % | `(Total_Customers - Active_Customers) / Total_Customers × 100` | CRM retention targeting · Active = ordered in last 60 days |
| Cancellation Rate / Runner | `COUNT(cancellation IS NOT NULL) / COUNT(*) per runner_id` | Flags unreliable runners |
| Avg Delivery Duration | `AVG(CAST(duration AS INT)) WHERE cancellation IS NULL` | Ops efficiency benchmark — non-cancelled only |
| Avg Orders Per Customer | `COUNT(DISTINCT order_id) / COUNT(DISTINCT customer_id)` | Loyalty & frequency indicator |
| Extras vs Exclusion Count | `ISNULL([Exclusion], 0)` / `ISNULL([Extra], 0)` from PIVOT on `new_table` | Menu optimisation signal |

---

## 🔴 Real Setback — What Went Wrong & How I Fixed It

**The Problem:** Extras/exclusions parsing was completely broken on the first attempt. The data was inconsistent — some rows had spaces after commas (`"1, 4"`), some had the literal string `"null"` instead of actual `NULL`, some were truly empty, and some had semicolons as delimiters. A simple split approach failed silently — `TRY_CONVERT` returned `NULL` for `" 4"` (space before 4), causing toppings to be dropped from the count without any error. Initial extra/exclusion counts were **undercounting by ~30%**.

**The Fix:** Multi-stage cleaning CTE + robust XML tokenisation. Built a `cleaned` CTE first, converting literal `'NULL'` strings to actual `NULL` using `UPPER(LTRIM(RTRIM()))`. In the XML parsing step added `LTRIM(RTRIM())` on every extracted token before `TRY_CONVERT`, handled both comma and semicolon delimiters with nested `REPLACE`, and added `PATINDEX('%[^0-9]%', val) = 0` as a final guard to reject any non-numeric token that slipped through.

> **Key lesson:** Always validate parsed tokens before joining — silent drops are worse than visible errors.

---

## 📂 Repository Structure
```
├── data/
│   └── pizza_runner_raw.xlsx          # Raw source data (6 tables)
├── sql/
│   ├── data_cleaning.sql              # Creates *_new cleaned tables from all 6 originals
│   ├── customer_order_analytics.sql   # Orders, customers, churn rate, pizza popularity
│   ├── runner_performance.sql         # Delivery duration, distance, cancellation rate/runner
│   └── topping_intelligence.sql       # XML parsing, PIVOT crosstab, extras vs exclusions
├── powerbi/
│   └── Pizza_Runner_Dashboard.pbix    # 4-dashboard Power BI report
└── README.md
```
