import pytest
import yaml

# Load cases from the config file
with open("config.yaml", "r") as f:
  config = yaml.safe_load(f)

cases = config["addition_cases"]
param_ids = [c["id"] for c in cases]
param_values = [(c["a"], c["b"], c["expected"]) for c in cases]


def add_numbers(a, b):
  if not isinstance(a, (int, float)) or not isinstance(b, (int, float)):
    raise TypeError("Inputs must be numbers")
  return a + b


@pytest.mark.smoke
@pytest.mark.parametrize("a, b, expected", param_values, ids=param_ids)
def test_add_numbers(a, b, expected):
  assert add_numbers(a, b) == expected


@pytest.mark.critical
def test_add_invalid_types():
  with pytest.raises(TypeError):
    add_numbers(2, "3")