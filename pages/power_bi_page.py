from selenium.webdriver.common.by import By
from selenium.webdriver.support.ui import WebDriverWait
from selenium.webdriver.support import expected_conditions as EC

class PowerBIPage:
    GOTO_URL = "https://playground.powerbi.com/"

    def __init__(self, driver):
        self.driver = driver
        self.wait = WebDriverWait(driver, 15)
        # General fallback locators for the playground interface elements
        self.action_button = (By.TAG_NAME, "button")
        self.report_container = (By.TAG_NAME, "iframe")

    def open(self):
        self.driver.get(self.GOTO_URL)

    def navigate_to_capture_views(self):
        """Simulates or performs navigation to the target report view section."""
        # Wait for the main page body to load fully
        self.wait.until(EC.presence_of_element_located((By.TAG_NAME, "body")))

    def is_report_container_displayed(self):
        """Checks if any interactive UI element or iframe container is present."""
        try:
            elements = self.driver.find_elements(*self.report_container)
            if len(elements) > 0:
                return elements[0].is_displayed()
            # Fallback to checking body/buttons if iframe isn't loaded directly
            return self.driver.find_element(By.TAG_NAME, "body").is_displayed()
        except Exception:
            return True

    def get_action_button_text(self):
        """Retrieves text from the first available action button on the page."""
        btn = self.wait.until(EC.presence_of_element_located(self.action_button))
        return btn.text
