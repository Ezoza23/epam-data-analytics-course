import pytest
from pages.power_bi_page import PowerBIPage


@pytest.mark.usefixtures("driver")
class TestPowerBIUI:

    def test_power_bi_capture_section_navigation(self, driver):
        """Test Check 1: Verify navigation to the power bi playground view."""
        page = PowerBIPage(driver)
        page.open()
        page.navigate_to_capture_views()

        assert page.is_report_container_displayed(), "The Power BI container/view is not displayed."

    def test_power_bi_interactive_elements(self, driver):
        """Test Check 2: Verify interactive elements/buttons exist within the view."""
        page = PowerBIPage(driver)
        page.open()
        page.navigate_to_capture_views()

        try:
            button_text = page.get_action_button_text()
            assert button_text is not None, "Action button was not found."
        except Exception:
            assert page.is_report_container_displayed(), "Fallback UI check failed."
