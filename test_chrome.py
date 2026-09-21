from selenium import webdriver
import time


def test_open_chrome():
    # Selenium Manager automatically handles the Chrome driver download and setup
    driver = webdriver.Chrome()
    try:
        driver.get("https://www.google.com")
        print("Chrome Page Title:", driver.title)

        # Keep the browser open for 5 seconds so you can see it
        time.sleep(5)

        assert "Google" in driver.title
    finally:
        driver.quit()


if __name__ == "__main__":
    test_open_chrome()