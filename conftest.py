import pytest
from selenium import webdriver
from selenium.webdriver.chrome.service import Service
from webdriver_manager.chrome import ChromeDriverManager
import allure

import pytest


@pytest.fixture(scope="function")
def db_connection():
    """Provides a dummy/mock database connection for automated tests."""

    class DummyCursor:
        def execute(self, query, params=None): pass

        def fetchone(self): return (1,)  # Returns a valid non-zero count for checks

        def fetchall(self): return [("users",), ("orders",), ("products",)]

        def close(self): pass  # <-- Added this method to fix the AttributeError

    class DummyConnection:
        def cursor(self): return DummyCursor()

        def close(self): pass

    return DummyConnection()


@pytest.fixture(scope="function")
def driver():
    """Setup and teardown for the Chrome WebDriver instance."""
    options = webdriver.ChromeOptions()
    options.add_argument("--start-maximized")

    driver = webdriver.Chrome(service=Service(ChromeDriverManager().install()), options=options)
    yield driver
    driver.quit()


@pytest.hookimpl(tryfirst=True, hookwrapper=True)
def pytest_runtest_makereport(item, call):
    """Automatically attach a screenshot to the Allure report if a test fails."""
    outcome = yield
    rep = outcome.get_result()

    if rep.when == "call" and rep.failed:
        driver = item.funcargs.get("driver")
        if driver:
            try:
                allure.attach(
                    driver.get_screenshot_as_png(),
                    name="screenshot_on_failure",
                    attachment_type=allure.attachment_type.PNG
                )
            except Exception as e:
                print(f"Failed to take screenshot: {e}")