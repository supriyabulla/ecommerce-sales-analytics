# Power BI Dashboard

Put the Power BI file here as `ecommerce_sales_dashboard.pbix` once it is built. This folder holds the build specification so the dashboard can be created consistently.

## Data sources

Use **either** option. Both give identical numbers.

| Option | How | Tables |
| --- | --- | --- |
| A. CSV files (simplest) | Get Data → Text/CSV | `data/processed/online_retail_clean.csv`, `data/processed/rfm_segments.csv` |
| B. MySQL | Get Data → MySQL database → `ecommerce_analytics` | `sales`, `rfm_segments` (optionally the views `v_monthly_revenue`, `v_customer_segments`) |

Create a relationship: `rfm_segments[CustomerID]` (one) → `online_retail_clean[CustomerID]` (many), single direction.

In Power Query, set `InvoiceDate` and `InvoiceDay` as Date/Time, `CustomerID` as Whole Number, and `Revenue`/`UnitPrice` as Fixed decimal number.

## Measures (DAX)

```DAX
Total Revenue = SUM ( online_retail_clean[Revenue] )
Orders = DISTINCTCOUNT ( online_retail_clean[InvoiceNo] )
Avg Order Value = DIVIDE ( [Total Revenue], [Orders] )
Customers = DISTINCTCOUNT ( online_retail_clean[CustomerID] )
Units Sold = SUM ( online_retail_clean[Quantity] )
Revenue Prior Month =
    CALCULATE ( [Total Revenue], DATEADD ( 'Date'[Date], -1, MONTH ) )
MoM Growth % = DIVIDE ( [Total Revenue] - [Revenue Prior Month], [Revenue Prior Month] )
Guest Revenue % =
    DIVIDE (
        CALCULATE ( [Total Revenue], online_retail_clean[HasCustomerID] = FALSE () ),
        [Total Revenue]
    )
```

Create a `Date` table with `CALENDARAUTO()` and relate `'Date'[Date]` to `online_retail_clean[InvoiceDay]`.

## Pages

### 1. Executive Sales Overview
- KPI cards: Total Revenue, Orders, Avg Order Value, Customers.
- Line chart: monthly revenue (`YearMonth`). Add a note that Dec 2011 is partial.
- Slicers: Country, Month.

### 2. Product Performance
- Bar chart: top 10 products by revenue (axis: `Description`, filter: Top N = 10 by `Total Revenue`).
- Bar chart: top 10 products by `Units Sold`.
- Table: StockCode, Description, Revenue, Units, Orders.

### 3. Customer Intelligence
- Bar chart: customers and revenue by `segment` (from `rfm_segments`).
- Scatter: Frequency (x) vs Monetary (y), colour by segment.
- Table: customer list for the selected segment (win-back view: filter to "Can't Lose Them" and "At Risk").
- Card: % one-time customers.

### 4. Sales Trends & Country Analysis
- Filled map or bar chart: revenue by `Country`; include a toggle or slicer to exclude the United Kingdom.
- Column chart: revenue by `DayOfWeek` (sort Monday to Sunday).
- Column chart: orders by `Hour`.

## Design notes
- Use currency format `£#,##0` on all revenue visuals.
- Keep colours consistent with the report charts in `reports/figures/`.
- Export a PDF/screenshot of each page into `dashboard/screenshots/` for the GitHub README.
