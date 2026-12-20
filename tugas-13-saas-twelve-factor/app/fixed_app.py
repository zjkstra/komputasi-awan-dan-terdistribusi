"""
Tugas 13 - Contoh Aplikasi "Sesudah" Audit Twelve-Factor App (Bagian Config)
"""

import os
import requests

LOG_PATH = "/Users/developer-a/foodgo/logs/app.log"


def ambil_env_wajib(nama):
    nilai = os.environ.get(nama)
    if not nilai:
        raise RuntimeError(f"Environment variable {nama} belum diset.")
    return nilai


DATABASE_URL = ambil_env_wajib("DATABASE_URL")
PAYMENT_API_KEY = ambil_env_wajib("PAYMENT_API_KEY")
PAYMENT_GATEWAY_URL = os.environ.get(
    "PAYMENT_GATEWAY_URL",
    "https://api.paymentgateway.example.com/v1/notify",
)


def kirim_notifikasi_pembayaran(user_id, jumlah):
    """Kirim notifikasi ke payment gateway eksternal."""
    response = requests.post(
        PAYMENT_GATEWAY_URL,
        headers={"Authorization": f"Bearer {PAYMENT_API_KEY}"},
        json={"user_id": user_id, "jumlah": jumlah},
    )
    return response.status_code


def catat_log(pesan):
    with open(LOG_PATH, "a") as f:
        f.write(pesan + "\n")


if __name__ == "__main__":
    print(f"Menghubungkan ke database: {DATABASE_URL}")
    catat_log("Aplikasi dimulai")
