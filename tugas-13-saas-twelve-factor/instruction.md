# 📘 Instruction — Tugas 13: SaaS & Twelve-Factor App

**Kelompok:** [Isi Nama Kelompok]  
**Target Selesai:** [Isi Tanggal, misal: H-2 sebelum deadline]  
**Fokus Utama:** Mengaudit pelanggaran prinsip **Twelve-Factor App** (Factor I: Codebase, Factor II: Dependencies, Factor III: Config) pada `app/bad_app.py`, membangun versi perbaikan `app/fixed_app.py` beserta `app/requirements.txt`, dan menyusun laporan audit lengkap.

---

## 👥 Pembagian Peran & Spesifikasi Tugas

| Nama Anggota | 💻 Tugas Coding / Konfigurasi (Wajib) | 🧪 Testing & Validasi | 📝 Analisis & Dokumentasi (README / AUDIT) |
| :--- | :--- | :--- | :--- |
| **Anggota 1** | `app/requirements.txt`: Deklarasi & penguncian versi dependency eksplisit (mis. `requests==...`). Pastikan `app/bad_app.py` **tidak diubah** (bukti *before*). | Uji instalasi `pip install -r app/requirements.txt` di virtualenv baru yang bersih untuk membuktikan isolasi dependency. | Mengisi temuan & perbaikan **Factor I (Codebase)** dan **Factor II (Dependencies)** di `AUDIT-TEMPLATE.md`. |
| **Anggota 2** | `app/fixed_app.py` (Bagian Config & Kredensial): Memindahkan kredensial & endpoint hardcoded (`DATABASE_URL`, `PAYMENT_API_KEY`, URL gateway) ke environment variable dengan validasi. | Uji eksekusi `fixed_app.py` dengan dan tanpa environment variable untuk memastikan validasi config bekerja tanpa hardcoded secret. | Mengisi **Temuan 1 & Perbaikan 1 (Factor III — Config)** di `AUDIT-TEMPLATE.md` + analisis bahaya hardcoded config. |
| **Anggota 3** | `app/fixed_app.py` (Bagian Path & Logging): Menghapus asumsi path lokal (`/Users/developer-a/...`), mengganti dengan path portabel via env var atau logging ke `stdout`. | Uji menjalankan `fixed_app.py` tanpa error `FileNotFoundError` di OS lokal, simpan screenshot bukti eksekusi ke `bukti/`. | Mengisi **Temuan 2 & Perbaikan 2 (Factor III — Path Lokal)** serta **Ringkasan Perubahan di `fixed_app.py`** di `AUDIT-TEMPLATE.md`. |
| **Anggota 4** | Audit perbandingan `bad_app.py` vs `fixed_app.py` (pastikan tidak ada kredensial asli maupun `venv/` ikut ter-commit). | Uji coba menjalankan `fixed_app.py` dengan dua set env var berbeda (simulasi *dev* vs *prod*) tanpa mengubah kode, simpan screenshot ke `bukti/`. | Menyusun ringkasan hasil audit di `README.md` + Lead Integrasi `AUDIT-TEMPLATE.md` & `JURNAL.md`. |

---

## 📋 Spesifikasi Detail Tugas Masing-Masing

### 👤 Anggota 1: Audit Codebase & Isolasi Dependencies
- **Tugas Coding:** Identifikasi seluruh library pihak ketiga yang diimpor `app/bad_app.py` (`requests`), lalu buat `app/requirements.txt` dengan versi terkunci (pinned version, misal `requests==2.32.3`). **Jangan mengubah `app/bad_app.py`** karena file tersebut wajib dipertahankan sebagai bukti *before*.
- **Tugas Testing:** Buat virtualenv baru yang kosong, jalankan `pip install -r app/requirements.txt`, dan pastikan impor `requests` berhasil tanpa bergantung pada paket global sistem.
- **Tugas Dokumentasi:** Lengkapi bagian **Factor I — Codebase** (termasuk evaluasi alur version control kelompok) dan **Factor II — Dependencies** di `AUDIT-TEMPLATE.md`.

### 👤 Anggota 2: Perbaikan Konfigurasi & Kredensial (`fixed_app.py`)
- **Tugas Coding:** Buat file baru `app/fixed_app.py` berdasarkan struktur `bad_app.py`. Pindahkan seluruh konfigurasi sensitif dan spesifik lingkungan (`DATABASE_URL`, `PAYMENT_API_KEY`, dan endpoint payment gateway) agar dibaca dari environment variable (`os.environ.get(...)`) disertai pengecekan/pesan error yang jelas jika variabel wajib belum diset.
- **Tugas Testing:** Uji menjalankan `fixed_app.py` saat env var belum diset (memastikan gagal secara terkendali) dan saat env var sudah diset (memastikan terbaca dengan benar).
- **Tugas Dokumentasi:** Lengkapi **Factor III — Config (Temuan 1 & Perbaikan 1)** di `AUDIT-TEMPLATE.md`. **Wajib jelaskan** mengapa menyimpan config di environment variable lebih aman dibanding hardcoded, lengkap dengan skenario konkret kebocoran jika kode ter-commit ke repo publik.

### 👤 Anggota 3: Perbaikan Path Lokal & Portabilitas (`fixed_app.py`)
- **Tugas Coding:** Lengkapi `app/fixed_app.py` dengan menghilangkan path absolut mesin developer (`LOG_PATH = "/Users/developer-a/foodgo/logs/app.log"`). Ganti agar `LOG_PATH` dapat dikonfigurasi lewat environment variable (dengan default yang portabel lintas OS atau menulis log ke `stdout` sesuai praktik Twelve-Factor).
- **Tugas Testing:** Jalankan `fixed_app.py` secara lokal dan buktikan fungsi logging berjalan tanpa error path di mesin Anda. Ambil screenshot output terminal dan simpan ke `bukti/`.
- **Tugas Dokumentasi:** Lengkapi **Factor III — Config (Temuan 2 & Perbaikan 2)** serta bagian **Ringkasan Perubahan di `fixed_app.py`** pada `AUDIT-TEMPLATE.md`.

### 👤 Anggota 4: Verifikasi Multi-Environment & Lead Integrator
- **Tugas Testing:** Jalankan `fixed_app.py` dengan dua konfigurasi environment variable berbeda (simulasi lingkungan *development* dan *production*) untuk membuktikan satu codebase yang sama dapat berjalan di berbagai lingkungan tanpa mengedit kode. Simpan screenshot bukti ke `bukti/`.
- **Tugas Dokumentasi:**
  1. Tulis ringkasan hasil audit dan perbaikan pada `README.md`.
  2. Lengkapi `JURNAL.md` (catat pelanggaran yang ditemukan pertama kali vs yang baru ketemu setelah diskusi kelompok, serta kendala saat membuat `fixed_app.py`).
  3. Menjadi *Lead Integrator*: Pastikan `bad_app.py` utuh, `fixed_app.py` + `requirements.txt` rapi, dan `AUDIT-TEMPLATE.md` terisi konsisten.
