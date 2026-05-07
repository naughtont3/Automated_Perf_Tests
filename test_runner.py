#!/usr/bin/env python3
"""
Simple standalone load test runner using Locust directly.
"""

import os
import sys
from pathlib import Path

# Add load_tests to path
sys.path.insert(0, str(Path(__file__).parent / "load_tests"))
sys.path.insert(0, str(Path(__file__).parent))

# Configure test environment
os.environ.setdefault("LOCUST_API_KEY", "test-key-12345")
os.environ.setdefault("LOCUST_CHAT_HOST", "http://127.0.0.1:8001")
os.environ.setdefault("LOCUST_RESPONSES_HOST", "http://127.0.0.1:8001")
os.environ.setdefault("LOCUST_EMBEDDINGS_HOST", "http://127.0.0.1:8001")
os.environ.setdefault("LOCUST_CHAT_DURATION_SECONDS", "15")
os.environ.setdefault("LOCUST_CHAT_USER_COUNT", "3")
os.environ.setdefault("LOCUST_CHAT_SPAWN_RATE", "1.0")

# Import and run the load test
from helpers.load_test_helper import run_chat_test, TestOverride

if __name__ == "__main__":
    print("\n" + "="*60)
    print("LiteLLM Load Test Runner")
    print("="*60 + "\n")

    print("Configuration:")
    print(f"  Backend: {os.getenv('LOCUST_CHAT_HOST')}")
    print(f"  Duration: {os.getenv('LOCUST_CHAT_DURATION_SECONDS')}s")
    print(f"  Users: {os.getenv('LOCUST_CHAT_USER_COUNT')}")
    print(f"  Ramp-up: {os.getenv('LOCUST_CHAT_SPAWN_RATE')}/sec")
    print()

    override = TestOverride()
    result = run_chat_test(override)

    print("\n" + "="*60)
    print("Test Results")
    print("="*60 + "\n")
    print(result)
