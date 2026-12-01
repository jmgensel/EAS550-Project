# Analytical queries

I wrote three queries on top of the star schema. They're in [sql/analytical_queries.sql](../sql/analytical_queries.sql), in the order below, and they read only the dbt tables in `analytics_marts`, so `dbt build` has to run first.

The numbers here come from the Phase 1 sample: 10,000 orders and 11,192 item lines, September 2016 to May 2017. I dropped canceled and unavailable orders from Q1 and Q2 because they never turned into a sale. Every other status stays in, so the totals mean item value ordered, not money collected. I kept freight in its own column since it pays for shipping, not for the product.

## Q1. Monthly merchandise value by category

Which three categories bring in the most item value each month?

The first CTE groups item lines by month and category. For each group it sums `price` and `freight_value` and counts distinct orders. Then two window functions do the rest: a `sum` over the month gives each category's share, and `row_number` ranks them. I only show the top three, but the share is out of every category that month.

No single category owns the sample. From January 2017 on, the leader never holds more than 11.3% of a month, and the top spot moves between `moveis_decoracao`, `beleza_saude`, `informatica_acessorios` and `cama_mesa_banho`. The biggest month for one category is March 2017, when `informatica_acessorios` brought in BRL 28,145.60 (7.6%). April was close to a tie. `cama_mesa_banho` beat `esporte_lazer` by about 54 BRL.

Two things look odd but aren't bugs. September and December 2016 show huge shares because those months only have one or two orders. November 2016 has no row at all, since no order that month passes the status filter.

An order with items in two categories counts once in each, so don't add the `orders` column across categories to get a monthly total.

## Q2. Top sellers by state

Which three sellers have the highest item value in each seller state?

A CTE totals each seller, then window functions work out the seller's share of their state and give them a rank. I used `row_number` with a tie-break (more orders first, then `seller_id`) because some sellers in the same state really do have equal totals. Without that, the top three could change from one run to the next.

How concentrated a state is varies a lot. In ES one seller holds 86.3% of the state's item value. In RJ the leader has 44.9% from 184 orders. SP is the opposite, with the top seller at 6.0% of a much bigger pool. Value and volume don't always agree either. In MG, the number one seller has 24 orders and the number two has 103. A state with only one seller in the sample shows 100%, which says nothing about how good that seller is.

## Q3. On-time delivery by customer state

What share of delivered orders arrive on or before the estimated date?

This is the query where the grain matters most. The fact table has one row per item line, but lateness belongs to the whole order, so the CTE collapses lines to one row per order before anything gets counted. Otherwise a five-item order would count five times. Orders without a delivery date or an estimate are left out of the denominator.

I count a delivery on the estimated calendar day as on time. The estimate is stored as a date at midnight, so comparing raw timestamps would mark almost every same-day delivery late. The fact's `is_late` flag compares timestamps instead. It flags 485 orders where the date comparison gives 406. I left the dbt model unchanged for this phase, and Q3 does its own date comparison instead of using the flag.

Of 9,436 delivered orders, 406 were late, so 95.7% arrived on time. By state, DF (98.7%) and MG (98.3%) have high on-time rates. CE (87.2%) and AL (79.0%, 62 orders) trail, with average deliveries of 25 to 27 days against 10.7 in SP. AP looks worst at 75.0%, but that's 2 late orders out of 8, so I wouldn't read anything into it.

## Run the queries

Install `requirements.txt` and `dbt/requirements.txt`, then set the `DB_*` variables from the README for an empty local database. Load a fixture from the repository root:

```powershell
$env:FIXTURE_PATH = 'fixtures/small'
python src/load_fixture.py
```

From `dbt/`, run:

```text
dbt build --profiles-dir .
```

Then from the repository root, in PowerShell (it prompts for the database password):

```powershell
psql -X -v ON_ERROR_STOP=1 `
  -h $env:DB_HOST -p $env:DB_PORT `
  -U $env:DB_USER -d $env:DB_NAME `
  -f sql/analytical_queries.sql
```

Swap in `fixtures/large` for the bigger fixture. For the full sample, use the README's ingestion steps instead of the fixture loader. Each dataset needs its own database.

## What I checked, and the limits

- SQLFluff passes. All 10 models and 20 tests pass on both fixtures and on the full sample, and `dbt docs generate --profiles-dir .` works.
- All three queries run on every dataset. I checked the results against separate calculations on the raw Phase 1 tables. Q3's 9,436 and 406 match a count from raw `orders`, restricted to orders with item lines. I ran this locally on PostgreSQL 18.6 with dbt-core 1.12.7, dbt-postgres 1.10.2 and SQLFluff 4.5.0.
- Q1 and Q2 return a null share instead of failing if a month's or state's total item value is ever zero.
- Orders with no item lines aren't in the fact table, so they don't show up here.
- The sample is the earliest 10,000 orders and the last month is cut off partway, so these are patterns for late 2016 to mid 2017, not for Olist as a whole.
