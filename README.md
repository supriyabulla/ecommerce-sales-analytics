# 🛒 E-Commerce Sales & Customer Intelligence

An end-to-end Data Analytics project focused on analyzing e-commerce transactions, understanding customer purchasing behaviour, identifying sales trends and generating actionable business insights using Python, SQL and Power BI.

## 📌 Project Overview

E-commerce businesses generate large volumes of transactional data every day. Analyzing this data helps businesses understand customer preferences, monitor sales performance, identify profitable products and make data-driven decisions.

This project aims to transform raw retail transaction data into meaningful business insights through data cleaning, exploratory data analysis, SQL-based analysis, customer segmentation and interactive visualization.

## 🎯 Project Objectives

- Analyze overall sales and revenue performance.
- Identify top-performing products and countries.
- Understand customer purchasing patterns.
- Examine monthly, daily and seasonal sales trends.
- Calculate key business performance indicators.
- Perform customer segmentation using RFM analysis.
- Develop an interactive dashboard for business decision-making.
- Generate actionable recommendations based on analytical findings.

## 📂 Dataset

**Dataset:** UCI Online Retail Dataset

**Source:** https://archive.ics.uci.edu/dataset/352/online+retail

The dataset contains approximately 541,909 transaction records from a UK-based online retailer between December 2010 and December 2011.

### Key Attributes

| Column | Description |
|---|---|
| InvoiceNo | Transaction invoice number |
| StockCode | Product identification code |
| Description | Product description |
| Quantity | Number of units purchased |
| InvoiceDate | Date and time of transaction |
| UnitPrice | Price per unit |
| CustomerID | Customer identification number |
| Country | Customer's country |

## 🛠️ Technology Stack

| Technology | Purpose |
|---|---|
| Python | Data analysis and preprocessing |
| Pandas | Data manipulation and cleaning |
| NumPy | Numerical operations |
| Matplotlib | Data visualization |
| Seaborn | Statistical visualization |
| MySQL | Database management and SQL analysis |
| Power BI | Interactive business intelligence dashboards |
| Jupyter Notebook | Development and experimentation |
| Git & GitHub | Version control and project management |

## 🔍 Project Workflow

The project follows an end-to-end data analytics workflow.

### 1. Data Understanding
- Load and inspect the dataset.
- Understand data types and attributes.
- Examine missing values and duplicate records.
- Generate initial data quality summaries.

### 2. Data Cleaning & Preprocessing
- Handle missing values.
- Identify duplicate transactions.
- Investigate cancelled invoices.
- Handle invalid quantities and prices.
- Convert date columns into appropriate formats.
- Create calculated features such as revenue.

### 3. Exploratory Data Analysis (EDA)
- Analyze total revenue and transaction volume.
- Identify top-selling products.
- Study country-wise sales performance.
- Analyze monthly and seasonal revenue trends.
- Understand customer purchasing behaviour.
- Visualize important patterns and relationships.

### 4. SQL-Based Analysis
- Perform aggregation and filtering.
- Analyze product and customer performance.
- Use joins, subqueries and CTEs.
- Apply window functions.
- Calculate revenue rankings and running totals.

### 5. Customer Segmentation
Implement RFM analysis:

- **Recency:** How recently a customer purchased.
- **Frequency:** How often a customer purchased.
- **Monetary:** How much a customer spent.

Use these metrics to identify meaningful customer segments and understand their contribution to revenue.

### 6. Interactive Dashboard
Develop a Power BI dashboard containing:

- Executive Sales Overview.
- Product Performance Analysis.
- Customer Intelligence.
- Sales Trends and Country Analysis.

### 7. Business Insights
Translate analytical findings into actionable recommendations to support business decisions.

## 📁 Repository Structure

```text
ecommerce-sales-analytics/
│
├── data/
│   ├── raw/                      # Online Retail.xlsx (not committed)
│   └── processed/                # cleaned CSVs and RFM table (generated, not committed)
│
├── notebooks/
│   ├── 01_data_understanding.ipynb
│   ├── 02_data_cleaning.ipynb
│   ├── 03_exploratory_data_analysis.ipynb
│   └── 04_customer_segmentation.ipynb
│
├── sql/
│   └── analysis_queries.sql      # MySQL schema, data load and analysis queries
│
├── dashboard/
│   ├── README.md                 # Power BI build specification
│   ├── ecommerce_sales_dashboard.pbix
│   ├── ecommerce_sales_dashboard.pdf
│   └── screenshots/              # dashboard page previews used in this README
│
├── reports/
│   ├── figures/                  # charts produced by the notebooks
│   ├── phase1_column_profile.csv
│   ├── phase2_cleaning_log.csv
│   ├── phase3_*.csv              # KPI, product, country and monthly tables
│   ├── rfm_segment_summary.csv
│   └── business_insights.md
│
├── requirements.txt
├── .gitignore
└── README.md
```

