# Databricks notebook source
# MAGIC %md
# MAGIC ## Databricks Homework
# MAGIC Since in July 2025 Databricks Community Edition was deprecated and instead of creating separate cluster they are being provided in serverless mode it will be easier for you to work with data - since all the data and tables will be saving not only when cluster as active.
# MAGIC
# MAGIC So, no separate activities for cluser creating should be executed - it will be autoattached/started when you will execute any of the cells below.
# MAGIC
# MAGIC
# MAGIC Please, create table in the default schema using file Sales_December_2019.csv. On the left found Catalog => Add Data => Drop files to upload, or click to browse => Sales_December_2019.csv After file will be uploaded, just need to confirm that table should be uploaded.
# MAGIC
# MAGIC  Make sure that the first row is header selected => Create Table. Table will be created with name that you specified (sales_december_2019 by default) You will be able to change the table name later if needed.

# COMMAND ----------

# MAGIC %md
# MAGIC PySpark can process SQL queries as a text. In other words you don't need to switch cell language to SQL.
# MAGIC 1. Write data from table that you created into the dataframe using PySpark with SQL query. Show data in the dataframe

# COMMAND ----------

df = spark.read.format("csv").option("header", "true").option("inferSchema", "true").load("/Volumes/workspace/default/sales_data/Sales_December_2019.csv")
display(df)

# COMMAND ----------

# MAGIC %md
# MAGIC Any notebook can be parameterized using dbutils.widgets. Try to add one parameter "Product_name" and select data from dataframe filtered by value from this parameter. 
# MAGIC
# MAGIC 2. Select data where product = "product_name" from dataframe using PySpark

# COMMAND ----------

dbutils.widgets.text("Product_name", "Macbook Pro Laptop", "Product Name")
product_name = dbutils.widgets.get("Product_name")

filtered_df = df.filter(df["Product"] == product_name)
display(filtered_df)

# COMMAND ----------

# MAGIC %md
# MAGIC As well as in SQL, in PySpark you can use aggregate functions. Package pyspark.sql.functions contains all aggregated function from SQL. Try to perform simple aggregation with dataframe. Don't forget, that column types, which you want to calculate, shoud be numerical.  
# MAGIC 3. Calculate the sales for each product, including the number of products sold

# COMMAND ----------

import pyspark.sql.functions as F

# Assuming 'Price Each' and 'Quantity Ordered' need to be numeric for calculation
sales_agg_df = df.withColumn("Sales", df["Quantity Ordered"].cast("int") * df["Price Each"].cast("float")) \
                 .groupBy("Product") \
                 .agg(
                     F.sum("Quantity Ordered").cast("int").alias("Total_Quantity_Sold"),
                     F.sum("Sales").alias("Total_Sales")
                 )

display(sales_agg_df)

# COMMAND ----------

# MAGIC %md
# MAGIC In the PySpark you can perform dataframe profiling using one of two special commands or simple aggregated functions. Try to find special commands to complete this task or just use aggregated functions. Hint: please, сhange the column data types based on the data in them
# MAGIC
# MAGIC 4. Show data profiles output for the new dataframe of table sales_december_2019_csv: row count, min and max value for each column

# COMMAND ----------

import pyspark.sql.functions as F

# Cast columns to appropriate data types
profile_df = df.withColumn("Quantity Ordered", df["Quantity Ordered"].cast("int")) \
               .withColumn("Price Each", df["Price Each"].cast("float")) \
               .withColumn("Order ID", df["Order ID"].cast("int"))

# Row count
row_count = profile_df.count()
print(f"Row count: {row_count}")

# Min and Max for each column using a clean list comprehension
exprs = []
for c in profile_df.columns:
    exprs.append(F.min(c).alias(f"{c}_min"))
    exprs.append(F.max(c).alias(f"{c}_max"))

summary_df = profile_df.select(exprs)
display(summary_df)

# COMMAND ----------

# MAGIC %md
# MAGIC
# MAGIC 5. Add new column to the dataframe from previous task with any default value that you want

# COMMAND ----------

import pyspark.sql.functions as F

# Adding a new column 'Processing_Status' with a default value 'Completed'
new_col_df = profile_df.withColumn("Processing_Status", F.lit("Completed"))

display(new_col_df)

# COMMAND ----------

# MAGIC %md
# MAGIC Temporary views are processed by cluster and always dropped when the session ends (when the cluster turns off).
# MAGIC
# MAGIC 6. Create temporary view from task 4 dataframe using PySpark and perform any select using SQL

# COMMAND ----------

new_col_df.createOrReplaceTempView("sales_temp_view")

# COMMAND ----------

# MAGIC %sql
# MAGIC -- Run a select query using SQL
# MAGIC SELECT Product, COUNT(*) AS Total_Orders, SUM(CAST(`Quantity Ordered` AS INT)) AS Total_Quantity
# MAGIC FROM sales_temp_view
# MAGIC GROUP BY Product
# MAGIC ORDER BY Total_Quantity DESC;