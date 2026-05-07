#!/bin/bash

# Local load test setup script
# This starts the mock backend and runs a simple load test

set -e

cd "$(dirname "$0")"

# Activate venv
if [ ! -d "venv" ]; then
    echo "Creating virtual environment..."
    python3 -m venv venv
fi

source venv/bin/activate

echo "✓ Virtual environment activated"

# Configure test environment
export LOCUST_API_KEY="test-key-12345"
export LOAD_TEST_BEARER_TOKEN="test-bearer-token-secret"
export LOCUST_CHAT_HOST="http://127.0.0.1:8001"
export LOCUST_RESPONSES_HOST="http://127.0.0.1:8001"
export LOCUST_EMBEDDINGS_HOST="http://127.0.0.1:8001"

# Duration and load
export LOCUST_CHAT_DURATION_SECONDS=30
export LOCUST_CHAT_USER_COUNT=5
export LOCUST_CHAT_SPAWN_RATE=2

echo ""
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
echo "LiteLLM Local Load Test Setup"
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
echo ""
echo "Configuration:"
echo "  Mock Backend: http://127.0.0.1:8001"
echo "  Load Test Orchestrator: http://127.0.0.1:8000"
echo "  Duration: 30 seconds"
echo "  Users: 5 (ramp-up at 2/sec)"
echo ""

# Start mock backend in background
echo "Starting mock backend on port 8001..."
python3 mock_backend.py &
MOCK_PID=$!

# Wait for mock backend to start
sleep 2

# Check if mock backend is running
if ! curl -s http://127.0.0.1:8001/health > /dev/null; then
    echo "✗ Failed to start mock backend"
    kill $MOCK_PID 2>/dev/null || true
    exit 1
fi

echo "✓ Mock backend started (PID: $MOCK_PID)"
echo ""

# Start load test orchestrator in background
echo "Starting load test orchestrator on port 8000..."
python3 -m uvicorn server:app --host 127.0.0.1 --port 8000 --log-level error &
ORCHESTRATOR_PID=$!

# Wait for orchestrator to start
sleep 2

echo "✓ Orchestrator started (PID: $ORCHESTRATOR_PID)"
echo ""

# Cleanup on exit
cleanup() {
    echo ""
    echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
    echo "Shutting down..."
    kill $ORCHESTRATOR_PID 2>/dev/null || true
    kill $MOCK_PID 2>/dev/null || true
    wait $ORCHESTRATOR_PID 2>/dev/null || true
    wait $MOCK_PID 2>/dev/null || true
    echo "✓ Cleanup complete"
}

trap cleanup EXIT

echo "Running load test: chat/completions for 30 seconds with 5 users"
echo ""

# Run the actual load test
curl -X POST http://127.0.0.1:8000/run-load-tests/chat \
  -H "Authorization: Bearer ${LOAD_TEST_BEARER_TOKEN}" \
  -H "Content-Type: application/json" \
  -d '{"duration_seconds": 30, "user_count": 5, "spawn_rate": 2}' | python3 -m json.tool

echo ""
echo "✓ Test complete!"
echo ""
echo "To run more tests, use:"
echo "  curl -X POST http://127.0.0.1:8000/run-load-tests/chat/light \\"
echo "    -H \"Authorization: Bearer ${LOAD_TEST_BEARER_TOKEN}\" \\"
echo "    -d '{}'"
