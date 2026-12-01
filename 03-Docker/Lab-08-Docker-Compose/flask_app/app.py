from flask import Flask

app = Flask(__name__)


@app.route("/")
def home():
    return "Welcome to Senior Academy!"


@app.route("/about")
def about():
    return "This Flask app is running inside a Docker container."


if __name__ == "__main__":
    app.run(host="0.0.0.0", port=8000)
