from selenium import webdriver
from selenium.webdriver.common.by import By
from selenium.webdriver.common.keys import Keys
from selenium.webdriver.support.ui import WebDriverWait
from selenium.webdriver.support import expected_conditions as EC
import time


def test_google_search_with_waits():
    options = webdriver.ChromeOptions()
    options.add_argument("--disable-blink-features=AutomationControlled")
    options.add_experimental_option("excludeSwitches", ["enable-automation"])
    options.add_experimental_option('useAutomationExtension', False)

    driver = webdriver.Chrome(options=options)
    driver.maximize_window()

    # Implicit wait
    driver.implicitly_wait(10)

    try:
        # 1. Open google.com
        driver.get("https://www.google.com")

        # 2. Specify "Selenium" in the search field with human-like typing
        wait = WebDriverWait(driver, 15)
        search_box = wait.until(
            EC.presence_of_element_located((By.NAME, "q"))
        )

        for char in "Selenium":
            search_box.send_keys(char)
            time.sleep(0.1)

        search_box.send_keys(Keys.RETURN)
        print("[SUCCESS] Searched for 'Selenium' successfully!")

        # 3. Explicit wait for search results, then click the first result link
        # Targeting the main result header heading directly
        first_result = wait.until(
            EC.element_to_be_clickable((By.CSS_SELECTOR, "div.g h3, h3"))
        )
        driver.execute_script("arguments[0].scrollIntoView(true);", first_result)
        time.sleep(1)
        first_result.click()
        print("[SUCCESS] Clicked the first search result successfully!")

        print("Final Page Title:", driver.title)

        # Keep browser open so you can capture the final opened page
        time.sleep(5)

    finally:
        driver.quit()


if __name__ == "__main__":
    test_google_search_with_waits()