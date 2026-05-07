# Local Load Testing - Quick Reference

## ✅ Option C: Full Stack (Recommended for Testing LiteLLM)

**Running on ARM64 (Apple Silicon) with Docker:**

```bash
# Terminal 1: Fake Provider (Docker)
docker run -d -p 9000:8000 --name fake-provider fake-provider:latest

# Terminal 2: LiteLLM Proxy (test what you want to measure)
cd /Users/3t4/projects/AmSC/repos/LiteLLM/litellm
source venv/bin/activate
litellm --config litellm_config.yaml --port 4000

# Terminal 3: Load Test (hits LiteLLM, not fake provider directly)
cd /Users/3t4/projects/AmSC/repos/LiteLLM/Automated_Perf_Tests
source venv/bin/activate
LOCUST_API_KEY="test-nexus-key" python3 -m locust \
  -f simple_test.py --headless \
  --host="http://127.0.0.1:4000" \
  --users=5 --spawn-rate=2 --run-time=30s
```

**Note:** Config file `litellm_config.yaml` is in `litellm/` directory. See `LITELLM_CORRECT_USAGE.md` for details.

**This tests:**
- ✓ LiteLLM proxy performance (the actual thing you care about)
- ✓ Against realistic fake provider (not dummy)
- ✓ ARM64/Apple Silicon compatible
- ✓ Full end-to-end: Load test → LiteLLM → Fake provider → response

See `OPTION_C_SETUP.md` for full details.

---

## What's Set Up

- ✓ Mock LLM Backend on `http://127.0.0.1:8001` (responds in 10-15ms)
- ✓ Locust load testing framework installed
- ✓ Python virtual environment ready

## Quick Commands

### Start Here (Run a 20-second test)
```bash
cd /Users/3t4/projects/AmSC/repos/LiteLLM/Automated_Perf_Tests
source venv/bin/activate

# Terminal 1: Start mock backend (one-time)
python3 mock_backend.py &

# Terminal 2: Run test
LOCUST_API_KEY="test-key" python3 -m locust \
  -f simple_test.py --headless \
  --host="http://127.0.0.1:8001" \
  --users=2 --spawn-rate=1 --run-time=20s
```

### Interactive Web UI (Recommended)
```bash
source venv/bin/activate
python3 mock_backend.py &  # if not running

python3 -m locust -f simple_test.py --host="http://127.0.0.1:8001"
# Open: http://127.0.0.1:8089
```

### Different Load Levels
```bash
# Light: 1 user, 5 seconds
python3 -m locust -f simple_test.py --headless --host="http://127.0.0.1:8001" \
  --users=1 --spawn-rate=1 --run-time=5s

# Medium: 5 users, 30 seconds
python3 -m locust -f simple_test.py --headless --host="http://127.0.0.1:8001" \
  --users=5 --spawn-rate=2 --run-time=30s

# Heavy: 20 users, 60 seconds
python3 -m locust -f simple_test.py --headless --host="http://127.0.0.1:8001" \
  --users=20 --spawn-rate=5 --run-time=60s
```

## Example Results

```
52 total requests in 20 seconds
✓ 0 failures (0.00%)
✓ Average: 13ms
✓ p50: 13ms, p95: 14ms, p99: 15ms
✓ Throughput: 2.66 req/s
```

## Key Metrics Explained

| Metric | Meaning |
|--------|---------|
| **Avg** | Mean response time |
| **p50** | 50% of requests are faster |
| **p95** | 95% of requests are faster |
| **p99** | 99% of requests are faster (tail latency) |
| **req/s** | Requests per second (throughput) |

## Cleanup

```bash
# Stop mock backend
pkill -f "python3 mock_backend.py"

# Verify it's gone
curl http://127.0.0.1:8001/health  # Should fail
```

## Files

- `simple_test.py` - Load test script (modify to test different endpoints)
- `mock_backend.py` - Mock LLM API server
- `LOCAL_TEST_SETUP.md` - Full guide with troubleshooting
- `LOAD_TESTING_GUIDE.md` - How to test real services
- `QUICK_START.sh` - Automated setup script

## Next Steps

1. **Try the interactive UI** - Better for understanding patterns
2. **Test with more users** - See how response times degrade under load
3. **Test a real LiteLLM proxy** - Change `--host` to your proxy URL
4. **Compare with Kong/Portkey** - See `LOAD_TESTING_GUIDE.md` for benchmarking

## Troubleshooting

```bash
# Port 8001 in use?
lsof -i :8001

# Is mock backend running?
curl http://127.0.0.1:8001/health

# Check backend logs
tail -f /tmp/mock_backend.log
```
