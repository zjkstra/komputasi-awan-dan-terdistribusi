# Jurnal Proses — Tugas 14

## Hasil scan Gitleaks
- Temuan (jika ada) dan bagaimana ditindaklanjuti: scan riwayat commit (29 commit, semua branch) menemukan 1 kebocoran, yaitu `stripe-access-token` (`PAYMENT_API_KEY`) di `tugas-13-saas-twelve-factor/app/bad_app.py`. Kunci itu masuk lewat commit `5bdf092` dan masih ada di HEAD. Nilainya kredensial latihan dari Tugas 13, jadi tidak ada kunci yang dirotasi dan file tidak diubah. Pemeriksaan manual menemukan tiga kredensial lain yang lolos dari Gitleaks: `DATABASE_URL` di `bad_app.py`, kredensial default MinIO (`minioadmin`) di tugas 15, dan kredensial default RabbitMQ (`guest`) di tugas 4 dan 15. Rincian dan langkah untuk kredensial asli ada di README.md bagian "Hasil Bagian 1".

### Catatan proses Anggota 1 (20 Desember 2026)
- Gitleaks belum terpasang di laptop. Paket `gitleaks` tersedia di repo CachyOS, tapi `pacman` butuh sudo, jadi Gitleaks v8.30.1 dibangun dari source dengan `go install` ke `~/go/bin`. Karena dibangun tanpa flag versi, `gitleaks version` hanya mencetak "version is set by build process".
- Percobaan pertama dijalankan di salinan repo tanpa `.git`, sehingga perintah dari instruksi menghasilkan `0 commits scanned`. Di salinan itu scan sempat diulang dengan `--no-git`, lalu scan riwayat yang sebenarnya dijalankan di clone repo ini. Semua file di `bukti/` sekarang berasal dari scan di clone repo.
- Scan pertama tanpa `--redact` mencetak secret lengkap ke terminal. Setelah output itu disimpan ke `bukti/gitleaks-scan-output.txt`, scan berikutnya menemukan 3 kebocoran: dua di file bukti itu sendiri dan satu di `bad_app.py`. File bukti lama dihapus dan semua scan sesudahnya memakai `--redact`, jadi file di `bukti/` aman dipindai ulang oleh anggota lain atau oleh CI.
- Laporan Gitleaks menyebut baris 16, padahal di file sekarang kuncinya ada di baris 15. Penyebabnya commit `9091743`: judulnya "Remove hardcoded credentials...", tapi diff-nya hanya menghapus dua baris komentar. Judul commit tidak bisa dipakai sebagai bukti bahwa kredensial sudah dihapus; yang perlu dicek adalah diff-nya.
- Gitleaks hanya menangkap satu dari empat jenis kredensial yang ada di riwayat. Tiga sisanya ditemukan lewat `git log -p --all` dan `grep`.
- Gambar terminal di `bukti/gitleaks-scan-terminal.png` dibuat dengan merekam output memakai `script`, lalu dirender ke PNG dengan Chromium headless.

## Kendala setup GitHub Secrets/Actions
- ...

## Log Penggunaan AI (Level 2)

> Wajib diisi sesuai kebijakan Level 2 di [`../RUBRIK-UMUM.md`](../RUBRIK-UMUM.md). Tulis "Tidak memakai AI" pada baris pertama jika memang tidak dipakai. Hanya untuk brainstorming ide/outline — bukan untuk kode/analisis/teks akhir.

| Tanggal | Tool AI | Prompt yang diberikan | Ringkasan saran/ide AI | Bagaimana diolah jadi tulisan/kode sendiri |
|---|---|---|---|---|
| ... | ... | ... | ... | ... |
