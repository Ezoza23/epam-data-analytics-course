import time
from selenium import webdriver

def test_open_chrome():
    driver = webdriver.Chrome()
    try:
        driver.get("https://www.google.com")
        time.sleep(2)
        # Fix: Check current URL or title safely
        assert "google" in driver.current_url.lower(), "The browser did not navigate to Google successfully."
    finally:
        driver.quit()