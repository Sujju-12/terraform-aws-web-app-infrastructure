from flask import Flask

app = Flask(__name__)


@app.get("/")
def hello():
    return "Hello from the Terraform provisioner learning lab!"


if __name__ == "__main__":
    # This is a learning example. Use a production WSGI server in real workloads.
    app.run(host="0.0.0.0", port=5000)