*Note: `data/` contents are generated locally by the notebooks and are listed in `.gitignore`.*

## ⚙️ Installation & Setup

### Prerequisites

- Python 3.x
- Jupyter Notebook
- MySQL
- Power BI Desktop

### Step 1: Clone the Repository

```bash
git clone https://github.com/supriyabulla/ecommerce-sales-analytics.git
```

### Step 2: Navigate to the Project Directory

```bash
cd ecommerce-sales-analytics
```

### Step 3: Create a Virtual Environment

```bash
python -m venv venv
```

Activate it:

**Windows:**
```bash
venv\Scripts\activate
```

**Mac/Linux:**
```bash
source venv/bin/activate
```

### Step 4: Install Dependencies

```bash
pip install -r requirements.txt
```

### Step 5: Launch Jupyter Notebook

```bash
jupyter notebook
```

### Step 6: Get the Dataset

Either run `01_data_understanding.ipynb`, which downloads the UCI zip into `data/raw/` automatically, or download it yourself from the UCI repository and place `Online Retail.xlsx` in `data/raw/`.

### Step 7: Run the Notebooks in Order

| Order | Notebook | Produces |
| --- | --- | --- |
| 1 | `01_data_understanding.ipynb` | Raw data profile (`reports/phase1_column_profile.csv`) |
| 2 | `02_data_cleaning.ipynb` | `data/processed/online_retail_clean.csv`, cleaning log |
| 3 | `03_exploratory_data_analysis.ipynb` | KPI tables and charts in `reports/` |
| 4 | `04_customer_segmentation.ipynb` | `data/processed/rfm_segments.csv`, segment summary |

Then open `sql/analysis_queries.sql` in MySQL Workbench (update the two file paths in the load section) and follow `dashboard/README.md` to build the Power BI report.

## 💡 Key Findings

Full detail and recommendations: [`reports/business_insights.md`](reports/business_insights.md).

- Total revenue of about **£9.97M** from 19,720 orders and 4,333 known customers.
- **September–November produced 41%** of January–November revenue.
- **833 products (22% of the catalogue)** generate 80% of revenue.
- The **top 10% of customers generate 60%** of known-customer revenue; 35% of customers bought only once.
- The UK accounts for **85%** of revenue; several export markets depend on only a handful of buyers.
- RFM shows **Champions are 26% of customers but 68% of revenue**; a group of high-value customers ("Can't Lose Them") has gone quiet and is the best win-back target.

## 📈 Dashboard Preview

The Power BI report has four pages. The full file is in [`dashboard/ecommerce_sales_dashboard.pbix`](dashboard/ecommerce_sales_dashboard.pbix), and a PDF export is in [`dashboard/ecommerce_sales_dashboard.pdf`](dashboard/ecommerce_sales_dashboard.pdf). Build details are in [`dashboard/README.md`](dashboard/README.md).

### 1. Executive Sales Overview
Headline KPIs (revenue, orders, average order value, customers), a daily revenue trend, and country and date filters. December 2011 is a partial month.

![Executive Sales Overview](dashboard/screenshots/01_executive_sales_overview.jpeg)

### 2. Product Performance
Top products by revenue and by units sold, plus a product-level table.

![Product Performance](dashboard/screenshots/02_product_performance.jpeg)

### 3. Customer Intelligence
RFM segments plotted by order frequency and spend, a customer table, and the one-time customer rate (35%).

![Customer Intelligence](dashboard/screenshots/03_customer_intelligence.jpeg)

### 4. Sales Trends & Country Analysis
Revenue by country, revenue by weekday, and orders by hour of day.

![Sales Trends and Country Analysis](dashboard/screenshots/04_sales_trends_country_analysis.jpeg)

## 📊 Expected Outcomes

- A cleaned and structured retail transaction dataset.
- Detailed exploratory data analysis.
- SQL queries for business-oriented analysis.
- Customer segmentation using RFM.
- Interactive Power BI dashboards.
- Data-driven business insights and recommendations.

## 🚀 Future Enhancements

- Customer lifetime value prediction.
- Sales forecasting using machine learning.
- Customer churn prediction.
- Product recommendation systems.
- Deployment of an interactive analytics application.

## 👩‍💻 Author

**Supriya Siddalingappa Bulla**

Computer Science and Engineering Student

GitHub: https://github.com/supriyabulla

---

⭐ If you find this project interesting, feel free to explore the repository and share your feedback.