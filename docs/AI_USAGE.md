# AI Usage

## Matt Gensel

### Phase 1

- Used to set up Neon; prompts were given by the Neon website upon sign up.
- Used to check for mistakes and omissions in my written sql; prompt was something like pasting a relevant instruction from the Project writeup and saying "check that all requirements are met in verify.sql". I think there was one line it suggested adding where I forgot a join.

### Phase 2

- Used to decide the work split between me and Hanu. Prompt started with "how would you split the following work between two people:" and then held the phase two instructions.
- Used to help interpret Hanu's work for assistance in integrating my CI with his DBT.

  - This honestly didn't give me too much, after talking with it for a minute I realized how everything was organized and was able to complete the task on my own.
- Used to check for mistakes and omissions in my written sql; very similar to Phase 1.

### Phase 3

- No AI used.

## Hanu Varma Pinamaraju

### Phase 1 record

I used OpenAI Codex to help interpret the project requirements, develop the relational schema and ingestion workflow, and troubleshoot issues with loading the Olist dataset into PostgreSQL. I also used it to help develop checks for repeated ingestion and referential integrity.

The ingestion workflow selects the earliest 10,000 orders by purchase timestamp and retains the associated item lines and referenced customer, product, and seller records. The verification process compares row counts, relationships, monetary totals, and record fingerprints across repeated loads to check that rerunning the ingestion produces consistent results.

### Phase 2

I used ChatGPT and OpenAI Codex to assist with developing and reviewing parts of the dbt models, data quality tests, analytical SQL queries, and supporting documentation. I also used AI to help reason about table grain, join relationships, and aggregation behavior.

The analytical queries examine monthly product-category performance, seller performance, and delivery behavior. The dbt tests check the modeled data for issues including missing values, duplicate keys, invalid relationships, and inconsistencies between source and analytical records.

One consideration was preserving the item-level grain of the fact table when joining dimensions. The model tests and analytical query results were used to check that the transformations and aggregations behaved as intended.

### Phase 3

I used ChatGPT and OpenAI Codex to assist with developing the Streamlit dashboard, troubleshooting errors, preparing automated interface tests, reviewing my implementation against the Phase 3 requirements, and documenting the application. This included the monthly merchandise value line chart, product-category bar chart, customer-state filter, KPI calculations, caching, and Render configuration.

I also used ChatGPT and Codex to help with the video script, check the Render error, edit my contribution notes and organize the submission. The first deployment started but the charts failed. After adding Psycopg 3 and redeploying, I checked that the dashboard loaded and that changing the state changed the results. The local database replay and dbt checks ran with cached packages.

I developed the dashboard against a documented query interface so that the frontend and database components could be developed independently. Controlled query results were used to test the interface before database integration.

One issue I considered was how to calculate the total number of orders without double counting. An order can contain products from multiple categories, so adding category-level order counts could overstate the total. The dashboard uses monthly distinct-order counts instead and separately checks that the monthly and category merchandise totals agree.

The automated interface tests cover filter changes, cache reuse, empty results, invalid query output, and simulated database failures. All 15 interface tests passed during the December 13 review. These tests evaluate the dashboard's behavior using controlled query results.

Representative prompt summaries

* Help me design a repeatable ingestion process for a chronological subset of Olist orders while preserving the relationships between tables.
* Review the analytical models and SQL queries for potential problems with table grain, joins, and aggregation.
* Help me develop and test a Streamlit dashboard with two visualizations, a customer-state filter, and cached query results while keeping the database functions separate.

