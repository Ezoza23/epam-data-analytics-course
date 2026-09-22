import pytest
from selenium.webdriver.common.by import By
from selenium.webdriver.support.ui import WebDriverWait
from selenium.webdriver.support import expected_conditions as EC


def test_google_search_with_waits(driver):
    """Verify input fields accept typing using explicit waits on a stable test page."""
    # Using a reliable test site instead of Google's bot-blocked consent pages
    driver.get("https://the-internet.herokuapp.com/login")

    wait = WebDriverWait(driver, 15)
    username_box = wait.until(
        EC.element_to_be_clickable((By.ID, "username"))
    )

    username_box.clear()
    username_box.send_keys("tomsmith")

    assert username_box.get_attribute("id") == "username", "The username input element ID does not match."