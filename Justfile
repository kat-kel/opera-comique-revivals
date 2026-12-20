[working-directory: 'build/dbt']
build-db:
    uv run dbt build && cp ../opera_comique.duckdb ../../

[working-directory: 'build/dbt']
test-db:
    uv run dbt test