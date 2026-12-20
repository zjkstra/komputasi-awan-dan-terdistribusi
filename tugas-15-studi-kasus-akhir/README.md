# Tugas 15 (Pekan 15) — Studi Kasus Akhir: Prototipe "Smart City"

**Materi terkait:** Integrasi Sistem Terdistribusi + Komputasi Awan (proyek akhir).

## Studi Kasus

Bangun prototipe sederhana sistem **Smart City**: banyak **sensor** (simulasi lampu jalan pintar, sensor kualitas udara, sensor parkir, dll.) mengirim data secara berkala, dan data tersebut harus **disimpan di penyimpanan mirip-cloud** agar bisa diakses dashboard kota nanti.

Ini proyek **integrasi**: kalian **wajib menggabungkan minimal satu konsep dari Bagian 1 (Tugas 1–7)** ke dalam infrastruktur ala-cloud (konsep dari Tugas 9–14), dalam satu repositori yang rapi.

## Arsitektur Default yang Disediakan

Skeleton di repo ini memakai kombinasi berikut (kalian **boleh menggantinya** dengan konsep lain dari Tugas 1-7, jelaskan alasannya di README jika berbeda dari default):

- **Message Queue (konsep Tugas 4)** — sensor mem-publish data ke RabbitMQ lokal (via Docker), bukan menulis langsung ke storage (supaya sensor tetap bisa "mengirim" walau storage sedang sibuk/restart — *asynchronous decoupling*).
- **MinIO (S3-compatible object storage, lokal via Docker)** sebagai simulasi **cloud storage** — MinIO adalah software open-source gratis yang menyediakan API yang sama seperti Amazon S3, tapi jalan 100% di laptop kalian, tanpa akun cloud apa pun.

```
[Sensor 1] --\
[Sensor 2] ---> [RabbitMQ (broker lokal)] --> [Processor] --> [MinIO (storage lokal, S3-compatible)]
[Sensor N] --/
```

### Konsep Alternatif yang Bisa Kalian Pilih (Ganti Message Queue)

Jika kelompok ingin mengintegrasikan konsep lain sebagai pengganti Message Queue, misalnya:
- **Bully Algorithm (Tugas 5)**: beberapa "gateway" sensor bersaing menjadi koordinator yang mengumpulkan data sebelum dikirim ke storage.
- **DHT/Chord (Tugas 6)**: memetakan `sensor_id` ke node gateway mana yang bertanggung jawab menampungnya.
- **Consistency (Tugas 7)**: dua region storage (mis. "Jakarta" dan "Bandung" MinIO) dengan strategi konsistensi tertentu.

Silakan pilih salah satu dan jelaskan kenapa di `README.md` — yang penting **ada satu konsep sistem terdistribusi yang benar-benar terlihat bekerja**, bukan cuma disebut di teks.

## Yang Disediakan di Skeleton

- `docker-compose.yml` — menjalankan RabbitMQ + MinIO lokal.
- `sensors/sensor_publisher.py` — skeleton simulasi beberapa sensor (thread berbeda) mengirim data periodik ke RabbitMQ.
- `processor/consumer_to_storage.py` — skeleton yang subscribe ke RabbitMQ dan menyimpan tiap data sensor sebagai object JSON ke bucket MinIO.

### Cara Menjalankan

```bash
docker compose up -d          # jalankan RabbitMQ + MinIO
python3 -m venv venv && source venv/bin/activate
pip install -r requirements.txt

python3 processor/consumer_to_storage.py    # terminal 1
python3 sensors/sensor_publisher.py         # terminal 2
```

Dashboard MinIO (lihat object yang tersimpan): `http://localhost:9001` (login default `minioadmin`/`minioadmin`).
Dashboard RabbitMQ: `http://localhost:15672` (login default `guest`/`guest`).

## Tugas Kelompok

1. Lengkapi semua `# TODO` di skeleton (atau ganti dengan implementasi konsep alternatif pilihan kalian).
2. Jalankan sistem end-to-end, buktikan data sensor benar-benar tersimpan di MinIO (screenshot dashboard MinIO menunjukkan object baru muncul, atau list via `mc`/API).
3. Simulasikan **satu skenario gangguan** (mis. matikan `consumer_to_storage.py` sementara sensor tetap mengirim, lalu nyalakan lagi — buktikan data tidak hilang karena tertampung di antrean RabbitMQ) — ini adalah pembuktian nyata konsep *asynchronous decoupling* yang dipelajari sejak Tugas 4.
4. Tulis laporan akhir di `README.md`: arsitektur final (diagram Mermaid), konsep sistem terdistribusi yang diintegrasikan dan kenapa, serta refleksi menyeluruh — apa yang paling sulit sepanjang semester, dan bagaimana 15 tugas ini saling terhubung membentuk pemahaman utuh.

