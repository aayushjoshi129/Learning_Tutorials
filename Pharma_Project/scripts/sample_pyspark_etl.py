#!/usr/bin/env python3
"""
Sample PySpark ETL runner for Pharma_Project.
This script demonstrates a minimal runnable pattern to read staging data, perform simple aggregation,
and write an aggregated parquet/Delta output. It is intentionally generic so you can adapt to your
environment (Hive, Delta Lake, S3, ADLS).

Usage (local):
  python scripts/sample_pyspark_etl.py --config configs/project_config.yml --job agg_hcp_call_activity

Requirements: pyspark, pyyaml
  pip install -r requirements.txt
"""
import argparse
import yaml
from pyspark.sql import SparkSession
from pyspark.sql.functions import col, to_date, avg, countDistinct, count


def load_config(path):
    with open(path, 'r', encoding='utf-8') as f:
        return yaml.safe_load(f)


def build_spark(app_name, master):
    return SparkSession.builder.appName(app_name).master(master).getOrCreate()


def etl_agg_hcp_call_activity(spark, cfg):
    """Example: read STG_VEEVA_CALLS (parquet or table), dedupe and aggregate by hcp/date."""
    staging_base = cfg['paths']['staging_base']
    # Replace with actual table reads in your environment (spark.table for Hive/Delta)
    input_path = f"{staging_base}/stg_veeva_calls"
    out_path = f"{cfg['paths']['aggregated_base']}/agg_hcp_call_activity"

    print(f"Reading input from {input_path}")
    try:
        df = spark.read.parquet(input_path)
    except Exception as err:
        print(f"Failed to read parquet data from {input_path}: {err}")
        print("Falling back to Hive/Metastore table STG_VEEVA_CALLS.")
        try:
            df = spark.table('STG_VEEVA_CALLS')
        except Exception as table_err:
            raise RuntimeError(
                'No parquet data found at the configured staging path and the fallback table STG_VEEVA_CALLS does not exist. '
                'Please create sample data under data/staging/stg_veeva_calls or register the table in your metastore.'
            ) from table_err

    # Basic cleanse and dedupe
    deduped = df.dropDuplicates(['source_id', 'call_id']).filter(col('status') == 'Completed')

    # Join to HCP master if available (example)
    try:
        hcp = spark.read.parquet(f"{staging_base}/stg_hcp_master")
    except Exception:
        hcp = spark.table('STG_HCP_MASTER')

    joined = deduped.join(hcp, on='hcp_id', how='left')
    transformed = joined.withColumn('call_date', to_date(col('call_date')))

    agg = transformed.groupBy('hcp_id', 'brand', 'call_date').agg(
        count('*').alias('total_calls'),
        countDistinct('rep_id').alias('unique_reps'),
        avg(col('call_duration_minutes')).alias('avg_call_duration')
    )

    print(f"Writing aggregated output to {out_path}")
    agg.repartition(1).write.mode('overwrite').parquet(out_path)
    print('ETL job completed: agg_hcp_call_activity')


def main():
    parser = argparse.ArgumentParser()
    parser.add_argument('--config', required=True, help='Path to project config YAML')
    parser.add_argument('--job', required=True, choices=['agg_hcp_call_activity'], help='Job to run')
    args = parser.parse_args()

    cfg = load_config(args.config)
    spark = build_spark(cfg['spark']['app_name'], cfg['spark']['master'])

    if args.job == 'agg_hcp_call_activity':
        etl_agg_hcp_call_activity(spark, cfg)

    spark.stop()


if __name__ == '__main__':
    main()
