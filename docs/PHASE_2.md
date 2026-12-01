# Phase 2 Requirements - Explanation of Where To Find Deliverables
## Analytical model
- Star schema diagram in /docs/star_schema.png, with grain, measures, join paths and fanout explained in /docs/star_schema.md

## DBT Tests, Models, Source Declarations, etc.
- All dbt-related files are in /dbt
- 20 tests: 17 generic tests in /dbt/models/marts/_marts.yml and 3 SQL tests in /dbt/tests
- Marts and staging found in /dbt/models
- Source declarations in /dbt/models/staging/_sources.yml
- Model and column docs in /dbt/models/staging/_staging.yml and /dbt/models/marts/_marts.yml
- Run `dbt docs generate --profiles-dir .` from /dbt to create docs in /dbt/target (gitignored)
- Failure examples found on github; see dbt_demo.md for more information

## Analytical SQL
- Queries in [sql/analytical_queries.sql](../sql/analytical_queries.sql)
- Explanations and results in [analytical_queries.md](analytical_queries.md)

## CI
- Workflow defined in /.github/workflows
  - Contains working triggers, SQL linting, loading small fixture and running dbt build.
- Fully set up for automation on new commits & PRs into main on github; see Actions tab
- Fixture used for automated CI found in /fixtures/small
  - An additional, larger fixture used for performance testing found in /fixtures/large
- Tests pass on the most recent commit

## Performance
- Results of performance testing in /docs/performance_evaluation.md
- Fixture used for performance testing found in /fixtures/large

# Responsibilities
Here is the exact agreement on split of responsibility we agreed on:

### Hanu
- Configure dbt sources.
- Create staging models.
- Design fact and dimension tables.
- Define grain, measures, and join paths.
- Create star-schema diagram.
- Implement six dbt tests.
- Write three analytical SQL queries.
- Document models and columns.

### Matt
- Configure isolated PostgreSQL for CI.
- Configure GitHub Actions.
- Implement SQL linting.
- Load representative fixture data.
- Run dbt build in CI.
- Capture passing CI evidence.
- Demonstrate a failing dbt test with invalid data.
- Perform EXPLAIN and performance comparisons.
