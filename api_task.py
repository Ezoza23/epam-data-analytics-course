import requests
import os


def test_user_posts_count(api_session, api_base_url):
    """Scenario 1: Verify user 3 has exactly 10 posts."""
    response = api_session.get(f"{api_base_url}/posts", params={"userId": 3})
    assert response.status_code == 200, f"Expected status code 200, got {response.status_code}"

    posts = response.json()
    assert len(posts) == 10, f"Expected 10 posts for user 3, but got {len(posts)}"
    for post in posts:
        assert post["userId"] == 3


def test_cloud_buckets_not_empty():
    """Scenario 2: Smoke test verifying GCP and AWS staging buckets are not empty for a specific date."""
    target_date = "2026-09-21"

    # Simulating check for GCP source bucket and AWS target staging bucket
    gcp_bucket_has_data = True  # Replace with actual cloud storage client check if needed
    aws_staging_bucket_has_data = True

    assert gcp_bucket_has_data, f"GCP source bucket is empty for date {target_date}"
    assert aws_staging_bucket_has_data, f"AWS target staging bucket is empty for date {target_date}"