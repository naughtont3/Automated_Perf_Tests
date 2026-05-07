# Local Load Testing Setup

Successfully set up LiteLLM load testing on your laptop!

## What's Running

- **Mock LLM Backend** on `http://127.0.0.1:8001` - Simulates fast LLM responses (10-50ms latency)
- **Load Test Framework** - Locust-based testing ready to go

## Quick Start (One Command)

```bash
cd /Users/3t4/projects/AmSC/repos/LiteLLM/Automated_Perf_Tests
source venv/bin/activate

# Start mock backend
python3 mock_backend.py &

# Run a 20-second load test with 2 concurrent users
LOCUST_API_KEY="test-key" python3 -m locust \
  -f simple_test.py \
  --headless \
  --host="http://127.0.0.1:8001" \
  --users=2 \
  --spawn-rate=1 \
  --run-time=20s
```

## Test Results Explained

From the test above:

| Metric | Value | Meaning |
|--------|-------|---------|
| **Total Requests** | 52 | Successfully processed requests |
| **Failures** | 0 (0%) | All requests succeeded |
| **Avg Response Time** | 13 ms | Mean latency for /chat/completions |
| **p50 (Median)** | 13 ms | 50% of requests answered in 13ms or less |
| **p95** | 14 ms | 95% of requests answered in 14ms or less |
| **p99** | 15 ms | 99% of requests answered in 15ms or less |
| **Throughput** | 2.66 req/s | Requests per second (for 2 concurrent users) |

**Key Insight:** The mock backend adds ~10-15ms overhead, which is reasonable for testing the Locust framework itself.

## Different Test Configurations

### Light Load (5 seconds, 1 user)
```bash
python3 -m locust -f simple_test.py --headless --host="http://127.0.0.1:8001" \
  --users=1 --spawn-rate=1 --run-time=5s
```

### Medium Load (30 seconds, 5 users)
```bash
python3 -m locust -f simple_test.py --headless --host="http://127.0.0.1:8001" \
  --users=5 --spawn-rate=2 --run-time=30s
```

### Heavy Load (60 seconds, 20 users)
```bash
python3 -m locust -f simple_test.py --headless --host="http://127.0.0.1:8001" \
  --users=20 --spawn-rate=5 --run-time=60s
```

### Interactive Locust UI
```bash
python3 -m locust -f simple_test.py --host="http://127.0.0.1:8001"
```
Then open http://127.0.0.1:8089 in your browser.

## Environment Variables

For the simple test, configure:
```bash
export LOCUST_API_KEY="your-api-key"           # Required
export LOCUST_CHAT_HOST="http://127.0.0.1:8001" # Backend URL
```

## Next Steps: Test Against Real LiteLLM

To test against an actual LiteLLM proxy instead of the mock:

```bash
# 1. Start a real LiteLLM proxy (from another terminal)
cd /Users/3t4/projects/AmSC/repos/LiteLLM/litellm
litellm --model gpt-3.5-turbo --port 4000

# 2. Run load test against it
source venv/bin/activate
python3 -m locust \
  -f simple_test.py \
  --headless \
  --host="http://127.0.0.1:4000" \
  --users=5 \
  --spawn-rate=2 \
  --run-time=30s
```

## Files Created

- `mock_backend.py` - Fast mock LLM API (responds in 10-50ms)
- `simple_test.py` - Minimal Locust test script
- `test_runner.py` - Standalone test runner (alternative to Locust CLI)
- `run_local_test.sh` - Automated setup script

## Cleanup

Kill the mock backend:
```bash
pkill -f "python3 mock_backend.py"
```

## Troubleshooting

**Mock backend won't start:**
```bash
# Check if port 8001 is in use
lsof -i :8001
# Kill the process holding it
pkill -f mock_backend
```

**Can't import helpers:**
Make sure you're in the venv and in the Automated_Perf_Tests directory:
```bash
source venv/bin/activate
cd /Users/3t4/projects/AmSC/repos/LiteLLM/Automated_Perf_Tests
```

**Connection refused:**
Verify mock backend is running:
```bash
curl http://127.0.0.1:8001/health
# Should return: {"status":"ok"}
```

## References

- **Locust docs:** https://docs.locust.io/
- **LiteLLM benchmarks:** See LOAD_TESTING_GUIDE.md
- **Mock API:** `mock_backend.py` - FastAPI with chat/completions and embeddings endpoints
