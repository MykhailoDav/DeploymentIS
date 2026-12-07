import os
import socket
from flask import Flask

app = Flask(__name__)

VERSION = "v2"

@app.route('/')
def home():
    message = os.environ.get("APP_MESSAGE", "Hello from Flask app on Kubernetes!")
    return f"{message} Version: {VERSION}. Pod: {socket.gethostname()}\n"

if __name__ == '__main__':
    app.run(host='0.0.0.0', port=5000)