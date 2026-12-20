# 📘 Instruction — Tugas 15: Studi Kasus Akhir — Prototipe "Smart City"

**Kelompok:** [Isi Nama Kelompok]  
**Target Selesai:** [Isi Tanggal, misal: H-2 sebelum deadline]  
**Fokus Utama:** Mengintegrasikan konsep Sistem Terdistribusi (default: **Message Queue / RabbitMQ** dari Tugas 4) dengan infrastruktur penyimpanan ala-cloud (**MinIO S3-compatible object storage**), membuktikan ketahanan terhadap gangguan (*asynchronous decoupling*), dan menyusun laporan serta refleksi akhir semester.

---

## 👥 Pembagian Peran & Spesifikasi Tugas

| Nama Anggota | 💻 Tugas Coding / Konfigurasi (Wajib) | 🧪 Testing & Validasi | 📝 Analisis & Dokumentasi (README) |
| :--- | :--- | :--- | :--- |
| **Anggota 1** | `sensors/sensor_publisher.py` & `docker-compose.yml`: Melengkapi `# TODO 1–3` (koneksi RabbitMQ durable, simulasi nilai realistis 3 tipe sensor, publish JSON persistent). | Jalankan `docker compose up -d` & `sensor_publisher.py`, verifikasi pesan masuk di dashboard RabbitMQ (`localhost:15672`), simpan screenshot ke `bukti/`. | Penjelasan arsitektur simulasi multi-sensor dan peran *Message Queue* (integrasi konsep Tugas 4) di `README.md`. |
| **Anggota 2** | `processor/consumer_to_storage.py`: Melengkapi `# TODO 1–4` (`make_bucket`, `put_object` JSON ke MinIO, `basic_ack` setelah simpan sukses, `basic_consume`). | Jalankan processor bersama publisher, verifikasi object JSON tersimpan rapi di dashboard MinIO (`localhost:9001`), simpan screenshot ke `bukti/`. | Penjelasan alur penyimpanan object storage MinIO (S3-compatible) dan pentingnya manual `basic_ack` untuk mencegah kehilangan data. |
| **Anggota 3** | **Skenario Gangguan & Video Demo**: Menyiapkan skenario uji *fault tolerance* (matikan processor saat sensor aktif, lalu hidupkan kembali) dan rekaman demo end-to-end. | Jalankan skenario gangguan secara langsung dalam **satu rekaman video utuh tanpa potongan**, catat bukti pesan tidak hilang (antre di RabbitMQ lalu masuk MinIO). | Dokumentasi hasil pengamatan skenario gangguan (jumlah pesan, bukti *decoupling*) di `README.md` dan `JURNAL.md`. |
| **Anggota 4** | Review & uji coba *clean run* seluruh stack (`docker-compose.yml`, `requirements.txt`, `sensors/`, `processor/`) agar siap dijalankan ulang tanpa error. | Validasi ulang eksekusi end-to-end dari awal sampai akhir mengikuti panduan di `README.md` serta cek kelengkapan folder `bukti/`. | **Diagram arsitektur final (Mermaid)**, justifikasi desain, **Refleksi Akhir Semester** (keterkaitan 15 tugas) + Lead Integrasi `README.md` & `JURNAL.md`. |

---

## 📋 Spesifikasi Detail Tugas Masing-Masing

### 👤 Anggota 1: Infrastruktur Docker & Simulasi Sensor (`sensor_publisher.py`)
- **Tugas Coding:** Pastikan `docker-compose.yml` (RabbitMQ + MinIO) berjalan mulus. Buka `sensors/sensor_publisher.py` dan lengkapi:
  - `# TODO 1`: Koneksi & channel ke RabbitMQ dengan `durable=True`.
  - `# TODO 2`: Nilai simulasi realistis untuk tiap tipe sensor (`lampu_jalan`: 0/1, `kualitas_udara`: AQI 20–200, `okupansi_parkir`: 0–50).
  - `# TODO 3`: Publish pesan berformat JSON ke `QUEUE_NAME` dengan properti `delivery_mode=2` (persistent) agar pesan tahan terhadap restart broker.
