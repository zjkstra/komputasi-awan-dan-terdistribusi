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

## Verifikasi aplikasi live Anggota 3 (Duarte Sebastian)

### Hasil verifikasi

Semua pemeriksaan dijalankan dengan `bash bukti/anggota3-uji-live.sh` pada 20 Desember 2026 pukul 21.42 WIB, dari luar jaringan Render. Log lengkapnya ada di `bukti/anggota3-uji-live.log`.

| Uji | Perintah | Hasil |
|---|---|---|
| L1 | `curl -si https://komputasi-awan-dan-terdistribusi.onrender.com/` | `HTTP/2 200`, `content-type: text/html`. Halaman menampilkan nama kelompok dan `Waktu server: ... UTC (UTC+0000)`. |
| L2 | `curl -si https://komputasi-awan-dan-terdistribusi.onrender.com/health` | `HTTP/2 200`, `content-type: application/json`, isi `{"status":"ok","timestamp":"2026-12-20T14:42:51...+00:00"}`. JSON valid dan offset `+00:00`, jadi server Render memakai UTC (7 jam di belakang WIB). Aplikasinya tidak salah. |
| L3 | `curl -sI http://komputasi-awan-dan-terdistribusi.onrender.com/health` | `301 Moved Permanently` dengan `location: https://...`. Request HTTP polos otomatis dialihkan ke HTTPS dan berakhir `200`. |
| L4 | `curl -sv -o /dev/null https://komputasi-awan-dan-terdistribusi.onrender.com/` | TLS 1.3, sertifikat `*.onrender.com` dari Google Trust Services (CN=WE1), berlaku 19 November 2026 sampai 17 Februari 2027, nama host cocok, dan `SSL certificate verify ok`. |
| L5 | `curl -sI https://komputasi-awan-dan-terdistribusi.onrender.com/health` | `server: cloudflare` dan `x-render-origin-server: gunicorn`. Koneksi publik diterima proxy platform, lalu diteruskan ke gunicorn dari start command kami. |
| L6 | `curl -s -o /dev/null -w '%{http_code}' .../tidak-ada` | `404`, sesuai karena aplikasi hanya punya route `/` dan `/health`. |