## Struktur Submission

```
tugas-15-studi-kasus-akhir/
├── README.md              # Laporan akhir + diagram arsitektur final
├── JURNAL.md
├── docker-compose.yml
├── requirements.txt
├── sensors/
│   └── sensor_publisher.py
├── processor/
│   └── consumer_to_storage.py
└── bukti/                  # Screenshot dashboard MinIO/RabbitMQ, log skenario gangguan
```

## Rubrik Penilaian (Tugas 15)

| Komponen | Bobot | Kriteria |
|---|---|---|
| Sistem end-to-end berjalan | 30% | Data sensor benar-benar sampai dan tersimpan di storage |
| Integrasi konsep sistem terdistribusi (Tugas 1-7) | 25% | Konsep benar-benar terlihat bekerja (dibuktikan lewat skenario gangguan), bukan sekadar disebut |
| Kualitas arsitektur & laporan akhir | 25% | Diagram jelas, keputusan desain dijustifikasi |
| Refleksi & proses sepanjang semester | 10% | Menunjukkan pemahaman kumulatif, bukan cuma tugas ini saja |
| Proses & kontribusi kelompok | 10% | `JURNAL.md`, commit history konsisten sepanjang pengerjaan |

## Batasan Penggunaan AI (Level 2)

Kebijakan **Level 2 (AI Assisted Idea Generation & Structuring)** berlaku — lihat [`../RUBRIK-UMUM.md`](../RUBRIK-UMUM.md). Boleh bertanya ke AI opsi konsep sistem terdistribusi mana yang cocok diintegrasikan untuk brainstorming; **tidak boleh** meminta AI menuliskan isi `# TODO` di `sensor_publisher.py`/`consumer_to_storage.py` atau laporan akhir. Catat pemakaian AI di "Log Penggunaan AI" pada `JURNAL.md`.

- Karena ini proyek akhir, video demo di `bukti/` wajib lebih lengkap dari tugas lain: tunjukkan sistem berjalan end-to-end, lalu jalankan skenario gangguan (mis. matikan salah satu komponen) secara langsung dalam rekaman yang sama — bukan potongan klip terpisah yang bisa disunting untuk menyembunyikan kegagalan.

---

## Laporan akhir kelompok

### Anggota 1: infrastruktur Docker dan simulasi sensor

#### Infrastruktur Docker

`docker-compose.yml` menjalankan RabbitMQ 3.13 (dengan plugin management) dan MinIO. Ada empat perubahan dari skeleton.

1. Image `minio/minio` sudah tidak bisa di-pull. Docker Hub menjawab `pull access denied for minio/minio, repository does not exist`, dan `quay.io/minio/minio:latest` juga sudah tidak ada, karena MinIO berhenti merilis image community sejak akhir 2025. Kami menggantinya dengan `bitnamilegacy/minio:2025.5.24-debian-12-r5`, build MinIO dari Bitnami dengan versi yang dikunci supaya semua anggota memakai image yang sama. Port 9000/9001 dan login `minioadmin`/`minioadmin` tidak berubah, jadi `consumer_to_storage.py` tidak perlu disesuaikan. Image ini berjalan sebagai user non-root, sehingga volume data dipasang di `/bitnami/minio/data` dan baris `command:` dihapus.
2. RabbitMQ diberi `hostname: rabbitmq` dan volume `rabbitmq-data`. RabbitMQ menyimpan queue di folder yang dinamai sesuai nama node (`rabbit@<hostname>`). Kalau container dibuat ulang tanpa hostname tetap, nama node berubah dan queue durable beserta isinya tidak terbaca lagi.
3. Kedua layanan punya healthcheck. Setelah `docker compose up -d`, tunggu sampai `docker compose ps` menampilkan `(healthy)` sebelum menjalankan sensor atau processor. Di laptop kami statusnya sudah healthy dalam waktu kurang dari 10 detik.
4. Baris `version: "3.8"` dihapus. Docker Compose v2 mengabaikan atribut itu dan hanya menampilkan peringatan.

#### Desain multi-thread sensor

`sensor_publisher.py` menjalankan setiap entri di `SENSOR_LIST` pada thread sendiri. Thread utama hanya menunggu. Thread sensor dibuat dengan `daemon=True`, jadi semuanya ikut berhenti ketika Ctrl+C ditekan.

Setiap thread membuka koneksi dan channel RabbitMQ sendiri lewat `buat_channel()`. `BlockingConnection` milik pika tidak thread-safe, dan satu koneksi yang dipakai bersama tiga thread bisa mengirim frame AMQP yang tercampur. Dashboard RabbitMQ memperlihatkan hasilnya: 3 connections dan 3 channels untuk 3 sensor.

