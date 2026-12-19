# Business Insights & Recommendations

**Project:** E-Commerce Sales & Customer Intelligence
**Data:** UCI Online Retail — 1 Dec 2010 to 9 Dec 2011, UK-based online gift retailer
**Currency:** GBP (£)

Every number below comes from the notebooks in `notebooks/` and the tables in `reports/`. The SQL in `sql/analysis_queries.sql` reproduces the same results.

---

## 1. Headline performance

| KPI | Value |
| --- | --- |
| Total revenue | **£9.97M** |
| Orders | 19,720 |
| Average order value | £505.54 |
| Known customers | 4,333 |
| Distinct products | 3,802 |
| Countries | 38 |
| Revenue from guest checkouts (no CustomerID) | 15.2% |
| Cancelled value as % of revenue | 6.2% |

An average order of about £500 is very high for a gift shop. Combined with the customer spread (see section 4), it suggests a large share of customers are **trade or wholesale buyers**, not individual shoppers.

## 2. Seasonality: the business is a Q4 business

- Revenue was fairly flat at roughly £0.5M–£0.74M a month from January to August 2011.
- **September–November 2011 produced 41% of all January–November revenue.**
- November was the peak at **£1.45M**, about 2.2× the January–August monthly average (~£0.65M).
- December 2011 looks like a collapse (−69%), but the data stops on 9 December, so it is a partial month and should not be read as a decline.
- Only one year is available, so this is one observed seasonal cycle, not a proven pattern.

**Recommendations**
1. Plan stock and warehouse capacity around a September–November surge. Order Christmas lines (the "Paper Chain Kit 50's Christmas" is a top-10 product) well before September.
2. Run retention and reactivation campaigns in **January–August**, when demand is flat and there is spare capacity.

## 3. Products: a concentrated catalogue

- **833 products (21.9% of the catalogue) generate 80% of revenue.**
- Top products by revenue: Regency Cakestand 3 Tier (£172.8k), White Hanging Heart T-Light Holder (£106.4k), Party Bunting (£99.4k), Jumbo Bag Red Retrospot (£93.0k), Rabbit Night Light (£66.9k).
- Revenue and volume rankings differ. The World War 2 Gliders sold 54,903 units but earned only £13.8k, and Pack of 72 Retrospot Cake Cases sold 36,372 units for £21.2k; the cakestand earns the most from only 13,735 units.

**Recommendations**
1. Protect availability of the top ~800 products; stock-outs there cost the most.
2. Review the long tail (about 3,000 products producing the last 20% of revenue) for range reduction or bundling.
3. Promote higher-priced items such as the cakestand and picnic basket, where each sale carries more revenue.

## 4. Customers: loyalty and concentration

- **34.8% of customers bought only once**; 65.2% came back.
- Repeat customers generate **£7.9M of £8.5M** known-customer revenue (about £2,800 each vs £365 for one-time buyers).
- **The top 10% of customers (434 people) generate 60.3% of known-customer revenue.**
- The median customer places 2 orders; the most active placed 203.
- Customers who do reorder do so on average every **~40 days**.

**Recommendations**
1. The second order is the key milestone. Send a targeted follow-up (offer or reminder) to first-time buyers roughly 30 days after their first order.
2. Treat the top decile as key accounts: dedicated contact, volume pricing, early access to new ranges. Losing a handful of them would visibly move revenue.

## 5. Countries: UK dependence, small but valuable export base

- The UK is **84.8%** of revenue (£8.45M from 3,915 customers).
- Largest export markets: Netherlands £284k, EIRE £266k, Germany £205k, France £184k, Australia £138k.
- Some exports are driven by very few buyers: **the Netherlands has 9 customers (average order £3,053), EIRE only 3, Australia 9.** These look like a few large trade accounts rather than broad market demand.
- Germany (94 customers) and France (87) are broader and more stable export bases.

**Recommendations**
1. Do not treat Netherlands/EIRE/Australia as "growth markets" yet: one lost account would erase them. Build relationships with those accounts and look for additional buyers.
2. Germany and France are the best candidates for localized marketing and shipping offers, because their revenue is spread across many customers.

## 6. When customers buy

- Thursday is the strongest day (about £2.12M); Tuesday is next (£2.00M). Sunday is the weakest (£0.80M).
- **There are no Saturday transactions in the data.**
- Orders cluster between 10:00 and 15:00 and peak at **12:00**. Very little happens before 08:00 or after 18:00.
- This pattern supports a trade-buyer profile (working hours, weekdays).

