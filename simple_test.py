#!/usr/bin/env python3
"""
Simple standalone load test using Locust directly.
"""

import os
import uuid
from locust import HttpUser, task, between

# Configuration
os.environ.setdefault("LOCUST_API_KEY", "test-key")

class ChatTestUser(HttpUser):
    wait_time = between(0.5, 1)

    def on_start(self):
        api_key = os.environ.get("LOCUST_API_KEY", "test-key")
        self.client.headers.update({"X-Nexus-Key": api_key})

    @task
    def chat_completion(self):
            #"model": "mock-model",
        payload = {
            "model": "nexus-ultra-v1",
            "messages": [{"role": "user", "content": f"Test message {uuid.uuid4()}"}],
        }
        self.client.post("/chat/completions", json=payload)

if __name__ == "__main__":
    print("Run with:")
    print('  locust -f simple_test.py --host=http://127.0.0.1:8001 --users=2 --spawn-rate=1 --run-time=20s --headless')
