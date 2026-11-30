from flask import Flask, jsonify
from redis import Redis
from redis.exceptions import RedisError

app = Flask(__name__)

redis_client = Redis(
    host="redis",
    port=6379,
    decode_responses=True,
    socket_connect_timeout=3,
    socket_timeout=3,
)


@app.get("/")
def home():
    try:
        visits = redis_client.incr("visits")
        return f"Welcome to Senior Academy! Total visits: {visits}\n"
    except RedisError:
        app.logger.exception("Redis is unavailable while incrementing visits")
        return "Counter service is temporarily unavailable.\n", 503


@app.post("/reset")
def reset():
    try:
        redis_client.set("visits", 0)
        return "Visits counter has been reset to 0.\n"
    except RedisError:
        app.logger.exception("Redis is unavailable while resetting visits")
        return "Counter service is temporarily unavailable.\n", 503


@app.get("/health")
def health():
    try:
        redis_client.ping()
        return jsonify(status="healthy", redis="reachable"), 200
    except RedisError:
        app.logger.exception("Redis health check failed")
        return jsonify(status="unhealthy", redis="unreachable"), 503


if __name__ == "__main__":
    app.run(host="0.0.0.0", port=8000)
