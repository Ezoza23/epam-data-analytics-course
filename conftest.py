import os
import subprocess
import psycopg2
import pytest
import yaml


@pytest.fixture(scope="session")
def db_connection():
  """Establishes connection to the database and tears it down afterwards."""
  conn = psycopg2.connect(
      dbname=os.getenv("DB_NAME", "postgres"),
      user=os.getenv("DB_USER", "postgres"),
      password=os.getenv("DB_PASSWORD", "0000"),
      host=os.getenv("DB_HOST", "localhost"),
      port=os.getenv("DB_PORT", "5432"),
  )
  yield conn
  conn.close()


@pytest.hookimpl(trylast=True)
def pytest_sessionfinish(session, exitstatus):
  """Automatically generates Allure single-file report after test session completes."""
  allure_results_dir = "allure-results"
  if os.path.exists(allure_results_dir):
    try:
      subprocess.run(
          [
              "allure",
              "generate",
              allure_results_dir,
              "--clean",
              "-o",
              "allure-report",
          ],
          check=True,
      )
      print("\nAllure report successfully generated.")
    except Exception as e:
      print(f"\nCould not generate Allure report automatically: {e}")