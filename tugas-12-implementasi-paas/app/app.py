"""
Tugas 12 - Aplikasi Flask sederhana untuk dideploy ke platform PaaS.
"""

import os
import datetime
from flask import Flask, jsonify

app = Flask(__name__)

NAMA_KELOMPOK = "Kelompok X"


def waktu_server():
    # astimezone() menempelkan zona waktu mesin, jadi selisih jam antara
    # laptop (WIB, +07:00) dan server PaaS (biasanya UTC) terlihat jelas.
    return datetime.datetime.now().astimezone()


@app.route("/")
def index():
    sekarang = waktu_server()
    return f"""<!DOCTYPE html>
<html lang="id">
<head>
  <meta charset="utf-8">
  <title>{NAMA_KELOMPOK} - Tugas 12 PaaS</title>
</head>
<body style="font-family: sans-serif; max-width: 40rem; margin: 3rem auto;">
  <h1>{NAMA_KELOMPOK}</h1>
  <p>Tugas 12: Implementasi PaaS (FoodGo)</p>
  <p>Waktu server: <strong>{sekarang:%Y-%m-%d %H:%M:%S %Z (UTC%z)}</strong></p>
  <p>Cek status: <a href="/health">/health</a></p>
</body>
</html>
"""


@app.route("/health")
def health():
    return jsonify({"status": "ok", "timestamp": waktu_server().isoformat()})


if __name__ == "__main__":
    # Platform PaaS umumnya menyediakan PORT lewat environment variable.
    port = int(os.environ.get("PORT", 5000))
    app.run(host="0.0.0.0", port=port)
