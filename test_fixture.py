import time
import pytest


@pytest.fixture(scope="session", autouse=True)
def track_suite_time():
  """Tracks the time of the whole suite execution (invoked once)."""
  start_time = time.time()
  print("\n--- Suite Execution Started ---")
  yield
  end_time = time.time()
  print(
      f"\n--- Suite Execution Completed in {end_time - start_time:.4f} seconds"
      " ---"
  )


@pytest.fixture()
def track_test_time():
  """Tracks the time of the individual test execution."""
  start_time = time.time()
  yield
  end_time = time.time()
  print(f" -> Test execution time: {end_time - start_time:.4f} seconds")


def add_numbers(a, b):
  return a + b


# Uses track_test_time fixture
def test_add_two_positive_numbers(track_test_time):
  a, b = 3, 5
  result = add_numbers(a, b)
  time.sleep(2)
  assert result == 8


# Uses track_test_time fixture
def test_add_two_negative_numbers(track_test_time):
  a, b = -3, -5
  result = add_numbers(a, b)
  time.sleep(3)
  assert result == -8


# Does NOT use track_test_time fixture (as it's the last test)
def test_add_negative_and_positive_numbers():
  a, b = -3, 5
  result = add_numbers(a, b)
  time.sleep(10)
  assert result == 2