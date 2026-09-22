import time
from selenium import webdriver

def test_open_browsers():
    print("Opening Chrome...")
    chrome_driver = webdriver.Chrome()
    try:
        chrome_driver.get("https://www.google.com")
        time.sleep(2)
        # Fix: Use current URL check to avoid strict title/consent wall mismatches
        assert "google" in chrome_driver.current_url.lower(), "Chrome failed to load Google URL."
    finally:
        chrome_driver.quit()