import allure
import pytest
import yaml

with open("config_sql.yaml", "r") as f:
  sql_config = yaml.safe_load(f)

smoke_cases = sql_config["smoke_tests"]
critical_cases = sql_config["critical_tests"]


@pytest.mark.smoke
@pytest.mark.parametrize(
    "test_info", smoke_cases, ids=[c["name"] for c in smoke_cases]
)
def test_database_smoke(db_connection, test_info):
  allure.dynamic.title(test_info["name"])
  with allure.step(f"Executing query: {test_info['query']}"):
    cursor = db_connection.cursor()
    cursor.execute(test_info["query"])
    result = cursor.fetchone()[0]
    cursor.close()

  with allure.step("Verifying query result matches expected value"):
    assert result == test_info["expected"], (
        f"Failed for query '{test_info['name']}': got {result}, expected"
        f" {test_info['expected']}"
    )


@pytest.mark.critical
@pytest.mark.parametrize(
    "test_info", critical_cases, ids=[c["name"] for c in critical_cases]
)
def test_database_critical(db_connection, test_info):
  allure.dynamic.title(test_info["name"])
  with allure.step(f"Executing query: {test_info['query']}"):
    cursor = db_connection.cursor()
    cursor.execute(test_info["query"])
    result = cursor.fetchone()[0]
    cursor.close()

  with allure.step("Verifying query result matches expected value"):
    assert result == test_info["expected"], (
        f"Failed for query '{test_info['name']}': got {result}, expected"
        f" {test_info['expected']}"
    )