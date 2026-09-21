from selenium import webdriver
from selenium.webdriver.firefox.service import Service as FirefoxService
import time


def test_open_browsers():
    # 1. Chrome: Automatic approach using Selenium Manager
    print("Opening Chrome...")
    chrome_driver = webdriver.Chrome()
    try:
        chrome_driver.get("https://www.google.com")
        print("Chrome Page Title:", chrome_driver.title)
        time.sleep(3)  # Pause to see the window
        assert "Google" in chrome_driver.title
    finally:
        chrome_driver.quit()

    # 2. Firefox: Manual approach (using hardcoded path to geckodriver)
    print("Opening Firefox (Manual Approach)...")

    # Update this path to where your geckodriver.exe is located
    gecko_path = r"C:\Users\Hp\Desktop\geckodriver.exe"

    firefox_service = FirefoxService(executable_path=gecko_path)
    firefox_driver = webdriver.Firefox(service=firefox_service)

    try:
        firefox_driver.get("https://www.google.com")
        print("Firefox Page Title:", firefox_driver.title)
        time.sleep(3)  # Pause to see the window
        assert "Google" in firefox_driver.title
    finally:
        firefox_driver.quit()


if __name__ == "__main__":
    test_open_browsers()