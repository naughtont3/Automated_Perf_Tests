
DEFAULT_LITELLM_PORT=4000

all: help

help:
	-@echo "Targets:"
	-@echo ""
	-@echo "  make info"
	-@echo ""
	-@echo "   # Headless tests"
	-@echo "  make test"
	-@echo ""
	-@echo "  LITELLM_PORT=4567 make test"
	-@echo "  LITELLM_PORT=4567 make test-tiny"
	-@echo "  LITELLM_PORT=4567 make test-big"
	-@echo ""
	-@echo "  make test-web"
	-@echo "   # Browser start/run tests @ http://127.0.0.1:8089/"
	-@echo ""

info:
	-@echo "**********************************************************"
	-@echo ""
	-@echo "[Terminal 1]"
	-@echo " 1. Start fake-provider"
	-@echo "      cd  ~/repos/fake-provider/"
	-@echo "      make stop; make build && make start"
	-@echo ""
	-@echo "[Terminal 2]"
	-@echo " 2. Start LiteLLM Proxy"
	-@echo "      cd ~/repos/litellm/"
	-@echo "      source venv/bin/activate"
	-@echo "      cp ~/repos/fake-provider/litellm_config.yaml ."
	-@echo "      litellm --port $(DEFAULT_LITELLM_PORT) --config litellm_config.yaml"
	-@echo ""
	-@echo "[THIS TERMINAL]"
	-@echo " 3. Start Load Tester (hits LiteLLM, not fake provider directly)"
	-@echo "      cd ~/repos/Automated_Perf_Tests/"
	-@echo "      source venv/bin/activate"
	-@echo "      make test"
	-@echo ""
	-@echo "**********************************************************"
	-@echo "Different Load Levels:"
	-@echo ""
	-@echo " * Light: 1 user, 5 seconds (make test-tiny)"
	-@echo "      LITELLM_PORT=$(DEFAULT_LITELLM_PORT) LOCUST_API_KEY=\"test-nexus-key\" python3 -m locust \ "
	-@echo "         -f simple_test.py --headless \ "
	-@echo "         --host=\"http://127.0.0.1:\$\LITELLM_PORT\" \ "
	-@echo "         --users=1 --spawn-rate=1 --run-time=5s"
	-@echo ""
	-@echo " * Medium: 5 users, 30 seconds (make test)"
	-@echo "    ... python3 -m locust ... --users=5 --spawn-rate=2 --run-time=30s"
	-@echo ""
	-@echo " * Heavy: 20 users, 60 seconds (make test-big)"
	-@echo "    ... python3 -m locust ... --users=20 --spawn-rate=5 --run-time=60s"
	-@echo ""
	-@echo "**********************************************************"
	-@echo "  Metric     Meaning "
	-@echo " --------   ----------------------"
	-@echo "   Avg      Mean response time"
	-@echo "  p50       50% of requests are faster"
	-@echo "  p95       95% of requests are faster"
	-@echo "  p99       99% of requests are faster (tail latency)"
	-@echo "  req/s     Requests per second (throughput)"
	-@echo ""
	-@echo "**********************************************************"
	-@echo "  **Note:** Copy of LiteLLM config file ('litellm_config.yaml') is in 'fake-provider/' directory."
	-@echo "  **NOTE:** See 'make help' in fake-provider dir for sanity test targets."
	-@echo ""

test:
	-@TEST_PORT=$${LITELLM_PORT:-$(DEFAULT_LITELLM_PORT)}; \
	echo "TEST_PORT=$$TEST_PORT" ; \
	LOCUST_API_KEY="test-nexus-key" python3 -m locust \
		-f simple_test.py --headless --csv=results \
		--host="http://127.0.0.1:$$TEST_PORT" \
		--users=5 --spawn-rate=2 --run-time=30s \
	&& (echo ; echo "SUCCESS") || (echo ; echo "ERROR")

test-tiny:
	-@TEST_PORT=$${LITELLM_PORT:-$(DEFAULT_LITELLM_PORT)}; \
	echo "TEST_PORT=$$TEST_PORT" ; \
	LOCUST_API_KEY="test-nexus-key" python3 -m locust \
		-f simple_test.py --headless \
		--host="http://127.0.0.1:$$TEST_PORT" \
		--users=1 --spawn-rate=1 --run-time=5s \
	&& (echo ; echo "SUCCESS") || (echo ; echo "ERROR")

test-big:
	-@TEST_PORT=$${LITELLM_PORT:-$(DEFAULT_LITELLM_PORT)}; \
	echo "TEST_PORT=$$TEST_PORT" ; \
	LOCUST_API_KEY="test-nexus-key" python3 -m locust \
		-f simple_test.py --headless --csv=results \
		--host="http://127.0.0.1:$$TEST_PORT" \
		--users=20 --spawn-rate=5 --run-time=60s \
	&& (echo ; echo "SUCCESS") || (echo ; echo "ERROR")

# Remove headless option
test-web:
	-@TEST_PORT=$${LITELLM_PORT:-$(DEFAULT_LITELLM_PORT)}; \
	echo "TEST_PORT=$$TEST_PORT" ; \
	LOCUST_API_KEY="test-nexus-key" python3 -m locust \
		-f simple_test.py --csv=results \
		--host="http://127.0.0.1:$$TEST_PORT" \
		--users=5 --spawn-rate=2 --run-time=30s \
	&& (echo ; echo "SUCCESS") || (echo ; echo "ERROR")

