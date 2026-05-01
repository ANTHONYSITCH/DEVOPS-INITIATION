from flask import Flask

app = Flask(__name__)


@app.get("/")
def hello():
    return "Bonjour depuis Docker + Kubernetes + Terraform + Ansible!\n"


@app.get("/health")
def health():
    return {"status": "ok"}, 200


if __name__ == "__main__":
    app.run(host="0.0.0.0", port=8080)
