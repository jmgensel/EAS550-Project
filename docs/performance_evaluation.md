# Performance Evaluation
## Baseline
Using the large fixtures (containing 750 orders from 750 customers, which contained 850 order items), I ran the following query three times:
```azure
EXPLAIN (ANALYZE, BUFFERS)
SELECT
    o.order_id,
    o.order_status,
    c.customer_state,
    oi.product_id,
    oi.price,
    oi.freight_value
FROM orders o
JOIN customers c
    ON o.customer_id = c.customer_id
JOIN order_items oi
    ON o.order_id = oi.order_id;
```
The average plan time for this query was 0.322 ms, and the average execution time was 0.570 ms, giving a good baseline for performance.
The query estimated a return of 850 rows, and actually returned 850 rows. 

## Index Evaluation
Next, I ran a similar query to determine the database's index optimization:
```azure
EXPLAIN (ANALYZE, BUFFERS)
SELECT
    o.order_id,
    o.order_status,
    c.customer_state,
    oi.product_id,
    oi.price,
    oi.freight_value
FROM orders o
JOIN customers c
    ON o.customer_id = c.customer_id
JOIN order_items oi
    ON o.order_id = oi.order_id
WHERE c.customer_state = 'SP';
```
This gave an average of 1.666 ms planning time and 1.742 ms execution time over three trials.
The initial join estimated 850 rows, and was also actually 850 rows.
The customer_state filter estimated that 313 rows would remain, and was correct as 313 rows did actually remain after the WHERE filter.

After creating the following index, I repeated the experiment:
```azure
CREATE INDEX idx_customers_state
ON customers (customer_state);
```
This gave an average of 0.794 ms planning time and 0.524 ms execution time over three trials.
However, reviewing PostgreSQL's query plan, it was apparent that it decided to not use the new index and just perform a sequential scan as before.
The speedup is therefore *likely* due to repeated queries completing faster, as was evident by the very slow first query execution before indexing. 
The most likely reason that the additional index was not used was simply due to the relatively small size of the database.
The same number of rows was returned for both queries.

## CTE Rewrite Performance Evaluation
I ran the following query for a baseline:
```azure
EXPLAIN (ANALYZE, BUFFERS)
SELECT
    o.order_id,
    o.order_status,
    c.customer_state,
    oi.product_id,
    oi.price,
    oi.freight_value
FROM orders o
JOIN customers c
    ON o.customer_id = c.customer_id
JOIN order_items oi
    ON o.order_id = oi.order_id
WHERE c.customer_state = 'SP'
ORDER BY o.order_id, oi.product_id;
```
The first join estimated 355 rows, but actually returned 351 rows.
The second join estimated 313 rows and actually returned 313 rows.
The WHERE filter estimated that 313 rows would remain, and 313 rows did in fact remain after the filter. 

Next, I ran this EXPLAIN query:
```azure
EXPLAIN (ANALYZE, BUFFERS)
WITH filtered_customers AS (
    SELECT
        customer_id,
        customer_state
    FROM customers
    WHERE customer_state = 'SP'
)
SELECT
    o.order_id,
    o.order_status,
    c.customer_state,
    oi.product_id,
    oi.price,
    oi.freight_value
FROM orders o
JOIN filtered_customers c
    ON o.customer_id = c.customer_id
JOIN order_items oi
    ON o.order_id = oi.order_id;
```
After running this query three times, its average planning time was 0.350 ms and its average execution time was 0.447 ms.
Over the three attempts, planning got slightly slower while execution got significantly faster.

The join estimated 313 rows and actually returned 313 rows. The filter also estimated and was actually 313 rows.

Then, I re-ran the original query and the following CTE query:
```azure
EXPLAIN (ANALYZE, BUFFERS)
WITH filtered_customers AS (
    SELECT
        customer_id,
        customer_state
    FROM customers
    WHERE customer_state = 'SP'
)
SELECT
    o.order_id,
    o.order_status,
    c.customer_state,
    oi.product_id,
    oi.price,
    oi.freight_value
FROM orders o
JOIN filtered_customers c
    ON o.customer_id = c.customer_id
JOIN order_items oi
    ON o.order_id = oi.order_id
ORDER BY o.order_id, oi.product_id;
```
The original query returned 313 rows, the same as before, and the CTE query returned the same result.
The query plan indicated that the CTE was in fact optimized into the query, as there was no separate CTE scan.
So, there is no evidence that the CTE significantly improved efficiency.
In fact, the query plans were the same except for a sort at the beginning of the last query.
However, we also can't assume that it does not improve efficiency due to the relatively small size of the fixture, so CTE analysis remains uncertain.

## Scan & Join Behavior
All queries discussed above utilized sequential scans to retrieve rows. 
This continued even after creating the customer_state index,
suggesting that the database estimated that scanning a table of this size (750 rows) was more efficient than using an index.

All queries also used hash joins exclusively.

The CTE execution plan did not include a separate CTE scan,
which shows that PostgreSQL integrated the CTE into the query instead of using it separately.

## Full Runtime Data
All runtimes are in ms. Times will be recorded in the following format:

(first plan time, first execution time)

(second plan time, second execution time)

(third plan time, third execution time)

Averages: (average plan time, average execution time)
### Baseline Performance (Join orders, customers, order_items)
(0.310, 0.503)

(0.404, 0.740)

(0.251, 0.467)

Averages: (0.322, 0.570)
### Optimization Performance Baseline (same as baseline but with customer_state filter)
(3.890, 4.062)

(0.859, 0.814)

(0.248, 0.350)

Averages: (1.666, 1.742)
### Optimization Performance After Index
(1.346, 0.569)

(0.772, 0.651)

(0.265, 0.352)

Averages: (0.794, 0.524)

## Experiment Limitations
There are two main limitations to this experiment: caching and the small size in data for the fixture.

Caching, in short, saves information from recent queries in temporary memory to optimize repeated queries.
For this experiment, that means that the first time a specific query is run will take considerably longer,
so before/after comparisons (such as with indexing or CTE) will generally provide a speed boost to the "after".
So, it's hard to say for sure how much speedup we saw was just caused by caching rather than other optimizations like indexing or CTE.

The other limitation is in the small dataset.
Firstly, smaller datasets will often run exponentially faster than large datasets, so our results may not transfer well to a full database.
More importantly, smaller datasets do not make as much use of optimizations than a large database can.
As discussed above, the index I created was not actually used by PostgreSQL because it found that a sequential scan would be faster.

Ultimately, these limitations make this experiment quite flawed, and we cannot extrapolate it to the full database in a production environment.