# Jurnal Proses — Tugas 12

## Platform PaaS dipilih
- Nama platform & alasan: **Render** (tier Free Web Service). Dipilih karena dapat mendaftar langsung dengan akun GitHub tanpa kartu kredit, mendukung monorepo lewat pengaturan Root Directory (`tugas-12-implementasi-paas/app/`), dan langsung menjalankan Flask menggunakan `gunicorn` dengan TLS/HTTPS otomatis.

## Kendala saat deploy
- Error build/start yang ditemui dan cara mengatasinya: Proses build dan deploy berjalan lancar tanpa error setelah konfigurasi disesuaikan di dashboard Render. Langkah konfigurasi yang dilakukan pada dashboard:
  1. Menghubungkan repositori GitHub `komputasi-awan-dan-terdistribusi` melalui menu **New + -> Web Service**.
  2. Mengatur **Root Directory** ke `tugas-12-implementasi-paas/app/` agar Render membaca `app.py` dan `requirements.txt` pada folder Tugas 12, bukan root repositori.
  3. Mengisi **Build Command** dengan `pip install -r requirements.txt` dan **Start Command** dengan `gunicorn app:app --bind 0.0.0.0:$PORT`.
  4. Memilih paket **Free** ($0/bulan, 0.1 CPU, 512 MB RAM) lalu menekan **Deploy web service** hingga status berubah menjadi Live.
- Hasil yang berhasil dilakukan: Render menjalankan `gunicorn app:app --bind 0.0.0.0:$PORT` (gunicorn 22.0.0, worker `sync`, `WEB_CONCURRENCY=1`), bind ke port `10000`, dan memublikasikan layanan pada `https://komputasi-awan-dan-terdistribusi.onrender.com`. Request ke `/` dan `/health` tercatat `200 OK` pada log aplikasi Render. Bukti konfigurasi dan log deploy tersimpan di `bukti/anggota2-render-config.png` dan `bukti/bukti-deploy-berhasil.png`.
- Catatan operasional: Pada tier Free, instance otomatis masuk mode sleep setelah 15 menit tanpa trafik, sehingga request pertama setelah jeda lama membutuhkan waktu sekitar 50 detik atau lebih untuk bangun kembali.

## Link aplikasi aktif
- https://komputasi-awan-dan-terdistribusi.onrender.com (endpoint health: https://komputasi-awan-dan-terdistribusi.onrender.com/health)

## Uji lokal sebelum deploy (Anggota 1)

Semua uji dijalankan dengan `bash bukti/anggota1-uji-lokal.sh` pada 20 Desember 2026 di laptop Linux dengan Python 3.15.2. Skrip membuat virtualenv di folder sementara, memasang `requirements.txt`, menjalankan aplikasi dengan beberapa cara, lalu menulis `bukti/anggota1-uji-lokal.log` dan dua screenshot. Tidak ada error selama uji lokal.

| Uji | Perintah | Hasil |
|---|---|---|
| T1 | `python app.py` | `/` dan `/health` menjawab 200. JSON berisi `"status": "ok"` dan timestamp ISO 8601 dengan offset `+07:00`. Akses lewat alamat LAN laptop juga berhasil karena host `0.0.0.0`. |
| T2 | `PORT=8080 python app.py` | Aplikasi menjawab di port 8080. Port 5000 menolak koneksi (curl exit 7). |
| T3 | `PORT=10000 bash -c 'gunicorn app:app --bind 0.0.0.0:$PORT'` | Start command Render dengan port default Render. Kedua endpoint menjawab 200 dengan header `Server: gunicorn`, dan log menulis `Listening at: http://0.0.0.0:10000`. |
| T4 | `gunicorn app:app` tanpa `PORT` | Gunicorn bind ke `127.0.0.1:8000`. Dari laptop sendiri menjawab 200, dari alamat LAN ditolak (curl exit 7). |
| T5 | `PORT=10000 gunicorn app:app` tanpa `--bind` | Gunicorn bind ke `0.0.0.0:10000` dan menjawab dari alamat LAN. |
| T6 | `TZ=UTC python app.py` | Timestamp berakhiran `+00:00`, 7 jam di belakang WIB. |
| T7 | Python 3.14.10, start command seperti T3 | Instalasi berhasil (Flask 3.0.3, gunicorn 22.0.0, Werkzeug 3.1.9) dan `/health` menjawab 200. |

Baris `GET /favicon.ico ... 404` di log T1 muncul karena Chromium meminta favicon saat mengambil screenshot, dan aplikasi ini memang tidak punya favicon. Bar abu-abu berisi URL dan waktu pengambilan di atas tiap screenshot ditambahkan oleh skrip, karena Chromium headless tidak menampilkan address bar.

### Pemeriksaan `requirements.txt`