- **Tugas Testing:** Jalankan `docker compose up -d` dan `python sensors/sensor_publisher.py`. Buka dashboard RabbitMQ (`http://localhost:15672`, login `guest`/`guest`) dan pastikan pesan masuk ke queue `data_sensor`. Simpan screenshot ke `bukti/`.
- **Tugas Dokumentasi:** Jelaskan desain multi-threading sensor dan alasan pemilihan konsep *Message Queue* (atau konsep alternatif Tugas 5/6/7 jika kelompok memilih menggantinya) di `README.md`.

### 👤 Anggota 2: Processor & Penyimpanan MinIO (`consumer_to_storage.py`)
- **Tugas Coding:** Buka `processor/consumer_to_storage.py` dan lengkapi:
  - `# TODO 1`: Cek keberadaan bucket `smart-city-data` (`bucket_exists`) dan buat jika belum ada (`make_bucket`).
  - `# TODO 2`: Upload payload JSON ke MinIO menggunakan `put_object` dengan `content_type="application/json"`.
  - `# TODO 3`: Kirim `ch.basic_ack(delivery_tag=method.delivery_tag)` **hanya setelah** `simpan_ke_minio` berhasil agar pesan tidak hilang bila processor crash.
  - `# TODO 4`: Hubungkan consumer ke RabbitMQ (`durable=True`, `auto_ack=False`) dan jalankan `start_consuming()`.
- **Tugas Testing:** Jalankan `python processor/consumer_to_storage.py` bersamaan dengan publisher. Buka dashboard MinIO (`http://localhost:9001`, login `minioadmin`/`minioadmin`) dan pastikan object JSON muncul di bucket `smart-city-data`. Simpan screenshot ke `bukti/`.
- **Tugas Dokumentasi:** Jelaskan alur kerja processor → MinIO (simulasi cloud object storage S3) dan mekanisme *at-least-once delivery* melalui `basic_ack` di `README.md`.

### 👤 Anggota 3: Uji Gangguan (*Fault Tolerance*) & Video Demo Utuh
- **Tugas Testing (Wajib):**
  1. Jalankan sistem end-to-end (`docker compose up -d`, `consumer_to_storage.py`, dan `sensor_publisher.py`).
  2. **Simulasikan gangguan:** Matikan `consumer_to_storage.py` (`Ctrl+C`) sementara `sensor_publisher.py` tetap mengirim data. Tunjukkan di dashboard RabbitMQ bahwa pesan tertampung aman di queue (`Ready` bertambah).
  3. Nyalakan kembali `consumer_to_storage.py` dan buktikan seluruh pesan yang sempat mengantre langsung diproses dan tersimpan di MinIO tanpa kehilangan data.
  4. Rekam seluruh rangkaian tersebut dalam **satu video demo utuh tanpa potongan klip**, lalu simpan video/tautan beserta log atau screenshot di `bukti/`.
- **Tugas Dokumentasi:** Catat hasil pengamatan skenario gangguan secara konkret di `README.md` dan `JURNAL.md` (bagian *Skenario gangguan*).

### 👤 Anggota 4: Arsitektur Final, Refleksi Akhir Semester & Lead Integrator
- **Tugas Verifikasi:** Lakukan *clean run* seluruh proyek dari awal untuk memastikan tidak ada bug integrasi maupun dependency yang terlewat di `requirements.txt`.
- **Tugas Dokumentasi:**
  1. Buat **diagram arsitektur final menggunakan Mermaid** di `README.md` beserta justifikasi setiap keputusan desain.
  2. Tulis **Refleksi Akhir Semester** di `README.md` dan `JURNAL.md`: bagian tersulit sepanjang semester dan bagaimana keseluruhan Tugas 1–15 saling terhubung membentuk pemahaman utuh Sistem Terdistribusi & Komputasi Awan.
  3. Menjadi *Lead Integrator*: Gabungkan semua kontribusi ke `README.md` & `JURNAL.md`, pastikan struktur submission dan folder `bukti/` lengkap sebelum pengumpulan akhir.
