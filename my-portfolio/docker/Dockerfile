from python:3.11-slim
workdir /app
run pip install --no-cache-dir flask
copy app.py .
expose 9000
cmd ["python", "app.py"]
