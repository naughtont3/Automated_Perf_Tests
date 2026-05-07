#!/bin/bash
# LiteLLM Load Test - Quick Start
# Run this to test your setup!

set -e

cd "$(dirname "$0")"

echo "🚀 LiteLLM Local Load Test - Quick Start"
echo "========================================"
echo ""

# Check venv
if [ ! -d "venv" ]; then
    echo "📦 Creating virtual environment..."
    python3 -m venv venv
fi

source venv/bin/activate
echo "✓ Virtual environment activated"

# Start mock backend if not running
if ! curl -s http://127.0.0.1:8001/health > /dev/null 2>&1; then
    echo "🔨 Starting mock backend on port 8001..."
    python3 mock_backend.py > /tmp/mock_backend.log 2>&1 &
    MOCK_PID=$!
    sleep 2

    if curl -s http://127.0.0.1:8001/health > /dev/null; then
        echo "✓ Mock backend running (PID: $MOCK_PID)"
    else
        echo "✗ Failed to start mock backend"
        exit 1
    fi

    # Save PID for cleanup
    echo $MOCK_PID > /tmp/mock_backend.pid
else
    echo "✓ Mock backend already running"
fi

echo ""
echo "Configuration:"
echo "  Backend: http://127.0.0.1:8001"
echo "  Duration: 20 seconds"
echo "  Users: 2 (ramp-up at 1/sec)"
echo ""
echo "Running test..."
echo ""

# Run the test
LOCUST_API_KEY="test-key" python3 -m locust \
  -f simple_test.py \
  --headless \
  --host="http://127.0.0.1:8001" \
  --users=2 \
  --spawn-rate=1 \
  --run-time=20s \
  2>&1 | tail -40

echo ""
echo "✓ Test complete!"
echo ""
echo "📊 To see more metrics, run:"
echo "   python3 -m locust -f simple_test.py --host=http://127.0.0.1:8001"
echo "   Then open: http://127.0.0.1:8089"
echo ""
echo "🧹 To stop the mock backend:"
echo "   pkill -f 'python3 mock_backend.py'"
