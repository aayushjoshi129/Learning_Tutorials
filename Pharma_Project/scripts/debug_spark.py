from pyspark.sql import SparkSession
import os
import traceback

print('JAVA_HOME:', os.environ.get('JAVA_HOME'))
print('PATH includes java:', any('java' in p.lower() for p in os.environ.get('PATH','').split(os.pathsep)))
try:
    import pyspark
    print('pyspark version:', pyspark.__version__)
except Exception as e:
    print('pyspark import failed:', e)
    traceback.print_exc()

try:
    spark = SparkSession.builder.master('local[*]').appName('debug_spark').getOrCreate()
    print('Spark session created; spark version:', spark.version)
    spark.stop()
except Exception as e:
    print('SparkSession failed:')
    traceback.print_exc()
