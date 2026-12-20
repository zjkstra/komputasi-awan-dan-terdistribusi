# Tugas 14 (Pekan 14) — Keamanan Cloud

**Materi terkait:** Shared Responsibility Model, Identity & Access Management (IAM).

## Studi Kasus

Terjadi kebocoran data karena *access key* cloud (kredensial API) **ter-commit ke repositori GitHub publik**. Ini salah satu insiden keamanan cloud paling umum — bot pemindai otomatis di internet menemukan kredensial semacam ini **dalam hitungan menit** setelah ter-push ke repo publik.

## Tugas Kelompok

### Bagian 1 — Scan Repositori Sendiri (Wajib, Gratis, Cukup Laptop)

Gunakan **[Gitleaks](https://github.com/gitleaks/gitleaks)** (tool open-source gratis, jalan sepenuhnya lokal, tidak mengirim data kalian ke server manapun) untuk memindai **seluruh riwayat commit** repo fork kalian, mencari kredensial yang mungkin pernah ter-commit (termasuk dari tugas-tugas sebelumnya).

Instalasi (pilih sesuai OS, semua gratis):
```bash
# Mac (Homebrew)
brew install gitleaks

# Linux/Windows: download binary dari https://github.com/gitleaks/gitleaks/releases
```

Jalankan dari root repo kalian:
```bash
gitleaks detect --source . --verbose --report-path tugas-14-keamanan-cloud/bukti/gitleaks-report.json
```

- Jika ditemukan kredensial (termasuk yang sengaja dibuat contoh di Tugas 13 `bad_app.py` — itu memang ditaruh di sana **sebagai bahan latihan**, bukan kredensial asli), dokumentasikan temuannya.
- Simpan laporan (`gitleaks-report.json`) di folder `bukti/`.

### Bagian 2 — Praktik GitHub Secrets

1. Buat **GitHub Secret** di repo fork kalian (Settings → Secrets and variables → Actions), misalnya secret bernama `DUMMY_API_KEY` berisi nilai contoh (bukan kredensial asli).
2. Lengkapi `# TODO` di [`../.github/workflows/tugas-14-ci-example.yml`](../.github/workflows/tugas-14-ci-example.yml) — workflow GitHub Actions sederhana yang **memakai** secret tersebut sebagai environment variable saat berjalan, TANPA pernah menampilkan nilainya di log. **Catatan penting:** GitHub Actions hanya mengenali workflow yang berada di `.github/workflows/` pada **root repositori**, bukan di dalam folder tugas — karena itu file workflow-nya ditaruh di root, cukup dibatasi (`paths:`) agar hanya terpicu saat folder `tugas-14-keamanan-cloud/` berubah.
3. Jalankan workflow (push ke repo, atau trigger manual di tab Actions), tunjukkan di log bahwa secret tidak pernah tercetak dalam bentuk plain text (GitHub otomatis mask nilai secret di log — buktikan ini).
4. Screenshot halaman Settings → Secrets (tanpa membuka nilai secret-nya, cukup nama secretnya) dan log run workflow, simpan di `bukti/`.

### Bagian 3 — Analisis Shared Responsibility Model

Tulis di `README.md`:
1. Dalam kebocoran *access key* di skenario ini, bagian mana yang jadi **tanggung jawab penyedia cloud** dan bagian mana yang jadi **tanggung jawab pengguna** (developer)? Gunakan kerangka *Shared Responsibility Model*.
2. Kaitkan dengan `.gitignore` — jelaskan kenapa file `.env` (berisi config asli, ingat Tugas 13) **tidak boleh** ikut ter-commit, dan bagaimana `.gitignore` mencegah ini (lihat contoh di `.gitignore` folder ini).
3. Jelaskan konsep **least privilege** dalam IAM — kenapa access key sebaiknya dibatasi izinnya (mis. hanya bisa baca, tidak bisa hapus) dibanding memberi akses penuh (admin/root) ke semua service.

## Struktur Submission

```
tugas-14-keamanan-cloud/
├── README.md                          # Analisis Shared Responsibility Model + Least Privilege
├── JURNAL.md
├── .gitignore                          # Sudah disediakan sebagai contoh
├── .env.example                        # Template config (nilai asli TIDAK PERNAH di-commit)
└── bukti/
    ├── gitleaks-report.json
    └── (screenshot GitHub Secrets settings, log workflow run)

# Catatan: file workflow-nya ada di root repo, BUKAN di folder ini:
# .github/workflows/tugas-14-ci-example.yml   # Lengkapi TODO di sini
```

## Rubrik Penilaian (Tugas 14)

| Komponen | Bobot | Kriteria |
|---|---|---|
| Hasil scan Gitleaks & dokumentasinya | 25% | Laporan lengkap, temuan (jika ada) dijelaskan |
| Implementasi GitHub Secrets & workflow | 30% | Secret dipakai benar, tidak pernah tercetak plain text di log |
| Analisis Shared Responsibility Model | 30% | Pemetaan tanggung jawab spesifik ke skenario kebocoran, bukan definisi umum |
| Proses & kontribusi kelompok | 15% | `JURNAL.md`, commit history |

## Batasan Penggunaan AI (Level 2)

Kebijakan **Level 2 (AI Assisted Idea Generation & Structuring)** berlaku — lihat [`../RUBRIK-UMUM.md`](../RUBRIK-UMUM.md). Boleh bertanya ke AI gambaran umum Shared Responsibility Model/IAM untuk brainstorming; **tidak boleh** meminta AI menuliskan isi `# TODO` di workflow atau analisis akhir. Catat pemakaian AI di "Log Penggunaan AI" pada `JURNAL.md`.

- `README.md` wajib menjelaskan mengapa GitHub bisa otomatis mem-mask nilai secret di log Actions (apa mekanismenya, dan apa keterbatasannya — mis. tetap bisa bocor jika secret di-decode/encode ulang dalam log).

## Hasil Bagian 1: scan Gitleaks (Anggota 1)

Scan dijalankan pada 20 Desember 2026 dengan Gitleaks v8.30.1, dari root repositori:

```bash
gitleaks detect --source . --redact --verbose --report-path tugas-14-keamanan-cloud/bukti/gitleaks-report.json
```

Perintahnya sama dengan instruksi, ditambah `--redact` supaya nilai secret tercetak sebagai `REDACTED` di terminal dan di laporan. Tanpa opsi ini, log yang disimpan ke `bukti/` ikut berisi secret lengkap, dan scan berikutnya menandai file bukti itu sendiri sebagai kebocoran. Hal ini sempat terjadi pada percobaan pertama (catatannya ada di JURNAL.md).

### Cakupan scan

Gitleaks membaca riwayat lewat `git log --all`, jadi semua branch di clone ikut dipindai: `main`, `origin/main`, `upstream/main`, dan `upstream/aldo`. Gitleaks melaporkan `29 commits scanned`, sedikit di bawah 33 commit yang dihitung `git rev-list --all --count`. Merge commit, misalnya, tidak ikut dipindai karena `git log -p` tidak menampilkan diff untuk merge.

Working tree juga dipindai dengan `--no-git` untuk menangkap perubahan yang belum di-commit, termasuk perubahan anggota lain di folder tugas 12, 13, dan 15 saat scan dilakukan. Hasilnya sama: hanya `bad_app.py`.

### Temuan Gitleaks

| No | Rule | File | Commit | Isi | Status |
|---|---|---|---|---|---|
| 1 | `stripe-access-token` | `tugas-13-saas-twelve-factor/app/bad_app.py` (baris 16 di commit asal, baris 15 di HEAD) | `5bdf092`, 16 Juli 2026 | `PAYMENT_API_KEY = "sk_live_4f9a..."`, entropi 4,33 | Kredensial latihan dari Tugas 13, bukan kunci asli |

Gitleaks menandai nilai ini karena polanya sama dengan secret key Stripe mode live: awalan `sk_live_` diikuti 32 karakter acak. Kalau kunci seperti ini asli, siapa pun yang memegangnya bisa membuat transaksi dan membaca data pembayaran atas nama akun pemiliknya.

Kunci ini masuk lewat commit `5bdf092` dan masih ada di HEAD. Commit `9091743` berjudul "Remove hardcoded credentials and local log path comments in bad_app.py", tapi diff-nya hanya menghapus dua baris komentar di atas kredensial, sehingga nomor barisnya bergeser dari 16 ke 15. Gitleaks hanya memeriksa baris yang ditambahkan di tiap commit, jadi kunci yang sama dilaporkan sekali, di commit yang pertama kali menambahkannya. Commit `5bdf092` sudah ada di `origin/main`, `upstream/main`, dan `upstream/aldo`, sehingga nilainya ikut tersimpan di repo GitHub kelompok maupun repo upstream.

### Temuan manual yang tidak ditandai Gitleaks

Riwayat commit juga diperiksa manual dengan `git log -p --all` dan `grep` untuk pola password, secret, API key, token, URL berisi password, access key AWS (`AKIA...`), dan private key. Hasilnya:

| File | Isi | Penilaian |
|---|---|---|
| `tugas-13-saas-twelve-factor/app/bad_app.py` baris 14 | `DATABASE_URL` berisi user `admin` dan password `SuperSecret123` di connection string PostgreSQL | Kredensial latihan, sama seperti temuan Gitleaks |
| `tugas-15-studi-kasus-akhir/docker-compose.yml` dan `tugas-15-studi-kasus-akhir/processor/consumer_to_storage.py` baris 17 dan 18 | `minioadmin` sebagai user dan password MinIO | Kredensial default MinIO untuk prototipe lokal |
| `tugas-04-rpc-message-queue/mq/docker-compose.yml` baris 10 dan 11, dan `tugas-15-studi-kasus-akhir/docker-compose.yml` | `guest` sebagai user dan password RabbitMQ | Kredensial default RabbitMQ untuk prototipe lokal |

`DATABASE_URL` lolos karena tidak satu pun aturan bawaan Gitleaks v8.30.1 cocok dengan baris itu. Aturan `generic-api-key` mencari kata seperti key, token, secret, atau password pada nama variabel, sedangkan nama variabelnya `DATABASE_URL`. Kredensial MinIO dan RabbitMQ lolos karena nilainya pendek dan tidak acak, sehingga entropinya di bawah batas Gitleaks. Nilai default ini tercantum di dokumentasi resmi kedua aplikasi, jadi tidak ada rahasia baru yang bocor. Risikonya muncul kalau `docker-compose.yml` dipakai apa adanya di server dengan port terbuka, karena siapa pun bisa masuk ke dashboard dengan kredensial default. Untuk pemakaian di luar laptop, nilainya sebaiknya dipindah ke `.env` (dibaca compose lewat `${MINIO_ROOT_PASSWORD}`) dan diganti password acak.

Hasil grep lainnya bukan kredensial: `isi-nilai-asli-di-sini` di `.env.example` hanya placeholder, dan `${{ secrets.DUMMY_API_KEY }}` di workflow hanya referensi ke GitHub Secrets.

Laporan Gitleaks yang bersih karena itu belum cukup untuk menyatakan repo bebas kredensial. Connection string dan password yang tidak acak tetap perlu diperiksa manual.

### Tindak lanjut

Temuan di `bad_app.py` tidak perlu dirotasi karena nilainya contoh, dan file itu dibiarkan apa adanya karena menjadi bukti "before" untuk audit Tugas 13. Kalau nanti Gitleaks dipasang di CI, fingerprint temuan ini bisa dicatat di `.gitleaksignore` di root repo supaya scan tidak gagal terus karena temuan yang sudah diketahui:

```
5bdf092f9d6d7fc84410907a34d7786e34d24132:tugas-13-saas-twelve-factor/app/bad_app.py:stripe-access-token:16
```

Kalau yang ditemukan kredensial asli, urutannya seperti ini:

1. Cabut (revoke) atau rotasi kunci di penyedia layanannya saat itu juga, misalnya roll API key di dashboard Stripe atau nonaktifkan access key di IAM. Kunci yang sudah ter-push ke repo publik harus dianggap sudah diketahui orang lain, dan menghapusnya dari Git tidak membatalkan kunci itu.
2. Periksa log di sisi penyedia (riwayat transaksi, CloudTrail, atau log akses) untuk melihat apakah kunci sempat dipakai pihak lain selama terekspos.
3. Simpan kunci baru di environment variable atau secret manager, misalnya GitHub Secrets untuk workflow Actions dan `.env` lokal yang masuk `.gitignore`. Kode diubah agar membaca nilai dari sana.
4. Bersihkan riwayat Git dengan `git filter-repo`. Untuk menghapus satu file dari seluruh riwayat: `git filter-repo --invert-paths --path path/ke/.env`. Untuk mengganti nilainya saja: `git filter-repo --replace-text ganti.txt`, dengan `ganti.txt` berisi baris `NILAI_LAMA==>REDACTED`. Setelah itu lakukan force push, minta anggota lain clone ulang, dan hubungi GitHub Support kalau commit lama masih bisa dibuka lewat cache atau pull request. Di repo ini commit yang memuat kunci juga ada di `upstream`, jadi pemilik repo upstream harus ikut membersihkan riwayatnya. Fork dan clone milik orang lain tetap menyimpan salinan lama, jadi langkah 1 tidak bisa dilewati.
5. Jalankan Gitleaks lagi untuk memastikan riwayat sudah bersih, lalu pasang Gitleaks sebagai pre-commit hook atau job CI supaya kebocoran berikutnya tertangkap sebelum sampai ke GitHub.

### Bukti

- [`bukti/gitleaks-report.json`](bukti/gitleaks-report.json): laporan JSON scan riwayat commit, berisi 1 temuan lengkap dengan hash commit, author, dan tanggal. Nilai secret sudah di-redact.
- [`bukti/gitleaks-scan-output.txt`](bukti/gitleaks-scan-output.txt): output terminal lengkap, berisi jumlah commit, scan riwayat, dan scan working tree.
- [`bukti/gitleaks-scan-terminal.png`](bukti/gitleaks-scan-terminal.png): gambar output terminal yang sama, dirender dari rekaman `script`.

## Hasil Bagian 2: GitHub Secrets dan workflow Actions (Anggota 2)

### Implementasi workflow

Workflow di [`.github/workflows/tugas-14-ci-example.yml`](../.github/workflows/tugas-14-ci-example.yml) dilengkapi agar menerima secret `DUMMY_API_KEY` dari pengaturan repositori melalui blok `env:` (`DUMMY_API_KEY: ${{ secrets.DUMMY_API_KEY }}`). Workflow ini terpicu otomatis saat ada perubahan di folder `tugas-14-keamanan-cloud/` atau dapat dijalankan manual melalui `workflow_dispatch` di tab Actions.

Langkah yang dijalankan pada job `demo-secret-usage`:

1. Memeriksa apakah `$DUMMY_API_KEY` sudah terisi. Jika kosong, job langsung berhenti dengan kode keluar `1` dan menampilkan pesan bahwa secret belum diatur di Settings.
2. Menghitung panjang karakter API key (`${#DUMMY_API_KEY}`) dan 12 karakter pertama hash SHA-256-nya sebagai verifikasi bahwa nilai secret benar-benar masuk ke runner tanpa menampilkan nilai aslinya.
3. Mengirim simulasi HTTP request menggunakan `curl` dengan header `X-Dummy-Key: $DUMMY_API_KEY` dan hanya mencetak kode status HTTP.
4. Menjalankan uji masking (`echo "Uji masking log GitHub Actions: $DUMMY_API_KEY"`) untuk memastikan runner otomatis mengganti nilai secret dengan `***` sebelum log ditulis.

### Mekanisme masking GitHub Actions dan keterbatasannya

GitHub Actions menyimpan secret dalam bentuk terenkripsi (libsodium) dan baru mendekripsinya di dalam runner ketika job berjalan. Sebelum langkah job dimulai, runner mendaftarkan nilai seluruh secret yang dirujuk oleh workflow ke filter log internalnya. Setiap baris output stdout dan stderr yang melewati runner akan dipindai terhadap kecocokan string dengan daftar secret tersebut; jika ditemukan kecocokan persis, runner langsung menggantinya dengan `***` sebelum mengirim log ke server GitHub.

Mekanisme ini merupakan lapisan pengaman tambahan, bukan jaminan mutlak, karena memiliki beberapa keterbatasan:

1. **Transformasi atau encoding ulang:** Filter masking hanya mencocokkan nilai mentah secret. Jika skrip melakukan encoding ulang (misalnya `echo "$DUMMY_API_KEY" | base64`), membalik urutan huruf, atau mencetaknya dalam format hex/URL-encoded, string hasil transformasi tidak cocok dengan nilai asli sehingga lolos ke log dalam bentuk yang mudah didekode kembali.
2. **Pemecahan karakter (substring):** Jika skrip memecah secret menjadi potongan kecil (misalnya menyisipkan spasi di antara tiap karakter atau mencetak separuh bagian saja), filter tidak mengenalinya sebagai secret utuh dan teks tetap tampil di log.
3. **Secret terstruktur (JSON atau multiline):** Untuk secret berupa objek JSON atau kunci multi-baris, nilai yang didaftarkan adalah string utuh. Jika skrip hanya mencetak satu field di dalam JSON tersebut, field itu bisa lolos dari filter masking.
4. **Kebocoran lewat jalur di luar log:** Masking hanya berlaku pada log konsol. Jika skrip menulis nilai secret ke file artefak build, mengirimkannya ke endpoint eksternal yang tidak tepercaya, atau mencetaknya ke komentar pull request, nilai secret tetap bocor.

Karena keterbatasan tersebut, praktik terbaiknya adalah tidak pernah mencoba mencetak secret ke log, hanya meneruskan secret ke step yang benar-benar membutuhkannya, dan tetap memvalidasi seluruh kode workflow sebelum di-merge.