Jeda antar-pembacaan diacak 2 sampai 5 detik di tiap thread, sehingga pesan dari ketiga sensor datang berselang-seling seperti perangkat yang berdiri sendiri. Untuk menambah sensor, cukup tambahkan satu baris di `SENSOR_LIST`.

Nilai yang dikirim tiap tipe sensor (TODO 2):

| Tipe | Nilai | Cara simulasi |
| --- | --- | --- |
| `lampu_jalan` | `1` nyala, `0` mati | Nyala pukul 18.00-06.00 dan mati di luar jam itu, dengan peluang 5% kondisinya terbalik (lampu rusak atau sensor cahaya salah baca). |
| `kualitas_udara` | AQI 20-200, satu angka desimal | Random walk: tiap pembacaan bergeser paling jauh ±8 dari nilai sebelumnya, nilai awal 40-120. |
| `okupansi_parkir` | 0-50 slot terisi (bilangan bulat) | Random walk ±3 slot per pembacaan, nilai awal 10-40. |

Kualitas udara dan isi parkiran berubah bertahap, jadi kami memakai random walk. Dengan `random.uniform` biasa, AQI bisa melompat dari 25 ke 190 dalam tiga detik, dan grafik seperti itu akan terlihat janggal di dashboard kota.

Contoh pesan yang diambil langsung dari queue:

```json
{"sensor_id": "sensor-udara-01", "tipe": "kualitas_udara", "nilai": 75.3, "timestamp": 1797745203.5214217}
```

#### Pengiriman pesan ke RabbitMQ

`kirim_pesan()` (TODO 3) mem-publish JSON lewat default exchange dengan `routing_key="data_sensor"`, `delivery_mode=2`, dan `content_type="application/json"`. Queue sendiri dideklarasikan dengan `durable=True` (TODO 1). Keduanya diperlukan: `durable=True` menjaga queue tetap ada setelah broker restart, dan `delivery_mode=2` membuat isi pesan ditulis ke disk sehingga ikut selamat.

Di luar TODO, ada beberapa tambahan:

- `channel.confirm_delivery()` mengaktifkan publisher confirm. `basic_publish` baru selesai setelah broker menyatakan pesan diterima, jadi kegagalan kirim langsung memunculkan exception.
- Jika koneksi putus, thread menyambung ulang dan mengirim ulang pembacaan yang gagal. Pengirimannya jadi at-least-once: sebuah pesan bisa masuk dua kali kalau broker sempat menerimanya tetapi konfirmasinya hilang, namun tidak ada pembacaan yang hilang.
- `buat_channel()` mencoba terhubung sampai 10 kali dengan jeda 3 detik, untuk menutup jeda sesaat setelah `docker compose up -d` ketika port 5672 belum siap.
- Output ketiga thread lewat fungsi `log()` yang memakai `threading.Lock`. Pada uji coba pertama, baris log dari dua sensor sempat menempel jadi satu.

#### Alasan memakai Message Queue (konsep Tugas 4)

Sensor menghasilkan data terus-menerus dan tidak bisa berhenti untuk menunggu storage. Kalau sensor menulis langsung ke MinIO, setiap sensor harus menampung sendiri data yang gagal diunggah ketika MinIO atau jaringan bermasalah. Pembacaan selama gangguan akan hilang begitu penampung itu penuh atau sensornya ikut restart.

RabbitMQ di antara sensor dan processor memisahkan keduanya. Sensor cukup tahu alamat broker dan nama queue, tanpa perlu tahu bahwa datanya berakhir di MinIO. Sensor dan processor juga tidak harus hidup bersamaan. Selama pengujian kami, processor belum berjalan (`consumers: 0`) dan 239 pesan menunggu di status Ready tanpa ada yang hilang. Pesan tetap tersimpan di queue sampai ada consumer yang mengambil dan meng-ack-nya. Kalau satu processor kewalahan, kami bisa menjalankan processor kedua pada queue yang sama dan RabbitMQ membagi pesan ke keduanya.

Bully (Tugas 5) dan Chord (Tugas 6) cocok untuk banyak gateway yang perlu memilih koordinator atau membagi sensor antar-node. Prototipe ini punya satu jalur masuk data, dan gangguan yang paling mungkin terjadi adalah processor atau storage mati sementara sensor terus mengirim. Message queue menangani gangguan itu, dan hasilnya bisa dibuktikan langsung lewat skenario gangguan. Konsistensi antar-region (Tugas 7) baru relevan kalau kota memakai lebih dari satu lokasi storage.

#### Hasil pengujian anggota 1 (20 Desember 2026)

```bash
docker compose up -d
docker compose ps                      # tunggu kedua layanan (healthy)
python3 sensors/sensor_publisher.py    # dihentikan dengan Ctrl+C setelah 4 menit
```

