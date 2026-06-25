# Pharma_Project — Commercial Analytics Sandbox

This repository is a learning-oriented, end-to-end scaffold for pharmaceutical commercial data engineering and analytics. It provides staged SQL templates, aggregated and integrated mart templates, a sample PySpark ETL, configuration files, and documentation to help engineers learn domain patterns.

Project layout
- `sql/staging/` — STG_* SQL templates for raw source ingestion
- `sql/aggregated/` — AGG_* SQL templates for business-friendly aggregates
- `sql/integrated/` — INT_* SQL templates for integrated marts and model inputs
- `configs/project_config.yml` — project-level config (paths, weights, db placeholders)
- `scripts/sample_pyspark_etl.py` — runnable PySpark example demonstrating ETL pattern
- `docs/SQL_Implementations.md` — implementation notes and sample SQL/PySpark snippets
- `requirements.txt` — Python packages for local testing

Getting started (local)
1. Create a Python environment and install dependencies:

```bash
python -m venv .venv
.venv\Scripts\activate   # Windows
pip install -r requirements.txt
```

2. Prepare sample parquet data under the paths defined in `configs/project_config.yml`, e.g.:
- `./data/staging/stg_veeva_calls` (parquet files)
- `./data/staging/stg_hcp_master`

If you are on Windows, use relative paths in `configs/project_config.yml` as shown above. The sample script will first attempt to read parquet data from the configured staging path and will only fall back to a Hive/Metastore table if the files are not available.

3. Run the sample ETL job:

```bash
python scripts/sample_pyspark_etl.py --config configs/project_config.yml --job agg_hcp_call_activity
```

Next steps
- Fill `configs/project_config.yml` with environment-specific DB and path details.
- Replace parquet reads with `spark.table()` if using Hive/Metastore or Delta Lake.
- Implement CI to run smoke tests and SQL linting.

Notes
- This repository is a scaffold and learning aid. Adapt naming conventions and partitioning strategies to your platform (Hive, Snowflake, Databricks, BigQuery, etc.).