**Recommendations**
1. Send promotional emails Tuesday to Thursday mornings so they arrive before the midday ordering peak.
2. Staff order picking and customer support for weekday daytime; plan the heaviest dispatch capacity for Thursdays.

## 7. Customer segments (RFM)

4,333 known customers were scored on Recency, Frequency and Monetary value.

| Segment | Customers | Customer share | Revenue share | Avg days since last order | Avg orders | Avg spend |
| --- | --- | --- | --- | --- | --- | --- |
| Champions | 1,116 | 25.8% | **68.0%** | 13 | 10.0 | £5,151 |
| Loyal Customers | 519 | 12.0% | 11.0% | 50 | 4.4 | £1,788 |
| Can't Lose Them | 289 | 6.7% | 5.8% | 135 | 4.8 | £1,710 |
| Hibernating | 1,076 | 24.8% | 5.3% | 218 | 1.1 | £417 |
| At Risk | 368 | 8.5% | 3.7% | 163 | 2.3 | £841 |
| Potential Loyalists | 308 | 7.1% | 2.8% | 17 | 2.3 | £772 |
| Promising | 348 | 8.0% | 1.9% | 53 | 1.1 | £466 |
| New Customers | 309 | 7.1% | 1.5% | 19 | 1.2 | £420 |

**Key reading:** a quarter of customers (Champions) bring two-thirds of revenue, while a quarter (Hibernating) bring about 5%.

**Recommended action per segment**

| Segment | Action | Why |
| --- | --- | --- |
| Champions | Reward and retain: early access, account manager for the top accounts, referral incentives | They carry 68% of revenue; protecting them has the biggest payoff |
| Loyal Customers | Cross-sell, loyalty tier, reminders as recency approaches 60+ days | Strong base that is beginning to cool |
| **Can't Lose Them** | **Personal win-back outreach (call or tailored offer)** | 289 customers who used to order ~5 times and now average 135 days of silence, with £494k of past revenue. Best return per contact. The SQL file includes a ready-made win-back list. |
| At Risk | Reactivation email series with a time-limited offer | Slipping, but only 2.3 orders on average; cheaper tactics are enough |
| Potential Loyalists | Nudge a third and fourth order | One more purchase moves them toward Champions |
| New Customers | Onboarding and second-order offer | Converts first-timers into repeat buyers (see section 4) |
| Promising | Light reminders | Mid-recency, low frequency |
| Hibernating | Low-cost, automated reminders only; do not spend heavily | 1,076 customers worth ~£417 each |

## 8. Data-quality findings that affect the numbers

These shaped the cleaning rules in `notebooks/02_data_cleaning.ipynb` (full log: `reports/phase2_cleaning_log.csv`).

1. **Sales reversed within an hour were removed from revenue.** Two orders alone (80,995 units of "Paper Craft, Little Birdie" worth £168k, and 74,215 units of a storage jar worth £77k) were cancelled within minutes. Left in, they would have inflated revenue by about 2.8% (£279k across 429 line pairs) and made a paper-craft kit the #2 product.
2. **Stock-code capitalisation** split some products in two (for example `85123A` and `85123a`). 112 codes were merged.
3. **Non-product lines** (postage, manual adjustments, bank charges, Amazon fees) were set aside so they do not appear as products.
4. **15.2% of revenue has no CustomerID.** It is included in revenue, product and country analysis, but cannot be part of customer or RFM analysis.
5. **5,268 exact duplicate lines** were removed.

## 9. Limitations

- **One year of data**, with December 2011 incomplete. Seasonality and growth cannot be confirmed from a single cycle.
- **Gross revenue.** Figures are sales before returns. Returns (cancellations) are about 6.2% of revenue and are analysed separately.
- **No cost or margin data.** "Top products" means highest revenue, not highest profit.
- **Possible trade customers.** Order values suggest wholesale buyers; consumer-oriented tactics (like discounts to individuals) may not suit them.
- **RFM scores are relative** (quintiles within this customer base), and the Frequency score uses rank tie-breaking because many customers have identical order counts.

## 10. Priority actions

1. **Win back the "Can't Lose Them" group** with personal outreach — highest value per contact.
2. **Protect the Champions and top-decile accounts** — 68% of customer revenue.
3. **Build stock and capacity for September–November** and use January–August for retention campaigns.
4. **Convert first-time buyers to second orders** within ~30 days.
5. **Reduce reliance on a handful of export accounts** by growing broader markets (Germany, France).