Kami tidak membuat, memasang, atau memperbarui sertifikat apa pun. Kode aplikasi dan start command juga tidak menyebut HTTPS sama sekali: gunicorn melayani HTTP biasa di port `$PORT`, dan Render yang menangani TLS di depannya. Dokumentasi Render menyebut setiap service mendapat sertifikat TLS gratis untuk subdomain `onrender.com`, dan semua request HTTP dialihkan ke HTTPS ([Render: TLS](https://render.com/docs/tls)). Hasil L3 dan L4 membuktikan keduanya berjalan tanpa konfigurasi dari kami.

### Screenshot aplikasi live

![Halaman / di URL publik Render](bukti/anggota3-live-index.png)

![Endpoint /health di URL publik Render](bukti/anggota3-live-health.png)

Screenshot diambil dengan Chromium headless oleh skrip yang sama. Bar abu-abu berisi URL dan waktu pengambilan ditambahkan skrip karena Chromium headless tidak menampilkan address bar.

### Cara membangunkan aplikasi sebelum penilaian

Render menidurkan service free setelah 15 menit tanpa traffic masuk, lalu butuh sekitar satu menit untuk bangun lagi. Selama itu browser menampilkan halaman loading ([Render: Free](https://render.com/docs/free)). Banner di dashboard Render (lihat `bukti/bukti-deploy-berhasil.png`) juga menyebut request bisa tertunda 50 detik atau lebih. Kalau dosen membuka link saat aplikasi sedang tidur, aplikasi tetap muncul, hanya lambat.

Prosedur yang kami pakai:

1. Sekitar 10 menit sebelum jadwal penilaian, bangunkan aplikasi dengan salah satu cara berikut.
   - Linux/macOS: `bash bukti/anggota3-uji-live.sh bangun`. Skrip memanggil `/health` berulang sampai mendapat `200` (paling lama 3 menit) dan mencetak berapa detik yang dibutuhkan.
   - Windows (PowerShell atau CMD): `curl.exe -s --max-time 120 https://komputasi-awan-dan-terdistribusi.onrender.com/health`. Kalau belum keluar JSON, ulangi.
   - Tanpa terminal: buka https://komputasi-awan-dan-terdistribusi.onrender.com/health di browser dan tunggu sampai JSON muncul.
2. Pastikan hasilnya `{"status":"ok", ...}`.
3. Selama penilaian berlangsung, buka `/health` lagi kira-kira setiap 10 menit kalau belum ada yang mengakses aplikasi, supaya jeda 15 menit tidak tercapai.
4. Kalau aplikasi tidak bangun dalam 3 menit, buka dashboard Render dan cek halaman Events dan Logs. Service bisa gagal start, atau ditangguhkan karena kuota bulanan habis.

Ping otomatis 24 jam (misalnya lewat layanan uptime monitor) tidak kami pasang. Setiap workspace mendapat 750 jam instance free per bulan, dan kalau jam itu habis, service free ditangguhkan sampai bulan berikutnya ([Render: Free](https://render.com/docs/free)). Satu service yang menyala terus selama Desember memakai 744 jam, hampir seluruh kuota, sehingga service lain di workspace yang sama bisa ikut berhenti. Kalau memang perlu ping otomatis, aktifkan hanya selama rentang waktu penilaian.

## Tanggung jawab kami vs platform: PaaS (Render) dibanding IaaS (Tugas 11)

## Keterbatasan PaaS dan Kondisi Penggunaan IaaS (Anggota 4)

### Keterbatasan PaaS

PaaS memudahkan proses deployment karena pengembang tidak perlu mengelola sistem operasi, instalasi web server, maupun konfigurasi infrastruktur secara langsung. Namun, kemudahan tersebut memiliki keterbatasan, terutama ketika aplikasi membutuhkan konfigurasi sistem yang lebih spesifik.

Beberapa keterbatasan PaaS antara lain:

1. **Keterbatasan instalasi library sistem operasi**  
   PaaS umumnya membatasi akses terhadap sistem operasi. Jika aplikasi membutuhkan library khusus, driver perangkat keras, atau dependensi sistem yang tidak tersedia pada platform, pengembang mungkin tidak dapat memasangnya secara langsung.

2. **Kontrol infrastruktur terbatas**  
   Pengembang tidak memiliki akses penuh untuk mengatur kernel, konfigurasi sistem operasi, firewall, maupun layanan sistem lainnya.

3. **Ketergantungan pada platform**  
   Aplikasi harus mengikuti runtime, versi bahasa pemrograman, dan konfigurasi yang didukung oleh penyedia PaaS. Perubahan kebijakan atau dukungan platform dapat memengaruhi aplikasi.

4. **Batasan sumber daya dan layanan gratis**  
   Pada tier Free Render, terdapat batasan CPU, RAM, jam penggunaan, serta mekanisme sleep ketika aplikasi tidak menerima traffic dalam periode tertentu.

### Kapan IaaS atau Kontainer Custom Lebih Tepat?

IaaS atau kontainer custom lebih sesuai digunakan apabila aplikasi membutuhkan kendali infrastruktur dan konfigurasi sistem yang tidak dapat dipenuhi oleh PaaS standar.

Contohnya:
- Aplikasi membutuhkan driver perangkat keras atau library sistem operasi khusus.
- Aplikasi memerlukan konfigurasi kernel, firewall, atau layanan sistem tertentu.
- Pengembang membutuhkan kendali penuh terhadap versi sistem operasi dan dependensi sistem.
- Aplikasi memerlukan konfigurasi jaringan dan lingkungan runtime yang lebih kompleks.

Pada kondisi tersebut, IaaS memberikan akses lebih luas melalui virtual machine sehingga pengembang dapat mengatur sistem operasi dan dependensi sesuai kebutuhan. Alternatif lainnya adalah menggunakan kontainer custom agar dependensi aplikasi dapat dikemas bersama lingkungan eksekusinya.

**Kesimpulan:** PaaS lebih tepat untuk aplikasi web sederhana seperti FoodGo karena pengembang dapat berfokus pada kode dan proses deployment. Sementara itu, IaaS atau kontainer custom lebih tepat ketika aplikasi membutuhkan kontrol sistem operasi, konfigurasi infrastruktur, atau dependensi khusus yang tidak didukung oleh PaaS.

## Audit Repository dan Struktur Submission (Anggota 4)

### Pemeriksaan Repository

Sebelum submission, dilakukan pemeriksaan terhadap struktur repository untuk memastikan seluruh file yang diperlukan tersedia dan tidak terdapat file sementara yang tidak seharusnya diunggah ke GitHub.

Pemeriksaan difokuskan pada beberapa hal berikut:

1. Memastikan file utama aplikasi, yaitu `app/app.py` dan `app/requirements.txt`, tersedia.
2. Memastikan file dokumentasi `README.md` dan `JURNAL.md` tersedia.
3. Memastikan screenshot bukti pengujian lokal, konfigurasi Render, dan pengujian aplikasi live tersimpan di folder `bukti/`.
4. Memastikan folder virtual environment seperti `venv/` atau `.venv/` tidak ikut dimasukkan ke repository karena berisi dependensi lokal yang dapat diinstal kembali melalui `requirements.txt`.
5. Memastikan tidak terdapat file rahasia seperti `.env`, API key, atau password yang ikut terunggah.

### Bukti Audit Repository

Pemeriksaan dilakukan melalui Visual Studio Code dan Git untuk melihat struktur folder serta file yang akan dimasukkan ke repository.

![Bukti pemeriksaan struktur repository](bukti/anggota4-bukti-audit.png)

### Pengujian Aplikasi dari Browser Incognito

Selain memeriksa repository, aplikasi juga diuji melalui browser dalam mode Incognito. Pengujian ini dilakukan untuk memastikan aplikasi dapat diakses tanpa bergantung pada sesi login, cache, maupun cookie dari browser sebelumnya.

Hasil pengujian menunjukkan bahwa:

- Halaman utama `/` dapat diakses melalui URL publik Render.
- Halaman menampilkan informasi kelompok dan waktu server.
- Endpoint `/health` dapat diakses dan memberikan respons JSON dengan status `ok`.

Bukti pengujian:

![Halaman utama melalui browser Incognito](bukti/anggota4-incognito-index.png)

![Endpoint health melalui browser Incognito](bukti/anggota4-incognito-health.png)

### Kesimpulan Audit

Berdasarkan pemeriksaan repository dan pengujian browser Incognito, struktur submission telah diperiksa dari sisi kelengkapan file, dokumentasi, dan bukti pengujian. Pengujian Incognito juga memberikan verifikasi tambahan bahwa aplikasi dapat diakses melalui URL publik tanpa bergantung pada sesi browser sebelumnya.

Model *Shared Responsibility* membagi tanggung jawab antara penyedia cloud dan pengguna. Di IaaS, penyedia hanya mengurus perangkat keras, jaringan fisik, dan virtualisasi, sedangkan semua yang ada di dalam VM menjadi tanggung jawab pengguna. Di PaaS, garis pembaginya naik: platform juga mengurus sistem operasi, runtime, web server di depan aplikasi, jaringan publik, dan TLS. Yang tersisa untuk kami adalah kode, dependency, konfigurasi aplikasi, dan data.

Kolom IaaS menggambarkan yang harus kami kerjakan kalau aplikasi yang sama dideploy manual di VM seperti Tugas 11. Kolom PaaS menggambarkan yang benar-benar kami lakukan di Render pada tugas ini.

| Aspek | IaaS (VM, Tugas 11): siapa dan apa yang dikerjakan | PaaS (Render, Tugas 12): siapa dan apa yang dikerjakan | Bukti di tugas ini |
|---|---|---|---|
| Perangkat keras, data center, virtualisasi | Penyedia cloud | Platform | - |
| Ukuran mesin | **Kami** memilih tipe instance, vCPU, RAM, ukuran disk, dan image OS | **Kami** hanya memilih paket (Free: 0.1 CPU, 512 MB RAM). Mesin dan OS di baliknya tidak terlihat | `bukti/anggota2-render-config.png` |
| Instalasi OS dan patch keamanan | **Kami** menjalankan `apt update && apt upgrade`, memantau CVE kernel/OpenSSL, dan reboot bila perlu | **Platform**. Kami tidak punya akses ke OS, bahkan SSH tidak tersedia di tier Free | Dokumentasi Render: Free |
| Runtime Python | **Kami** memasang `python3`, `python3-venv`, `pip`, dan memperbarui versinya | **Platform** menyediakan Python (default 3.14 untuk service baru). Kami cukup mengunci versi lewat `PYTHON_VERSION` bila perlu | Catatan Anggota 1 di `JURNAL.md` |
| Dependency aplikasi | **Kami** membuat venv dan menjalankan `pip install -r requirements.txt` lewat SSH | **Kami** tetap menulis `requirements.txt`. **Platform** yang menjalankan build command di setiap deploy | Build command di dashboard |
| Web server dan process manager | **Kami** memasang gunicorn, membuat unit systemd supaya proses jalan lagi setelah crash atau reboot, dan biasanya memasang Nginx sebagai reverse proxy | **Kami** hanya menulis start command `gunicorn app:app --bind 0.0.0.0:$PORT`. **Platform** menjalankan proses, me-restart-nya, dan menyediakan proxy di depannya | L5: `server: cloudflare`, `x-render-origin-server: gunicorn` |
| Port dan firewall | **Kami** membuka port 22/80/443 di security group dan firewall OS (`ufw`), dan menutup sisanya | **Platform** menentukan port lewat `PORT` dan hanya meneruskan traffic publik ke port itu. Kami tidak mengatur firewall apa pun | Log Render: `Listening at: http://0.0.0.0:10000` |
| Alamat publik dan DNS | **Kami** memakai IP publik VM, atau membeli domain lalu membuat record A | **Platform** langsung memberi subdomain `komputasi-awan-dan-terdistribusi.onrender.com` | L1, L2 |
| TLS/HTTPS | **Kami** memasang Certbot, menerbitkan sertifikat Let's Encrypt, menjadwalkan renew sebelum 90 hari, dan mengatur redirect HTTP ke HTTPS di Nginx | **Platform**. Sertifikat diterbitkan dan diperbarui otomatis, HTTP dialihkan ke HTTPS | L3: `301` ke `https://`. L4: sertifikat Google Trust Services, valid sampai 17 Februari 2027 |
| Proses deploy | **Kami** masuk lewat SSH, `git pull`, memasang ulang dependency, lalu `systemctl restart` | **Platform** otomatis build dan deploy ulang setiap ada push ke folder `app/` | Konfigurasi Root Directory di dashboard |
| Log dan monitoring | **Kami** membaca `journalctl` atau log Nginx di VM, dan memasang monitoring sendiri | **Platform** menyediakan halaman Logs, Events, dan Metrics di dashboard | `bukti/bukti-deploy-berhasil.png` |
| Ketersediaan | **Kami** menjaga VM tetap menyala dan membayar selama VM berjalan | **Platform** menjalankan service, tetapi tier Free tidur setelah 15 menit. **Kami** yang bertanggung jawab membangunkannya sebelum penilaian | Prosedur di atas |
| Kode aplikasi dan keamanannya | **Kami** | **Kami**, tetap. Contohnya pemantauan advisory Flask 3.0.3 (CVE-2026-27205) dicatat Anggota 1 | `JURNAL.md` |
| Data dan rahasia (password, API key) | **Kami** | **Kami**, tetap. Rahasia disimpan sebagai environment variable di dashboard, bukan di repo. Filesystem service Free hilang setiap redeploy atau sleep, jadi data permanen butuh database terpisah | Dokumentasi Render: Free |
| Akun dan akses | **Kami** menjaga key SSH dan akun penyedia cloud | **Kami** menjaga akun GitHub dan Render (password kuat, 2FA), karena siapa pun yang memegang akun bisa mengubah atau menghapus service | - |

Ringkasnya, di PaaS kami tinggal mengurus kode, `requirements.txt`, build dan start command, rahasia aplikasi, akun, dan memastikan aplikasi bangun saat dinilai. OS, runtime, web server, port, DNS, dan TLS berpindah ke platform. Harganya, kami kehilangan kendali: tidak bisa SSH ke mesin, tidak bisa memasang paket OS sendiri, tidak memilih versi OpenSSL atau kernel, dan harus menerima batasan tier Free seperti sleep dan filesystem yang tidak permanen.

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
