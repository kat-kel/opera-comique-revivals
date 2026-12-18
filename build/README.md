# build

Builds `opera_comique.duckdb` from the 2022 dissertation register with dbt (dbt-duckdb).

```sh
uv sync
cd dbt
../.venv/bin/dbt build   # seeds, models and tests
```

## Layers

| Layer | Schema | What it holds |
| --- | --- | --- |
| source | – | `data/raw/dissertation-2022.csv`, read in place by DuckDB. Never edited. |
| `staging/` | `staging` | `stg_register`: the CSV typed and renamed, one row per CSV row. |
| `intermediate/` | `intermediate` | `int_works`, `int_performances`: the register deduplicated, one grain each. |
| `marts/` | `public` | The tables in the README's ER diagram. This is what the site reads. |
| `seeds/` | `seeds` | Hand-curated inputs only: `contributors` (names, with the people they belong to). |

Everything about the data comes from the CSV, except what is hand-curated in a seed. If the
register itself is wrong, fix it in a seed with a note saying why, never by editing the CSV.
To load a new export, replace the CSV and re-run `dbt build`; the tests fail if its
works or performances stop being consistent.
