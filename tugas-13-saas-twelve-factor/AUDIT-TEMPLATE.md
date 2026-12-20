# Laporan Audit Twelve-Factor App — `bad_app.py`

**Kelompok:** [nama kelompok]

## Factor I — Codebase

**Temuan:**

1. `bad_app.py` menyimpan nilai yang pasti berbeda di tiap lingkungan langsung di dalam kode: `DATABASE_URL` menunjuk ke database `orders` di `db.internal.foodgo.com`, `PAYMENT_API_KEY` berawalan `sk_live_` (kunci produksi), dan `LOG_PATH` menunjuk ke `/Users/developer-a/foodgo/logs/app.log`. Akibatnya kode ini hanya cocok untuk satu deploy. Untuk menjalankannya di laptop anggota lain, di staging, atau di server lain, seseorang harus mengedit file ini dulu, dan setiap lingkungan berakhir dengan salinan kode yang sedikit berbeda. Factor I meminta satu aplikasi punya satu codebase untuk semua deploy, dengan perbedaan antar-deploy diatur dari luar kode.
2. `LOG_PATH` memuat nama pengguna laptop (`developer-a`), jadi kode ini ditulis untuk satu mesin. Kalau developer B ikut mengerjakan, ia harus mengganti path itu di salinannya sendiri, dan muncul dua versi kode yang bedanya hanya soal mesin.
3. Folder tugas ini (`tugas-13-saas-twelve-factor/`) belum berupa repository git: tidak ada folder `.git` dan belum ada `.gitignore`. Padahal beberapa anggota mengedit file yang sama. `fixed_app.py` dikerjakan Anggota 2 dan Anggota 3, sedangkan `AUDIT-TEMPLATE.md` diisi oleh semua anggota. Kalau perubahan dikirim lewat chat atau zip, mudah muncul salinan seperti `fixed_app_final2.py`, pekerjaan satu orang tertimpa yang lain, dan tidak ada catatan siapa mengubah apa. Tanpa `.gitignore`, folder `venv/` hasil uji atau file `.env` berisi kredensial juga bisa ikut ter-commit. Rubrik menilai commit history, dan tanpa repo bagian itu tidak bisa dibuktikan.

**Perbaikan:**

1. Semua nilai yang berbeda antar-lingkungan dipindahkan ke environment variable di `fixed_app.py` (rinciannya di Factor III). File `fixed_app.py` yang sama dipakai di laptop, staging, maupun produksi, dan yang diganti hanya nilai env var-nya. Anggota 4 mengujinya dengan dua set env var (dev dan prod) tanpa mengedit kode.
2. `bad_app.py` tidak diubah dan tetap menjadi bukti *before*. Setelah pekerjaan Anggota 1 selesai, tanggal modifikasinya masih 29 November 2026 dan hash SHA-256-nya `9463b0b53536105f166f5eaf0504c87accaae074701570cc39887cdd487055a3`. Lead Integrator bisa mencocokkan hash ini dengan `sha256sum app/bad_app.py` sebelum pengumpulan.
3. `.gitignore` sudah ditambahkan di root folder. Isinya `venv/`, `.venv/`, `venv-*/`, `.env`, `__pycache__/`, `*.pyc`, dan `*.log`, sehingga virtualenv, kredensial lokal, dan file log tidak masuk repo.
4. Alur version control kelompok yang harus diterapkan:
   - Folder ini dijadikan satu repository git (`git init`) dan di-push ke satu remote bersama. Semua anggota mengambil dan mengirim kode hanya lewat `git pull` dan `git push` ke repo itu.
   - Tiap anggota memakai branch sendiri, misalnya `anggota-1/requirements` atau `anggota-2/config`. Branch digabung ke `main` lewat pull request yang dicek Anggota 4 sebagai Lead Integrator.
   - Satu commit berisi satu perubahan dengan pesan yang menjelaskan isinya, contohnya `tambah requirements.txt dengan versi terkunci`.

## Factor II — Dependencies

**Temuan:**

`bad_app.py` mengimpor `requests` di baris 12. Hanya itu library pihak ketiga di file tersebut, dan library ini tidak dideklarasikan di mana pun: repo tidak punya `requirements.txt`, `pyproject.toml`, atau file dependency lain, dan versinya tidak dikunci. Kode menganggap `requests` sudah terpasang di sistem.

