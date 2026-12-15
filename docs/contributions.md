# Contributions

## Hanu Varma Pinamaraju (`captaincereal`)

### Phase 1

Matt and I split the ingestion work. I worked on `config.py`, `subset.py`, `validate.py` and `verify.py`, updated the SQL and wrote setup notes. The replay loads the same sample twice so we can check that the counts and totals stay the same. See [PR #1](https://github.com/jmgensel/EAS550-Project/pull/1).

### Phase 2

I set up the dbt sources and staging views in [PR #4](https://github.com/jmgensel/EAS550-Project/pull/4). I also worked on the fact and dimension models, tests and star schema. I used one row per order item so we could group item prices by month or category. My analytical queries and write-up are in [PR #11](https://github.com/jmgensel/EAS550-Project/pull/11).

### Phase 3

I built the Streamlit dashboard, both charts and the customer state filter. I added caching and tests for things like empty results and query errors. One order can include items from multiple categories, so I used the monthly distinct order counts for the total. See [PR #14](https://github.com/jmgensel/EAS550-Project/pull/14).

I deployed the app on Render. The first deploy showed as live but the charts wouldn't load. I added Psycopg 3 to `requirements.txt` in [PR #15](https://github.com/jmgensel/EAS550-Project/pull/15) and checked the dashboard after redeploying.

I also updated the local setup steps in [PR #16](https://github.com/jmgensel/EAS550-Project/pull/16). The local replay loaded 10,000 orders and 11,192 item lines twice. All 30 dbt steps passed. I used cached packages for that check, so I didn't verify a fresh download of every pinned dependency.

## Matt Gensel (`jmgensel`)
### Phase 1
This phase did not have a clean assignment of work, we both picked up each other's slack and filled in where necessary.

I started by creating the codebase skeleton, including the dataset, a first draft of the schema, and ingest.py.

After Hanu's contributions, I verified his work and updated the documentation.

### Phase 2
My assigned work was isolated PostgreSQL for CI, GitHub Actions, SQL linting, fixtures, passing and failing CI examples, and EXPLAIN comparisons.

I authored and implemented CI into the github repo workflow. Then, I handled SQL linting and wrote scripts to generate valid fixtures for testing.

After testing, I wrote documentation on the performance analysis, and later finalized documentation in accordance with Hanu's contributions for this phase.

### Phase 3
My Phase 3 responsibilities are the PostgreSQL connection, parameterized queries, restricted app role, TLS, and database integration checks.

I authored queries.py, handled Neon integration and its read-only role for the dashboard, finalized requirements and managed the Neon database in its entirety.

Also to note, although not a particularly large responsibility, I handled the live visuals and audio equalization for the team video we recorded together 
(although the contents of the video itself was a joint effort).

## Integration

Matt connected the dashboard queries to Neon. I deployed the Streamlit app on Render and checked the state filter. We recorded the demo together. The [live dashboard](https://olist-sales-explorer.onrender.com/) uses a larger dataset than the 10,000-order local replay.

The agreed Phase 2 responsibilities are in [PHASE_2.md](PHASE_2.md).
