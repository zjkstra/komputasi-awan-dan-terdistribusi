# 📘 Instruction — Tugas 14: Keamanan Cloud

**Kelompok:** [Isi Nama Kelompok]  
**Target Selesai:** [Isi Tanggal, misal: H-2 sebelum deadline]  
**Fokus Utama:** Memindai kebocoran kredensial di riwayat Git menggunakan **Gitleaks**, mengimplementasikan **GitHub Secrets** pada GitHub Actions tanpa membocorkan plain text di log, serta menganalisis **Shared Responsibility Model** dan prinsip **Least Privilege (IAM)**.

---

## 👥 Pembagian Peran & Spesifikasi Tugas

| Nama Anggota | 💻 Tugas Coding / Konfigurasi (Wajib) | 🧪 Testing & Validasi | 📝 Analisis & Dokumentasi (README) |
| :--- | :--- | :--- | :--- |
| **Anggota 1** | **Secret Scanning**: Instalasi & eksekusi **Gitleaks** pada seluruh riwayat commit repo (`gitleaks detect ... --report-path tugas-14-keamanan-cloud/bukti/gitleaks-report.json`). | Verifikasi file `bukti/gitleaks-report.json` terbentuk, identifikasi seluruh temuan (termasuk contoh dari Tugas 13 `bad_app.py`), screenshot terminal scan ke `bukti/`. | Dokumentasi hasil scan Gitleaks, penjelasan temuan & tindak lanjutnya di `README.md` dan `JURNAL.md`. |
| **Anggota 2** | **GitHub Secrets & Workflow**: Membuat secret `DUMMY_API_KEY` di Settings repo dan melengkapi `# TODO 1` & `# TODO 2` di `.github/workflows/tugas-14-ci-example.yml`. | Jalankan workflow (push / manual trigger), buktikan nilai secret ter-mask (`***`) dan tidak tercetak plain text di log. Screenshot Settings Secrets & log Actions ke `bukti/`. | Penjelasan **mekanisme masking GitHub Actions** dan **keterbatasannya** (mis. bocor jika di-encode ulang) di `README.md` + kendala di `JURNAL.md`. |
| **Anggota 3** | Validasi konfigurasi `.gitignore` dan `.env.example` di folder `tugas-14-keamanan-cloud/` agar file rahasia (`.env`, `*.pem`, `*.key`) tidak pernah ter-commit. | Buat file `.env` dummy lokal sementara, jalankan `git status` untuk membuktikan `.env` terabaikan oleh Git, simpan screenshot bukti ke `bukti/`. | Analisis **Shared Responsibility Model** (tanggung jawab penyedia cloud vs pengguna pada kasus kebocoran *access key*) dan peran `.gitignore`. |
| **Anggota 4** | Audit keamanan akhir seluruh folder tugas (pastikan tidak ada kredensial asli atau file `.env` ikut ter-commit). | Verifikasi ulang tab GitHub Actions (status hijau/sukses) serta kelengkapan `gitleaks-report.json` dan seluruh screenshot di `bukti/`. | Analisis prinsip **Least Privilege dalam IAM** di `README.md` + Lead Integrasi `README.md` & `JURNAL.md`. |

---

## 📋 Spesifikasi Detail Tugas Masing-Masing

### 👤 Anggota 1: Pemindaian Kredensial dengan Gitleaks
- **Tugas Konfigurasi/Eksekusi:** Install **Gitleaks** secara lokal, lalu jalankan dari **root repositori**:
  ```bash
  gitleaks detect --source . --verbose --report-path tugas-14-keamanan-cloud/bukti/gitleaks-report.json
  ```
- **Tugas Testing:** Pastikan `tugas-14-keamanan-cloud/bukti/gitleaks-report.json` terisi. Periksa temuan yang muncul (termasuk kredensial latihan di `tugas-13-saas-twelve-factor/app/bad_app.py` maupun temuan lain bila ada). Ambil screenshot output terminal dan simpan di `bukti/`.
- **Tugas Dokumentasi:** Tulis ringkasan hasil scan Gitleaks dan cara tindak lanjut bila ditemukan kredensial asli (rotasi/revoke key + pembersihan riwayat Git) di `README.md` dan `JURNAL.md`.

### 👤 Anggota 2: Implementasi GitHub Secrets & GitHub Actions
- **Tugas Coding/Konfigurasi:**
  1. Di GitHub repo kelompok, buka **Settings → Secrets and variables → Actions**, lalu buat secret baru bernama `DUMMY_API_KEY` dengan nilai contoh (bukan kredensial asli).
  2. Buka `.github/workflows/tugas-14-ci-example.yml` (di root repo, bukan di dalam folder tugas 14) dan lengkapi `# TODO 1` & `# TODO 2` agar workflow menggunakan `$DUMMY_API_KEY` sebagai environment variable tanpa pernah menampilkan nilainya dalam bentuk plain text.
- **Tugas Testing:** Trigger workflow dari tab **Actions** (atau via push ke `tugas-14-keamanan-cloud/`). Pastikan log menampilkan masking (`***`) jika secret sempat terdeteksi dan job selesai sukses. Simpan screenshot halaman Settings Secrets (cukup nama secret) dan log workflow run ke `bukti/`.
- **Tugas Dokumentasi:** Jelaskan di `README.md` bagaimana GitHub otomatis melakukan *masking* pada secret di log Actions serta **keterbatasannya** (misalnya tetap bisa bocor apabila nilai secret di-encode/decode ulang seperti Base64 atau dipecah per karakter sebelum dicetak).

### 👤 Anggota 3: Analisis Shared Responsibility Model & `.gitignore`
- **Tugas Konfigurasi/Testing:** Tinjau `.gitignore` dan `.env.example` yang sudah disediakan di `tugas-14-keamanan-cloud/`. Uji secara lokal dengan membuat `.env` sementara lalu cek `git status` untuk membuktikan Git mengabaikan file tersebut (simpan screenshot ke `bukti/`, lalu hapus file `.env` dummy jika perlu).
- **Tugas Dokumentasi:** Tulis di `README.md`:
  1. Pemetaan **Shared Responsibility Model** pada skenario kebocoran *access key* di repo publik — bagian mana yang menjadi tanggung jawab **penyedia cloud** (keamanan infrastruktur fisik, layanan IAM, hypervisor) dan bagian mana yang menjadi tanggung jawab **pengguna/developer** (pengelolaan kunci akses, rotasi, keamanan kode/repo).
  2. Penjelasan mengapa file `.env` tidak boleh di-commit dan bagaimana `.gitignore` + `.env.example` mencegah kebocoran config (kaitkan dengan Tugas 13).

### 👤 Anggota 4: Analisis Least Privilege (IAM) & Lead Integrator
- **Tugas Audit & Testing:** Periksa ulang commit history dan isi folder `tugas-14-keamanan-cloud/` agar tidak ada kredensial asli yang bocor, pastikan workflow Actions berjalan sukses, dan semua file di `bukti/` lengkap.
- **Tugas Dokumentasi:**
  1. Jelaskan konsep **Least Privilege dalam IAM** di `README.md` — mengapa *access key* harus dibatasi hanya pada izin minimal yang dibutuhkan (mis. *read-only* pada satu bucket/resource) dibanding akses admin/root penuh, serta bagaimana prinsip ini memperkecil dampak (*blast radius*) jika kunci sempat bocor.
  2. Menjadi *Lead Integrator*: Gabungkan seluruh analisis ke `README.md`, rapikan `JURNAL.md`, dan pastikan seluruh tautan bukti valid.