Di laptop Anggota 1 anggapan itu kebetulan benar. Python global (3.15.2) sudah punya `requests 2.34.2`, jadi `import requests` berhasil dan masalahnya tidak kelihatan. Di virtualenv baru yang kosong, impor yang sama langsung gagal dengan `ModuleNotFoundError: No module named 'requests'` (lihat `bukti/anggota1-uji-isolasi-dependency.txt`, langkah 2). Server produksi atau laptop anggota yang belum memasang `requests` akan gagal dengan cara yang sama.

Walaupun `requests` terpasang, masih ada dua masalah. Tanpa versi terkunci, tiap mesin bisa memasang versi yang berbeda: `pip install requests` hari ini memberi 2.34.2, tetapi beberapa bulan lagi bisa memberi versi lain dengan perilaku lain. Selain itu `requests` membutuhkan empat paket lain (`certifi`, `charset-normalizer`, `idna`, `urllib3`). Kalau hanya `requests` yang dikunci, versi keempat paket itu masih bisa berubah dari satu install ke install berikutnya.

**Perbaikan:**

Kami membuat `app/requirements.txt` yang mengunci versi `requests` dan keempat dependency transitifnya dengan `==`. Versi transitif diambil dari `pip freeze` setelah `requests==2.34.2` dipasang di virtualenv kosong.

```text
# Dependency aplikasi FoodGo (Twelve-Factor, Factor II).
# Semua versi dikunci dengan "==" supaya setiap deploy memasang paket yang sama.
# Install di virtualenv: pip install -r app/requirements.txt

# Dependency langsung: dipakai di bad_app.py / fixed_app.py (import requests)
requests==2.34.2

# Dependency transitif yang ditarik requests, ikut dikunci agar build reproducible
certifi==2026.11.20
charset-normalizer==3.5.3
idna==3.22
urllib3==2.8.1
```

Paket dipasang di virtualenv supaya aplikasi hanya melihat paket yang tercantum di file ini dan versinya tidak bentrok dengan proyek lain di mesin yang sama:

```bash
python3 -m venv venv
source venv/bin/activate        # Windows: venv\Scripts\activate
pip install -r app/requirements.txt
```

Folder `venv/` tidak di-commit karena sudah masuk `.gitignore`. Repo cukup menyimpan `requirements.txt`, dan siapa pun bisa membuat ulang lingkungan yang sama dari file itu.

Hasil uji di virtualenv baru pada 20 Desember 2026 (Linux, Python 3.15.2). Log lengkapnya ada di `bukti/anggota1-uji-isolasi-dependency.txt`.

| Langkah | Hasil |
| --- | --- |
| Buat venv baru (`include-system-site-packages = false`) | Isinya hanya `pip` |
| `import requests` sebelum install | Gagal, `ModuleNotFoundError` |
| `pip install -r app/requirements.txt` | 5 paket terpasang sesuai versi di file |
| `import requests` setelah install | Berhasil, versi 2.34.2, dimuat dari `venv-uji/lib/python3.15/site-packages/` |
| `pip check` | `No broken requirements found.` |
| `pip freeze` dibandingkan dengan `requirements.txt` | Sama persis |

Impor gagal sebelum install dan berhasil sesudahnya, jadi `requests` di venv itu berasal dari `requirements.txt` dan tidak terbawa dari Python global yang juga punya `requests 2.34.2`.

Versi di atas adalah versi terbaru saat pengujian. Kalau nanti perlu upgrade, ubah versinya di `requirements.txt`, uji ulang di venv baru, lalu commit perubahannya supaya semua deploy berpindah ke versi yang sama.

## Factor III — Config

**Temuan 1:** [kredensial/endpoint apa yang hardcoded?]
**Perbaikan 1:** [bagaimana caranya lewat environment variable]

**Temuan 2:** [path lokal apa yang hardcoded?]
**Perbaikan 2:** [...]

## Ringkasan Perubahan di `fixed_app.py`

[Daftar singkat semua perubahan dibanding `bad_app.py`]
