"""
Tugas 13 - Contoh Aplikasi "Sesudah" Audit Twelve-Factor App (FINAL)
Fokus: Factor III (Config) - Tidak ada hardcoded secret & path portabel.
"""

import os
import requests

def ambil_env_wajib(nama):
    nilai = os.environ.get(nama)
    if not nilai:
        raise RuntimeError(f"CRITICAL: Environment variable '{nama}' belum diset. Aplikasi dihentikan.")
    return nilai

DATABASE_URL = ambil_env_wajib("DATABASE_URL")
PAYMENT_API_KEY = ambil_env_wajib("PAYMENT_API_KEY")

PAYMENT_GATEWAY_URL = os.environ.get(
    "PAYMENT_GATEWAY_URL",
    "https://api.paymentgateway.example.com/v1/notify",
)

LOG_PATH = os.environ.get("LOG_PATH", "stdout").strip().lower()


def kirim_notifikasi_pembayaran(user_id, jumlah):
    """Kirim notifikasi ke payment gateway eksternal."""
    response = requests.post(
        PAYMENT_GATEWAY_URL,
        headers={"Authorization": f"Bearer {PAYMENT_API_KEY}"},
        json={"user_id": user_id, "jumlah": jumlah},
        timeout=5
    )
    return response.status_code


def catat_log(pesan):
    if LOG_PATH == "stdout":
        print(f"[LOG] {pesan}")
    else:
        with open(LOG_PATH, "a", encoding="utf-8") as f:
            f.write(f"[LOG] {pesan}\n")


if __name__ == "__main__":
    print("--- Aplikasi FoodGo Dimulai ---")
    print(f"✅ Terhubung ke database di: {DATABASE_URL[:25]}... (URL disembunyikan)")
    
    catat_log("Aplikasi berhasil diinisialisasi.")
    
    mode_log = "STDOUT (Layar)" if LOG_PATH == "stdout" else f"FILE RELATIF ({LOG_PATH})"
    print(f"✅ Logging berjalan dengan mode: {mode_log}")