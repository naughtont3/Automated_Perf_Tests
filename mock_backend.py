"""
Simple mock LLM backend for local load testing.
Responds quickly to test the load testing framework itself.
"""

import asyncio
import time
from fastapi import FastAPI

app = FastAPI(title="Mock LLM Backend")

@app.post("/chat/completions")
async def chat_completions(request: dict):
    """Mock chat completions endpoint - responds with minimal latency."""
    # Simulate a very fast LLM (5-50ms)
    await asyncio.sleep(0.01)  # 10ms simulated LLM latency

    return {
        "id": "chatcmpl-test-12345",
        "object": "chat.completion",
        "created": int(time.time()),
        "model": request.get("model", "mock-gpt-3.5"),
        "choices": [
            {
                "index": 0,
                "message": {
                    "role": "assistant",
                    "content": "This is a mock response from the test backend."
                },
                "finish_reason": "stop"
            }
        ],
        "usage": {
            "prompt_tokens": 100,
            "completion_tokens": 50,
            "total_tokens": 150
        }
    }

@app.post("/v1/chat/completions")
async def v1_chat_completions(request: dict):
    """OpenAI-compatible endpoint."""
    return await chat_completions(request)

@app.post("/embeddings")
async def embeddings(request: dict):
    """Mock embeddings endpoint."""
    import asyncio
    await asyncio.sleep(0.005)  # 5ms simulated latency

    texts = request.get("input", ["test"])
    if isinstance(texts, str):
        texts = [texts]

    return {
        "object": "list",
        "data": [
            {"object": "embedding", "index": i, "embedding": [0.1] * 1536}
            for i in range(len(texts))
        ],
        "model": request.get("model", "mock-embedding"),
        "usage": {"prompt_tokens": 100, "total_tokens": 100}
    }

@app.get("/health")
async def health():
    """Health check endpoint."""
    return {"status": "ok"}

if __name__ == "__main__":
    import uvicorn
    import asyncio
    uvicorn.run(app, host="127.0.0.1", port=8001, log_level="info")
