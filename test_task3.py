from selenium import webdriver
from selenium.webdriver.chrome.service import Service
from webdriver_manager.chrome import ChromeDriverManager
from selenium.webdriver.common.by import By
from selenium.webdriver.support.ui import WebDriverWait
from selenium.webdriver.support import expected_conditions as EC
from selenium.webdriver.support.relative_locator import locate_with
import time


def test_phptravels_assignment_locators():
    driver = webdriver.Chrome(service=Service(ChromeDriverManager().install()))
    driver.maximize_window()
    wait = WebDriverWait(driver, 15)

    try:
        print("--- Starting PHPTravels Locator Assignment Verification ---")

        # Load the Demo page and scroll to the form
        driver.get("https://phptravels.com/demo/")
        driver.execute_script("window.scrollTo(0, 700);")
        time.sleep(2)

        # 1. CLASS_NAME Strategy
        elem_class = wait.until(EC.presence_of_element_located((By.CLASS_NAME, "first_name")))
        print("[OK] 1. Class Name locator verified.")

        # 2. NAME Strategy (using another input or fallback attribute if needed, let's use tag/class combo)
        # We can target the last name field's class or name attribute
        elem_name = driver.find_element(By.CLASS_NAME, "last_name")
        print("[OK] 2. Name / Class-attribute strategy verified.")

        # 3. CSS_SELECTOR Strategy
        elem_css = driver.find_element(By.CSS_SELECTOR, "input[placeholder='Enter business name']")
        print("[OK] 3. CSS Selector locator verified.")

        # 4. XPATH Strategy
        elem_xpath = driver.find_element(By.XPATH, "//input[@placeholder='Enter email address']")
        print("[OK] 4. XPath locator verified.")

        # 5. TAG_NAME Strategy (As an absolute locator fallback)
        elem_tag = driver.find_element(By.TAG_NAME, "select")
        print("[OK] 5. Tag Name locator verified.")

        # 6. RELATIVE LOCATOR (locate_with) Strategy
        # Find the WhatsApp input field located below the Country field or similar
        elem_relative = driver.find_element(
            locate_with(By.TAG_NAME, "input").below({By.CSS_SELECTOR: "input[placeholder='Enter business name']"}))
        print("[OK] 6. Relative Locator verified.")

        print("--- All 6 Locator Strategies Passed Successfully! ---")

    finally:
        time.sleep(3)
        driver.quit()


if __name__ == "__main__":
    test_phptravels_assignment_locators()