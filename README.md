# Olist commerce analytics

This EAS 550 project loads Olist order data into PostgreSQL, builds analytical models with dbt, and presents monthly item value and product-category totals in Streamlit. Both dashboard charts use a customer-state filter.

[Open the live dashboard](https://olist-sales-explorer.onrender.com/) to try the state filter and compare both charts. No installation or database password is needed.

To run Streamlit on your computer against Neon, follow [Install](#install) and [Dashboard and tests](#dashboard-and-tests). To reproduce the data pipeline locally, follow [Install](#install) and [Build the database](#build-the-database). These are separate tasks.

## Rubric requirements
| Requirement             | Where To Find                                                                                      |
|:------------------------|:---------------------------------------------------------------------------------------------------|
| Application value...    | Found on dashboard; specific analytical questions listed towards bottom of README.                 |
| Database integration... | Proven by working dashboard and use of environment variables instead of hardcoded connection info. |
| Deployment...           | See section "Dashboard and Tests" for instructions to launch the dashboard.                        |
| Reproducibility         | The instructions you're about to read through this README!                                         |

## Data and design

The input is the [Brazilian E-Commerce Public Dataset by Olist](https://www.kaggle.com/datasets/olistbr/brazilian-ecommerce), published under [CC BY-NC-SA 4.0](https://creativecommons.org/licenses/by-nc-sa/4.0/). The five CSVs in `data/` are included for local reproduction. Their versions, row counts, and checksums are recorded in [the source manifest](docs/source_manifest.json), with [the local input check](evidence/source-checks.json) confirming this copy. Raw data stays excluded from new Git additions.

The local replay selects the earliest 10,000 orders by purchase time, with `order_id` breaking ties. It retains their item lines and referenced customers, products, and sellers. The source tables are in `public`. dbt builds `analytics_staging` views and `analytics_marts` tables.

- [Source ERD](docs/erd.md) and [relational design](docs/design_note.md)
- [Star schema](docs/star_schema.md) and [application architecture](docs/architecture.md)
- [Analytical queries and findings](docs/analytical_queries.md), [performance note](docs/performance_evaluation.md), and [Phase 2 evidence](docs/PHASE_2.md)
- [Dashboard behavior, checks, and deployment](docs/dashboard.md) and [query interface](docs/dashboard_contract.md)
- [Contributions](docs/contributions.md) and [disclosure](docs/AI_USAGE.md)

## Install

These Windows instructions use Git, Python 3.13.13 and PowerShell 7. The local database build also needs PostgreSQL with the command-line tools installed. Open PowerShell in a folder where you want a new copy of the project. If you already cloned it, start in the repository root (the folder containing `requirements.txt`) and skip the clone and cd commands. Stop at the first failed command and fix it before continuing.

```powershell
git clone https://github.com/jmgensel/EAS550-Project.git
cd EAS550-Project
```

Create a virtual environment and install the dependencies. Keep this terminal open for the remaining steps.

```powershell
python -m venv .venv
.\.venv\Scripts\python.exe -m pip install -r requirements.txt -r requirements-dev.txt
```

On macOS or Linux, use `.venv/bin/python` and `.venv/bin/dbt` in place of the Windows executable paths. `requirements-dev.txt` installs dbt and SQLFluff. `requirements.txt` supplies Psycopg 2 for fixtures and Psycopg 3 for the replay and dashboard.

## Build the database

### 1. Check PostgreSQL

Use a running local PostgreSQL server and a local account that can create databases. The examples use the default Windows administrator role `postgres` and port `5432`. Do not use the Neon reader here. The replay replaces the contents of all five source tables.

Run `psql --version` and `createdb --version`. If either command is missing, add the PostgreSQL tools to this terminal's PATH. Replace 18 with your installed version.

```powershell
$env:Path = "C:\Program Files\PostgreSQL\18\bin;$env:Path"
psql --version
createdb --version
```

### 2. Set the local connection

Use a clean checkout without a `.env` or `.env.local` file. The loader reads those files and a saved `DATABASE_URL` could override the local settings. Adjust the port and username below if needed. Enter the password you chose during PostgreSQL installation.

```powershell
$env:DATABASE_URL = '' # Use the DB_* settings below instead of an existing URL.
$env:DB_HOST = '127.0.0.1'
$env:DB_PORT = '5432'
$env:DB_NAME = 'olist_local'
$env:DB_USER = 'postgres'
$env:DB_SSLMODE = 'prefer'
$env:DB_PASSWORD = Read-Host 'Database password' -MaskInput
$env:PGPASSWORD = $env:DB_PASSWORD
pg_isready -h $env:DB_HOST -p $env:DB_PORT -U $env:DB_USER -d postgres
```

Expect `accepting connections`. This checks server availability. The next step checks your login and permission to create a database. If you see `no response`, check that the PostgreSQL service is running and the port matches your installation.

### 3. Create the database and tables once

```powershell
createdb -h $env:DB_HOST -p $env:DB_PORT -U $env:DB_USER $env:DB_NAME
```

If the database already exists, choose a new name by changing `$env:DB_NAME` and rerun `createdb`. If authentication fails, check the local username and password in step 2. Run the schema only on a new empty database.

```powershell
psql -X -v ON_ERROR_STOP=1 -h $env:DB_HOST -p $env:DB_PORT -U $env:DB_USER -d $env:DB_NAME -f sql/schema.sql
```

Expect five `CREATE TABLE` messages and `COMMIT`. If you see `relation already exists`, check that you selected an empty database.

### 4. Load and verify the CSVs

Check that `data/` contains all five Olist CSV files. Windows line endings can change file checksums relative to the source manifest. The replay compares the files on disk across two loads. Look for the report in `evidence/reproduced.json` with `"status": "passed"` and an empty `problems` list.

```powershell
.\.venv\Scripts\python.exe -m src.verify --replay --data-dir data --output evidence/reproduced.json
```

The replay loads the data twice and compares counts, keys, relationships, monetary totals, and row fingerprints. Each load refreshes the five tables in one transaction. Run it in a dedicated project database.

The saved [Phase 1 evidence](evidence/phase1.json) records 10,000 orders, 10,000 customer records, 11,192 item lines, 5,253 products, and 890 sellers. Item prices total BRL 1,420,857.13 and freight totals BRL 216,858.65. There are 153 orders without item lines. The sample runs from September 4, 2016 through May 17, 2017.

### 5. Build and test the models

Keep the same PowerShell session so dbt uses the local settings from step 2. Check for zero errors in the dbt build before generating documentation and running the analytical queries. The full sample should give 30 passing dbt steps. Look for `dbt/target/catalog.json` after documentation generation and result tables in the terminal after the SQL runs.

```powershell
.\.venv\Scripts\dbt.exe build --project-dir dbt --profiles-dir dbt
.\.venv\Scripts\dbt.exe docs generate --project-dir dbt --profiles-dir dbt
psql -X -v ON_ERROR_STOP=1 -h $env:DB_HOST -p $env:DB_PORT -U $env:DB_USER -d $env:DB_NAME -f sql/analytical_queries.sql
```

Close the terminal when you are done to clear the session’s database settings.

### Optional fixture run

To try the smaller sample, complete steps 1 and 2, then run the following commands in place of steps 3 and 4. The loader creates its own tables. Use a new database name for each run.

```powershell
$env:DB_NAME = 'olist_small'
createdb -h $env:DB_HOST -p $env:DB_PORT -U $env:DB_USER $env:DB_NAME
$env:FIXTURE_PATH = 'fixtures/small'
.\.venv\Scripts\python.exe src/load_fixture.py
```

After the fixture loader finishes, run step 5 against that fixture database. Close the terminal when finished to clear the session's database settings.

## Dashboard and tests

You can find the live dashboard at https://olist-sales-explorer.onrender.com/

To run the Streamlit interface locally against the deployed data, use the virtual environment from Install. Only `APP_DATABASE_URL` is needed for [the dashboard queries](app/queries.py). Ask a maintainer privately for a read-only Neon URL with `sslmode=require`. Do not use an owner URL or commit credentials.

In PowerShell 7, paste the URL alone at the masked prompt. Open the Local URL printed by Streamlit. Change **Customer state** from **All states** to **SP** and check that both charts update. Press Ctrl+C to stop the server.

```powershell
$env:APP_DATABASE_URL = Read-Host 'Read-only Neon URL' -MaskInput
.\.venv\Scripts\python.exe -m streamlit run app/streamlit_app.py
```

Run the interface tests separately:

```powershell
.\.venv\Scripts\python.exe -m unittest discover -s tests -v
```

The interface tests use controlled query results. They don't verify PostgreSQL or deployment. The [local review record](evidence/final-review.json) separately records a full ingestion replay, dbt builds on both fixtures and the full sample, SQL linting, and analytical SQL execution in isolated PostgreSQL. [The replay output](evidence/review-replay.json), [query results](evidence/analytical-results.json), and [raw performance plans](evidence/performance-review.json) retain the evidence.

Database CI loads a small fixture into isolated PostgreSQL and runs SQLFluff and dbt. Dashboard UI checks the interface. Both checks passed on the [v1.0.0 submission](https://github.com/jmgensel/EAS550-Project/tree/v1.0.0). See [Database CI](https://github.com/jmgensel/EAS550-Project/actions/runs/49642613852) and [Dashboard UI](https://github.com/jmgensel/EAS550-Project/actions/runs/49642613699).

## Interpreting the dashboard

Item value means the sum of item prices in BRL, excluding freight, canceled orders, and unavailable orders. Other statuses remain, so it isn't payment revenue or profit. An order can contain several categories. Its category order counts overlap, while its monthly count should appear once.

Orders without item lines don't enter the fact table. The sample is chronological, and the last month is incomplete. A higher monthly total doesn't establish growth across the full Olist business.

We used the dashboard to see how monthly item value varies by customer state and which product categories contribute the most in each state.

### What we saw on the hosted dashboard

The hosted database covers more orders than the local replay. The first visit may take a minute if Render needs to restart the app.

- Across all states we saw 98,199 orders with items worth R$13,494,400.74. Filtering by the customer's state to São Paulo (SP) gave 41,125 orders worth R$5,163,867.22, about 38% of the total item value.
- Health and beauty (`beleza_saude`) led across all states. In SP, bed, table and bath (`cama_mesa_banho`) came first. In Acre (AC), sports and leisure (`esporte_lazer`) came first, but AC only had 81 orders with items.

The Brightspace ZIP includes the overview, SP, AC and aggregate table screenshots in `screenshots/`. The [contributions](docs/contributions.md) cover our roles across all three phases.
