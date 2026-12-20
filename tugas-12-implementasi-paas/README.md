# Tugas 12 (Pekan 12) — Implementasi PaaS

**Materi terkait:** Platform as a Service (PaaS).

## Studi Kasus

Pengembang FoodGo ingin fokus menulis **kode aplikasi Python** tanpa mau mengurus sistem operasi server, *patching* keamanan, atau konfigurasi web server — inilah nilai jual utama PaaS dibanding IaaS (Tugas 11).

## Catatan Biaya (Baca Sebelum Mulai)

Berbeda dari tugas lain di repo ini, tugas ini **memang perlu mendaftar akun** di penyedia PaaS — tapi tetap **gratis, tanpa tagihan**, selama kalian pakai tingkatan *free tier* dan tidak memasukkan data kartu pembayaran ke fitur berbayar. Rekomendasi platform yang **tidak meminta kartu kredit sama sekali** untuk tier gratis:

- **[Render](https://render.com/)** — free tier "Web Service", cukup daftar pakai akun GitHub, tidak perlu kartu kredit.
- **[PythonAnywhere](https://www.pythonanywhere.com/)** — free tier "Beginner", tidak perlu kartu kredit.

Jika kelompok kalian ingin coba platform lain (Railway, Fly.io, dll.) yang mungkin meminta verifikasi kartu, itu **pilihan opsional dan risiko kalian sendiri** — pastikan paham batas *free tier*-nya dan set budget alert, jangan sampai tertagih. Dosen **tidak mewajibkan** platform yang meminta kartu kredit.

## Tugas Kelompok

1. Gunakan skeleton aplikasi web sederhana di `app/app.py` (Flask) — lengkapi TODO agar aplikasi menampilkan info dasar (mis. nama kelompok, waktu server, dan endpoint `/health`).
2. **Uji lokal dulu** sebelum deploy:
   ```bash
   cd app
   python3 -m venv venv && source venv/bin/activate
   pip install -r requirements.txt
   python3 app.py
   # buka http://localhost:5000
   ```
3. Deploy ke platform PaaS pilihan kalian (ikuti tutorial resmi platform tsb — umumnya: hubungkan repo GitHub kalian, platform otomatis build & jalankan tanpa kalian mengatur OS/web server).
4. Catat **link aplikasi yang aktif** (URL publik) di `README.md`.
5. Tulis analisis: apa saja yang **tidak perlu kalian urus sendiri** dibanding jika ini dideploy manual sebagai IaaS di Tugas 11 (mis. OS patching, instalasi web server, konfigurasi port, TLS/HTTPS otomatis).

## Analisis yang Wajib Ditulis di `README.md`

1. Link aplikasi yang aktif + screenshot aplikasi diakses dari browser.
2. Tabel perbandingan **tanggung jawab kalian vs tanggung jawab platform** (kaitkan ke *Shared Responsibility* yang akan dibahas lebih dalam di Tugas 14).
3. Apa yang terjadi jika aplikasi kalian butuh **library sistem operasi khusus** yang tidak didukung platform PaaS (mis. driver khusus) — jelaskan kapan justru IaaS/kontainer custom (Tugas 11) lebih tepat dibanding PaaS.

## Aplikasi Flask dan pembacaan `PORT` (Anggota 1)

### Alur aplikasi

`app/app.py` berisi satu objek Flask dengan dua route.

1. `app = Flask(__name__)` membuat objek aplikasi WSGI. Server apa pun yang menjalankan aplikasi (server development Werkzeug di laptop, gunicorn di Render, atau web server PythonAnywhere) memanggil objek ini untuk setiap request. Di start command gunicorn, `app:app` berarti variabel `app` di dalam modul `app.py`.
2. Dekorator `@app.route` memetakan URL ke fungsi. `GET /` ditangani `index()`, `GET /health` ditangani `health()`, dan URL lain dijawab Flask dengan 404.
3. `index()` mengembalikan HTML berisi `NAMA_KELOMPOK` dan waktu server. Flask mengirimnya sebagai `200 OK` dengan `Content-Type: text/html; charset=utf-8`.
4. `health()` mengembalikan `jsonify({"status": "ok", "timestamp": ...})`, yang dikirim sebagai `application/json`. Endpoint ini untuk pemeriksaan otomatis, misalnya `curl` di uji Anggota 3 atau monitor uptime.
5. Kedua route mengambil waktu dari `datetime.datetime.now().astimezone()`. `now()` saja menghasilkan jam tanpa zona waktu, sedangkan `astimezone()` menambahkan zona waktu mesin. Timestamp di laptop kami berakhiran `+07:00`, dan saat aplikasi dijalankan dengan `TZ=UTC` berakhiran `+00:00`. Kalau server PaaS memakai UTC, jam di halaman live akan 7 jam di belakang WIB, dan offset itu langsung menjelaskan sebabnya.
6. Blok `if __name__ == "__main__":` hanya berjalan kalau file dieksekusi langsung dengan `python app.py`. Isinya membaca `PORT`, lalu menyalakan server development di host `0.0.0.0`.

### Mengapa `PORT` dibaca dari environment variable

Di IaaS (Tugas 11), kami sendiri yang memilih port dan membukanya di firewall atau security group. Di PaaS, platform yang memilih port, lalu memberitahukannya ke aplikasi lewat environment variable `PORT`. Render meneruskan traffic dari URL publik ke satu port HTTP milik service. Menurut dokumentasinya, nilai default `PORT` adalah 10000, server HTTP disarankan bind ke port tersebut, dan deploy gagal kalau Render tidak menemukan port yang di-bind ([Render: Web Services](https://render.com/docs/web-services)).

Kalau port ditulis mati di kode, misalnya `app.run(port=5000)`, aplikasi tetap jalan di laptop tetapi mendengarkan di port yang tidak diharapkan platform. Dokumentasi Render menyebut port lain "usually" masih bisa dideteksi, jadi tidak ada jaminan. Dengan `os.environ.get("PORT", 5000)`, aplikasi memakai port pemberian platform saat di-deploy dan memakai 5000 di laptop yang tidak punya `PORT`. `int()` diperlukan karena nilai environment variable selalu berupa string. Pada uji T2, `PORT=8080 python app.py` memindahkan aplikasi ke port 8080 dan port 5000 menolak koneksi, tanpa mengubah kode. Pola ini sama dengan faktor III (Config) dan VII (Port binding) di Twelve-Factor App yang dibahas di Tugas 13.

Host `0.0.0.0` juga wajib. Router platform menghubungi aplikasi dari luar container, sedangkan server yang bind ke `127.0.0.1` hanya menerima koneksi dari mesin yang sama. Render mewajibkan setiap web service bind ke host `0.0.0.0`. Di laptop, bedanya terlihat lewat alamat LAN: aplikasi dari `python app.py` menjawab lewat alamat LAN (T1), sedangkan gunicorn dengan bind default `127.0.0.1:8000` menolak koneksi dari alamat yang sama (T4, curl exit 7).

### Di Render, `PORT` dibaca oleh start command

Start command untuk Render adalah `gunicorn app:app --bind 0.0.0.0:$PORT`. Gunicorn mengimpor `app.py` sebagai modul bernama `app`, sehingga `__name__` tidak bernilai `"__main__"` dan `app.run(...)` tidak pernah dijalankan. Port masuk lewat `$PORT`, yang diganti shell Render dengan nilainya sebelum gunicorn mulai. Uji T3 menunjukkan hal ini: header response berisi `Server: gunicorn`, log menulis `Listening at: http://0.0.0.0:10000`, dan banner server development Werkzeug tidak muncul.

| Cara menjalankan | Yang membaca `PORT` | Blok `__main__` |
|---|---|---|
| `python app.py` di laptop, atau dipakai sebagai start command | `os.environ.get("PORT", 5000)` di `app.py` | Dijalankan |
| Render dengan `gunicorn app:app --bind 0.0.0.0:$PORT` | Shell Render, lewat `$PORT` di start command | Tidak dijalankan |
| PythonAnywhere | Tidak ada. Aplikasi dilayani lewat file WSGI yang diatur di tab Web | Tidak dijalankan |

Gunicorn sendiri juga membaca `PORT`. Tanpa `--bind`, ia bind ke `0.0.0.0:$PORT` kalau `PORT` ada (T5) dan ke `127.0.0.1:8000` kalau tidak ada (T4). Karena perilaku default ini bergantung pada ada tidaknya `PORT`, `--bind 0.0.0.0:$PORT` sebaiknya tetap ditulis lengkap seperti di instruction.md. Start command `python app.py` sebenarnya juga bisa jalan, tetapi Werkzeug sendiri mencetak peringatan bahwa server development tidak untuk production (lihat output server T1 di log).

PythonAnywhere menyatakan bahwa `app.run()` yang ikut terpanggil saat kode diimpor akan membuat aplikasi crash, sedangkan `app.run()` di dalam `if __name__ == "__main__":` aman karena tidak dijalankan saat impor ([PythonAnywhere: Flask](https://help.pythonanywhere.com/pages/Flask/)). `app.py` sudah memakai pola itu, jadi file yang sama bisa dipakai di Render maupun PythonAnywhere.

### Bukti uji lokal

![Halaman / di localhost](bukti/anggota1-lokal-index.png)

![Endpoint /health di localhost](bukti/anggota1-lokal-health.png)

Log lengkap uji T1 sampai T7 ada di `bukti/anggota1-uji-lokal.log`, dan bisa dibuat ulang dengan `bash bukti/anggota1-uji-lokal.sh`. Ringkasan hasil uji dan pemeriksaan `requirements.txt` ada di `JURNAL.md`.

## Deployment ke platform PaaS (Anggota 2)

### Link aplikasi aktif

- Halaman utama: https://komputasi-awan-dan-terdistribusi.onrender.com
- Endpoint health check: https://komputasi-awan-dan-terdistribusi.onrender.com/health

### Konfigurasi di Render

Aplikasi dideploy menggunakan layanan **Web Service** pada tier gratis (**Free**, 0.1 CPU, 512 MB RAM) di Render tanpa memerlukan kartu kredit. Repositori GitHub dihubungkan langsung sehingga setiap perubahan di folder aplikasi akan memicu proses build dan deploy ulang secara otomatis.

| Pengaturan | Nilai |
| --- | --- |
| Platform | Render (Web Service, tier Free) |
| Root Directory | `tugas-12-implementasi-paas/app/` |
| Build Command | `pip install -r requirements.txt` |
| Start Command | `gunicorn app:app --bind 0.0.0.0:$PORT` |
| Compute | Free ($0/bulan, 0.1 CPU, 512 MB RAM) |

Setelah status service menjadi Live, log aplikasi Render menunjukkan gunicorn 22.0.0 berjalan dengan `WEB_CONCURRENCY=1`, worker `sync`, dan bind otomatis ke `http://0.0.0.0:10000` sesuai nilai default `$PORT` dari Render. Pengujian ke `/` dan `/health` sama-sama mengembalikan `HTTP 200 OK`, dengan header `x-render-origin-server: gunicorn` serta payload JSON `{"status":"ok","timestamp":"...+00:00"}` (zona waktu server UTC).

### Bukti konfigurasi dashboard dan deploy berhasil

![Konfigurasi Web Service di Render](bukti/anggota2-render-config.png)

![Log deploy live di Render](bukti/bukti-deploy-berhasil.png)

## Struktur Submission

```
tugas-12-implementasi-paas/
├── README.md      # Link aplikasi aktif + analisis
├── JURNAL.md       # Kendala saat deploy (error build, dsb)
├── app/
│   ├── app.py
│   └── requirements.txt
└── bukti/          # Screenshot aplikasi live + dashboard platform PaaS
```

## Rubrik Penilaian (Tugas 12)

| Komponen | Bobot | Kriteria |
|---|---|---|
| Aplikasi berhasil di-deploy & aktif | 40% | Link diakses dosen/asisten dan benar-benar berfungsi saat penilaian |
| Analisis tanggung jawab PaaS vs IaaS | 30% | Perbandingan konkret, bukan definisi umum |
| Bukti proses deploy | 15% | Screenshot dashboard platform, log build |
| Proses & kontribusi kelompok | 15% | `JURNAL.md`, commit history |

## Batasan Penggunaan AI (Level 2)

Kebijakan **Level 2 (AI Assisted Idea Generation & Structuring)** berlaku — lihat [`../RUBRIK-UMUM.md`](../RUBRIK-UMUM.md). Boleh bertanya ke AI langkah umum deploy ke platform PaaS untuk orientasi awal; **tidak boleh** meminta AI menuliskan isi `# TODO` di `app/app.py` atau menuliskan analisis akhir tanggung jawab PaaS vs IaaS. Catat pemakaian AI di "Log Penggunaan AI" pada `JURNAL.md`.

- Karena hasil akhirnya adalah link publik yang bisa dicek langsung, dosen/asisten akan mengakses aplikasi kalian **secara langsung saat penilaian** — pastikan tetap aktif (tidak di-sleep karena tidak dipakai lama, atau kalian tahu cara membangunkannya) sampai jadwal penilaian selesai.
- `JURNAL.md` wajib mencatat langkah konfigurasi apa saja yang dilakukan di dashboard platform (bukan cuma "klik deploy") beserta screenshot tiap langkah penting di `bukti/`.
