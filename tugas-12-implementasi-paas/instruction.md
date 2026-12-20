# 📘 Instruction — Tugas 12: Implementasi PaaS

**Kelompok:** [Isi Nama Kelompok]  
**Target Selesai:** [Isi Tanggal, misal: H-2 sebelum deadline]  
**Fokus Utama:** Melengkapi aplikasi web Flask sederhana, men-deploy aplikasi ke platform PaaS gratis tanpa kartu kredit (Render / PythonAnywhere) hingga aktif publik, serta menganalisis perbandingan tanggung jawab PaaS vs IaaS.

---

## 👥 Pembagian Peran & Spesifikasi Tugas

| Nama Anggota | 💻 Tugas Coding / Konfigurasi (Wajib) | 🧪 Testing & Validasi | 📝 Analisis & Dokumentasi (README) |
| :--- | :--- | :--- | :--- |
| **Anggota 1** | `app/app.py`: Melengkapi `NAMA_KELOMPOK`, route `/` (info kelompok & waktu server), dan route `/health` (JSON status sehat) serta memeriksa `app/requirements.txt`. | Uji aplikasi secara lokal via virtual environment (`python app.py`), validasi endpoint `/` dan `/health`, ambil screenshot bukti uji lokal. | Penjelasan singkat kode aplikasi Flask dan peran pembacaan environment variable `PORT` pada platform PaaS. |
| **Anggota 2** | **Deployment PaaS**: Membuat akun gratis (Render / PythonAnywhere), menghubungkan repo GitHub, mengatur *Root Directory*, *Build Command*, dan *Start Command* (`gunicorn`). | Eksekusi deploy hingga status *Live*, catat error build/start yang ditemui (jika ada), simpan screenshot dashboard konfigurasi & build log ke `bukti/`. | Dokumentasi platform pilihan, langkah konfigurasi dashboard di `JURNAL.md`, dan pencantuman link aplikasi aktif di `README.md`. |
| **Anggota 3** | Menyiapkan perintah verifikasi endpoint publik (`curl` / pengecekan HTTPS) dan prosedur *wake-up* agar aplikasi tidak *sleep* saat penilaian. | Uji akses URL publik (`/` dan `/health`) dari browser & terminal, verifikasi HTTPS otomatis, simpan screenshot aplikasi live ke `bukti/`. | **Tabel perbandingan tanggung jawab pengguna vs platform PaaS** (kaitkan ke *Shared Responsibility* & bandingkan dengan IaaS Tugas 11). |
| **Anggota 4** | Audit kebersihan repo (pastikan `venv/` tidak ter-commit) dan memastikan seluruh struktur submission & file `bukti/` lengkap. | Validasi ulang link publik dari perangkat/jaringan berbeda (atau mode incognito) untuk memastikan bisa diakses dosen tanpa login. | Analisis **keterbatasan PaaS** (mis. butuh library/driver OS khusus → kapan IaaS Tugas 11 lebih tepat) + Lead Integrasi `README.md` & `JURNAL.md`. |

---

## 📋 Spesifikasi Detail Tugas Masing-Masing

### 👤 Anggota 1: Pengembangan Aplikasi Flask & Uji Lokal
- **Tugas Coding:** Buka `app/app.py`. Isi `NAMA_KELOMPOK`, lengkapi `# TODO 1` pada route `/` untuk menampilkan nama kelompok beserta waktu server (`datetime.datetime.now()`), dan lengkapi `# TODO 2` pada route `/health` untuk mengembalikan JSON `{"status": "ok", "timestamp": ...}`. Pastikan `app/requirements.txt` mencantumkan `flask` dan `gunicorn`.
- **Tugas Testing:** Buat virtualenv lokal, jalankan `pip install -r app/requirements.txt` dan `python app/app.py`. Uji `http://localhost:5000/` dan `http://localhost:5000/health` lalu simpan screenshot hasil uji lokal ke `bukti/`.
- **Tugas Dokumentasi:** Tulis penjelasan ringkas alur aplikasi Flask dan mengapa aplikasi harus membaca `PORT` dari environment variable (`os.environ.get("PORT", 5000)`) agar kompatibel dengan PaaS.

### 👤 Anggota 2: Konfigurasi & Deployment ke Platform PaaS
- **Tugas Konfigurasi:** Pilih platform PaaS gratis tanpa kartu kredit (**Render** atau **PythonAnywhere**). Hubungkan repositori GitHub kelompok, lalu atur konfigurasi deploy (misalnya di Render: *Root Directory* `tugas-12-implementasi-paas/app`, *Build Command* `pip install -r requirements.txt`, *Start Command* `gunicorn app:app --bind 0.0.0.0:$PORT`).
- **Tugas Testing:** Jalankan proses deploy sampai aplikasi berstatus *Live*. Ambil screenshot tiap langkah penting di dashboard (pengaturan service, build log sukses) dan simpan di `bukti/`.
- **Tugas Dokumentasi:** Catat di `JURNAL.md` platform yang dipilih, rincian konfigurasi dashboard (bukan sekadar "klik deploy"), serta kendala/error yang muncul beserta solusinya. Cantumkan link aplikasi aktif di `README.md`.

### 👤 Anggota 3: Verifikasi Live & Analisis PaaS vs IaaS
- **Tugas Konfigurasi/Testing:** Akses link publik aplikasi di browser (`/` dan `/health`) serta lewat terminal (`curl`). Pastikan TLS/HTTPS berjalan otomatis tanpa konfigurasi sertifikat manual. Simpan screenshot tampilan browser aplikasi live ke `bukti/`.
- **Tugas Dokumentasi:** Buat **tabel perbandingan tanggung jawab kalian vs tanggung jawab platform PaaS** di `README.md` — jabarkan hal-hal yang tidak perlu lagi diurus sendiri dibanding IaaS Tugas 11 (OS patching, instalasi web server, konfigurasi port/firewall, TLS/HTTPS otomatis).

### 👤 Anggota 4: Analisis Keterbatasan PaaS & Lead Integrator
- **Tugas Testing & Audit:** Cek ulang aksesibilitas link publik dari mode incognito / perangkat lain dan pastikan tidak ada folder `venv/` atau file sampah ikut ter-commit. Pastikan aplikasi siap diakses saat jadwal penilaian (ketahui cara membangunkannya jika masuk mode *sleep* di free tier).
- **Tugas Dokumentasi:**
  1. Tulis analisis di `README.md` tentang apa yang terjadi jika aplikasi membutuhkan **library sistem operasi khusus** atau driver kustom yang tidak didukung PaaS — jelaskan kapan IaaS/kontainer kustom (Tugas 11) lebih tepat dibanding PaaS.
  2. Menjadi *Lead Integrator*: Gabungkan seluruh bagian ke `README.md`, lengkapi `JURNAL.md`, dan pastikan semua screenshot di `bukti/` tertaut dengan benar.
