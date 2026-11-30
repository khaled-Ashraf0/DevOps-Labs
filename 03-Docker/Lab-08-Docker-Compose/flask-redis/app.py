from flask import Flask
import redis

app = Flask(__name__)
r = redis.Redis(host='redis', port=6379, decode_responses=True)

@app.route('/')
def home():
    visits = r.incr('visits')
    return f'Welcome to Senior Academy! Total visits: {visits}'

@app.route('/reset')
def reset():
    r.set('visits', 0)
    return 'Visits counter has been reset to 0'

if __name__ == '__main__':
    app.run(host='0.0.0.0', port=8000)
