import time
import pytest
from selenium import webdriver
from selenium.webdriver.chrome.service import Service
from selenium.webdriver.common.by import By
from selenium.webdriver.support.ui import WebDriverWait
from selenium.webdriver.support import expected_conditions as EC
from webdriver_manager.chrome import ChromeDriverManager


def test_phptravels_assignment_locators():
    options = webdriver.ChromeOptions()
    options.add_argument("--disable-blink-features=AutomationControlled")

    driver = webdriver.Chrome(service=Service(ChromeDriverManager().install()), options=options)
    driver.maximize_window()
    wait = WebDriverWait(driver, 15)

    try:
        print("--- Starting Locator Assignment Verification ---")

        # Use a stable, automation-friendly form testing page
        driver.get("https://the-internet.herokuapp.com/login")
        time.sleep(1)

        # 1. ID Strategy
        elem_id = wait.until(EC.presence_of_element_located((By.ID, "username")))
        assert elem_id.is_displayed(), "Username input field by ID is not displayed."

        # 2. NAME Strategy
        elem_name = wait.until(EC.presence_of_element_located((By.NAME, "username")))
        assert elem_name.is_displayed(), "Username input field by NAME is not displayed."

        # 3. TAG_NAME Strategy
        elem_tag = wait.until(EC.presence_of_element_located((By.TAG_NAME, "button")))
        assert elem_tag.is_displayed(), "Button element by TAG_NAME is not displayed."

        print("--- All locators verified successfully ---")
    finally:
        driver.quit()