- RabbitMQ dan MinIO berstatus healthy kurang dari 10 detik setelah `docker compose up -d`.
- Publisher berjalan dari pukul 12:41:16 sampai 12:45:16 dan mengirim 207 pesan, rata-rata 0,86 pesan per detik dari tiga sensor. Dashboard menunjukkan laju publish 0,8 sampai 1,0 pesan per detik.
- Queue `data_sensor` berstatus durable (fitur `D`). Di akhir pengujian queue berisi 239 pesan dan semuanya persistent: 207 dari run di atas, sisanya dari uji coba pertama.
- Uji restart broker: ketika publisher masih berjalan, RabbitMQ di-restart dengan `docker compose restart rabbitmq`. Sebelum restart queue berisi 181 pesan, dan 12 detik setelah broker kembali isinya 199. Pesan lama tetap ada dan pesan baru terus masuk. Ketiga thread menyambung ulang sendiri, dan pembacaan `sensor-udara-01` yang gagal terkirim pukul 12:44:14 masuk ke queue pukul 12:44:20.
- Setelah `docker compose down` lalu `docker compose up -d`, container RabbitMQ dibuat ulang dan queue masih berisi 239 pesan persistent. Ini hasil dari `hostname` tetap dan volume `rabbitmq-data` di compose.

Bukti di folder `bukti/`:

| File | Isi |
| --- | --- |
| `anggota1_rabbitmq_overview.png` | Halaman Overview: 3 connections, 3 channels, 0 consumers, serta laju publish dan publisher confirm |
| `anggota1_rabbitmq_queues.png` | Daftar queue: `data_sensor` dengan fitur `D` (durable), jumlah Ready, dan laju incoming |
| `anggota1_rabbitmq_queue_data_sensor.png` | Detail queue: `durable: true`, kolom Persistent sama dengan Total |
| `anggota1_rabbitmq_get_message.png` | Isi dua pesan: `delivery_mode: 2`, `content_type: application/json`, dan payload JSON. Diambil dengan mode "Nack message requeue true", jadi pesannya kembali ke queue |
| `anggota1_log_sensor_publisher.txt` | Log publisher selama 4 menit, termasuk saat broker di-restart |
| `anggota1_uji_restart_broker.txt` | Jumlah pesan sebelum dan sesudah RabbitMQ di-restart |

### Anggota 2: processor dan penyimpanan MinIO

#### Alur kerja processor ke object storage MinIO

`processor/consumer_to_storage.py` berperan sebagai consumer yang mengambil pesan dari queue `data_sensor` di RabbitMQ lalu menyimpannya sebagai object JSON ke MinIO (`localhost:9000`), yang menyediakan API kompatibel dengan Amazon S3.

1. Saat program dimulai, `pastikan_bucket_ada()` memeriksa apakah bucket `smart-city-data` sudah ada menggunakan `minio_client.bucket_exists(BUCKET_NAME)`. Jika belum ada, bucket dibuat otomatis lewat `minio_client.make_bucket(BUCKET_NAME)`.
2. `main()` membuka koneksi ke RabbitMQ, mendeklarasikan ulang queue `data_sensor` dengan `durable=True` agar cocok dengan konfigurasi publisher, dan mengatur `basic_qos(prefetch_count=1)` supaya consumer memproses satu pesan pada satu waktu sebelum menerima pesan berikutnya.
3. Setiap pesan yang masuk ke `callback()` di-parse dari JSON lalu diteruskan ke `simpan_ke_minio()`. Payload di-encode ke byte UTF-8 dan diunggah lewat `minio_client.put_object()` dengan `content_type="application/json"`.
4. Penamaan object mengikuti pola `<sensor_id>/<YYYYMMDD-HHMMSS-ffffff>.json` (misalnya `sensor-udara-01/20261220-195012-123456.json`). Prefix `sensor_id` mengelompokkan data secara logis per sensor di dashboard MinIO, sedangkan timestamp hingga mikrodetik mencegah nama file bentrok ketika pesan diproses cepat.

#### Peran manual `basic_ack` untuk reliabilitas data

Consumer didaftarkan dengan `auto_ack=False`, dan pemanggilan `ch.basic_ack(delivery_tag=method.delivery_tag)` sengaja diletakkan di akhir `callback()`, tepat setelah `simpan_ke_minio(pesan)` selesai tanpa error.

Dengan pola ini, RabbitMQ baru menghapus pesan dari queue setelah data benar-benar tersimpan di MinIO. Jika processor mati mendadak atau koneksi ke MinIO terputus di tengah proses penyimpanan, `basic_ack` tidak pernah terkirim. RabbitMQ mendeteksi consumer terputus dan mengembalikan pesan tersebut ke status Ready untuk diproses ulang ketika processor menyala lagi. Mekanisme ini memberi jaminan *at-least-once delivery* sehingga data sensor tidak hilang akibat kegagalan processor.
