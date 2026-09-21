import pytest
import requests
import psycopg2


@pytest.fixture(scope="session")
def api_base_url():
    """Fixture providing the base URL for the JSONPlaceholder API."""
    return "https://jsonplaceholder.typicode.com"


@pytest.fixture
def api_session(api_base_url):
    """Fixture providing an active requests session configured with the base URL."""
    session = requests.Session()
    session.mount(api_base_url, requests.adapters.HTTPAdapter())
    return session


@pytest.fixture(scope="function")
def db_connection():
    """Fixture providing a PostgreSQL database connection for tests."""
    connection = psycopg2.connect(
        dbname="postgres",
        user="postgres",
        password="0000",
        host="localhost",
        port="5432"
    )

    yield connection

    # Teardown: close connection after the test completes
    connection.close()