"""
Tugas 15 - Simulasi Sensor Smart City

Beberapa "sensor" (thread berbeda) mengirim data periodik ke RabbitMQ.
Pastikan `docker compose up -d` sudah jalan.
"""

import pika
import json
import random
import threading
import time
from datetime import datetime

QUEUE_NAME = "data_sensor"
RABBITMQ_HOST = "localhost"

SENSOR_LIST = [
    {"id": "sensor-lampu-01", "tipe": "lampu_jalan"},
    {"id": "sensor-udara-01", "tipe": "kualitas_udara"},
    {"id": "sensor-parkir-01", "tipe": "okupansi_parkir"},
]

_kunci_print = threading.Lock()


def log(teks: str):
    # Tiga thread mencetak hampir bersamaan; tanpa lock, baris log bisa saling menempel.
    with _kunci_print:
        print(f"{datetime.now():%H:%M:%S} {teks}")


def buat_channel(percobaan_maks: int = 10):
    # TODO 1: koneksi & channel ke RabbitMQ, queue dideklarasikan durable=True.
    # Tiap thread sensor memanggil fungsi ini sendiri, karena BlockingConnection
    # milik pika tidak aman dipakai bersama oleh beberapa thread.
    for percobaan in range(1, percobaan_maks + 1):
        try:
            connection = pika.BlockingConnection(pika.ConnectionParameters(host=RABBITMQ_HOST))
            channel = connection.channel()
            channel.queue_declare(queue=QUEUE_NAME, durable=True)
            # Publisher confirm: basic_publish baru selesai setelah broker
            # menerima pesan, jadi kegagalan kirim langsung ketahuan.
            channel.confirm_delivery()
            return connection, channel
        except pika.exceptions.AMQPConnectionError:
            # Tepat setelah `docker compose up -d`, RabbitMQ butuh beberapa detik
            # sebelum port 5672 siap. Tunggu sebentar, jangan langsung crash.
            log(f"RabbitMQ belum siap (percobaan {percobaan}/{percobaan_maks}), coba lagi dalam 3 detik...")
            time.sleep(3)
    raise RuntimeError("Gagal terhubung ke RabbitMQ. Sudah menjalankan `docker compose up -d`?")


def _batasi(nilai, minimum, maksimum):
    return max(minimum, min(maksimum, nilai))


def baca_nilai_sensor(tipe: str, nilai_sebelumnya=None):
    # TODO 2: nilai simulasi per tipe sensor. Udara dan parkir memakai
    # random walk (bergeser sedikit dari nilai sebelumnya) supaya datanya
    # berubah pelan seperti sensor sungguhan, bukan melompat acak tiap detik.
    if tipe == "lampu_jalan":
        # 1 = nyala, 0 = mati. Normalnya nyala pukul 18.00-06.00, dengan
        # peluang 5% kondisinya terbalik (lampu rusak atau sensor cahaya error).
        jam = datetime.now().hour
        harusnya_nyala = jam >= 18 or jam < 6
        nyala = harusnya_nyala if random.random() > 0.05 else not harusnya_nyala
        return 1 if nyala else 0

    if tipe == "kualitas_udara":
        # Indeks AQI, rentang 20-200.
        if nilai_sebelumnya is None:
            return round(random.uniform(40, 120), 1)
        return round(_batasi(nilai_sebelumnya + random.uniform(-8, 8), 20, 200), 1)

    if tipe == "okupansi_parkir":
        # Jumlah slot terisi dari total 50 slot.
        if nilai_sebelumnya is None:
            return random.randint(10, 40)
        return _batasi(nilai_sebelumnya + random.randint(-3, 3), 0, 50)

    raise ValueError(f"Tipe sensor tidak dikenal: {tipe}")


def kirim_pesan(channel, pesan: dict):
    # TODO 3: publish JSON ke QUEUE_NAME lewat default exchange.
    # delivery_mode=2 (persistent) membuat RabbitMQ menulis pesan ke disk,
    # sehingga pesan yang masih antre tidak hilang saat broker di-restart.
    channel.basic_publish(
        exchange="",
        routing_key=QUEUE_NAME,
        body=json.dumps(pesan),
        properties=pika.BasicProperties(
            delivery_mode=2,
            content_type="application/json",
        ),
    )


def jalankan_sensor(sensor: dict):
    connection, channel = buat_channel()
    nilai = None
    try:
        while True:
            nilai = baca_nilai_sensor(sensor["tipe"], nilai)
            pesan = {
                "sensor_id": sensor["id"],
                "tipe": sensor["tipe"],
                "nilai": nilai,
                "timestamp": time.time(),
            }
            try:
                kirim_pesan(channel, pesan)
            except pika.exceptions.AMQPError:
                # Koneksi putus (mis. RabbitMQ di-restart): sambung ulang lalu
                # kirim ulang pesan yang sama supaya pembacaan ini tidak hilang.
                log(f"[{sensor['id']}] koneksi ke RabbitMQ putus, menyambung ulang...")
                connection, channel = buat_channel()
                kirim_pesan(channel, pesan)
            log(f"[{sensor['id']}] terkirim -> {json.dumps(pesan)}")
            time.sleep(random.uniform(2, 5))
    finally:
        if connection.is_open:
            connection.close()


def main():
    threads = []
    for sensor in SENSOR_LIST:
        t = threading.Thread(target=jalankan_sensor, args=(sensor,), daemon=True)
        threads.append(t)
        t.start()

    log(f"{len(SENSOR_LIST)} sensor berjalan, kirim data ke queue '{QUEUE_NAME}'. Ctrl+C untuk berhenti.")
    try:
        while True:
            time.sleep(60)
    except KeyboardInterrupt:
        log("Sensor dihentikan (Ctrl+C).")


if __name__ == "__main__":
    main()