`requirements.txt` sudah berisi `flask==3.0.3` dan `gunicorn==22.0.0`, dan `pip check` tidak menemukan dependency yang rusak. Flask dipakai aplikasi, sedangkan gunicorn hanya dipakai start command di PaaS. Versi keduanya tidak kami ubah. Data advisory di PyPI yang kami cek pada 20 Desember 2026:

- gunicorn 22.0.0 adalah versi yang menambal CVE-2024-1135 dan CVE-2024-6827 (HTTP request smuggling). Tidak ada advisory untuk 22.0.0 sendiri.
- Flask 3.0.3 terkena CVE-2026-27205 (GHSA-68rp-wp8r-4726), yang ditambal di 3.1.3. Flask seharusnya memasang header `Vary: Cookie` setiap kali objek `session` diakses, tetapi beberapa cara akses, misalnya operator `in`, terlewat. Akibatnya cache proxy bisa menyimpan halaman yang berisi data milik user yang sedang login. `app.py` tidak memakai `session`, jadi aplikasi ini tidak terdampak. Kalau nanti ditambah login atau session, naikkan versinya ke `flask>=3.1.3`.

### Catatan untuk anggota lain

- Anggota 2: start command `gunicorn app:app --bind 0.0.0.0:$PORT` sudah lolos uji T3 dan T7. Render memakai Python 3.14.10 untuk service yang dibuat sejak 3 November 2026 ([Render: Python version](https://render.com/docs/python-version)), dan versi itu yang dipakai di T7. Kalau ingin versinya pasti sama, pin lewat environment variable `PYTHON_VERSION` (harus versi lengkap, misalnya `3.14.10`) atau file `.python-version`.
- Anggota 3: halaman `/` dan `/health` menampilkan offset zona waktu server. Kalau jam di halaman live 7 jam di belakang WIB dengan offset `+00:00`, berarti server memakai UTC dan aplikasinya tidak salah. `/health` juga bisa dipakai untuk membangunkan service. Render menidurkan service free setelah 15 menit tanpa traffic, dan butuh sekitar satu menit untuk bangun lagi ([Render: Free](https://render.com/docs/free)).
- Anggota 4: virtualenv uji dibuat di folder sementara dan dihapus setelah skrip selesai, jadi `app/` hanya berisi `app.py` dan `requirements.txt`. Siapa pun yang mengikuti langkah uji lokal di README (`python3 -m venv venv` di dalam `app/`) akan menghasilkan `app/venv/`, jadi folder itu perlu masuk `.gitignore`.
- Semua: `NAMA_KELOMPOK` di `app/app.py` masih placeholder `Kelompok X`. Setelah nama kelompok diganti, jalankan ulang `bash bukti/anggota1-uji-lokal.sh` supaya log dan kedua screenshot ikut memakai nama baru.

## Verifikasi live Anggota 3 (Duarte Sebastian)

- Verifikasi dijalankan dengan `bash bukti/anggota3-uji-live.sh` pada 20 Desember 2026 pukul 21.42 WIB. Hasilnya tersimpan di `bukti/anggota3-uji-live.log`, `bukti/anggota3-live-index.png`, dan `bukti/anggota3-live-health.png`.
- `/` dan `/health` menjawab `HTTP/2 200` lewat HTTPS. JSON `/health` valid dengan offset `+00:00`, jadi jam server Render memakai UTC.
- `http://` dialihkan `301` ke `https://`. Sertifikat `*.onrender.com` diterbitkan Google Trust Services dan berlaku sampai 17 Februari 2027. Kami tidak mengonfigurasi sertifikat apa pun.
- Header `server: cloudflare` dan `x-render-origin-server: gunicorn` menunjukkan proxy platform berada di depan gunicorn dari start command kami.
- Tidak ada error. Satu catatan teknis: saat skrip dijalankan di balik proxy HTTP, `curl -si` ikut menampilkan baris `HTTP/1.1 200 Connection Established` milik proxy, bukan milik Render. Skrip memakai `--suppress-connect-headers` supaya baris itu tidak masuk log.
- Waktu bangun dari sleep belum terukur, karena saat uji aplikasi sudah aktif (`/health` menjawab dalam 1 detik). Untuk mengukurnya, biarkan aplikasi tanpa akses lebih dari 15 menit, lalu jalankan `bash bukti/anggota3-uji-live.sh bangun`.
- Prosedur membangunkan aplikasi sebelum penilaian ada di `README.md`, bagian "Cara membangunkan aplikasi sebelum penilaian".

## Log Penggunaan AI (Level 2)

> Wajib diisi sesuai kebijakan Level 2 di [`../RUBRIK-UMUM.md`](../RUBRIK-UMUM.md). Tulis "Tidak memakai AI" pada baris pertama jika memang tidak dipakai. Hanya untuk brainstorming ide/outline — bukan untuk kode/analisis/teks akhir.

| Tanggal | Tool AI | Prompt yang diberikan | Ringkasan saran/ide AI | Bagaimana diolah jadi tulisan/kode sendiri |
|---|---|---|---|---|
| ... | ... | ... | ... | ... |
