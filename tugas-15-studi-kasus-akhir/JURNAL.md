# Jurnal Proses — Tugas 15

## Pemilihan konsep integrasi
- Konsep dari Tugas 1-7 yang diintegrasikan & alasannya: Message Queue (RabbitMQ) dari Tugas 4. Sensor dan storage bisa gagal di waktu yang berbeda. Dengan queue di tengah, sensor tetap bisa mengirim saat processor atau MinIO mati, dan data menunggu di queue sampai diproses. Alasan lengkapnya ada di README, bagian Anggota 1. (Anggota 1)

## Kendala end-to-end
- 20 Des 2026, `docker compose up -d` gagal dengan pesan `pull access denied for minio/minio, repository does not exist`. Image resmi MinIO sudah tidak ada di Docker Hub maupun quay.io. Kami ganti dengan `bitnamilegacy/minio:2025.5.24-debian-12-r5`, dan path volume ikut diubah ke `/bitnami/minio/data` karena image ini berjalan sebagai user non-root. (Anggota 1)
- Pada uji coba pertama `sensor_publisher.py`, log dari dua thread sensor sempat menempel di satu baris karena `print` dipanggil hampir bersamaan. Sekarang semua output lewat fungsi `log()` yang memakai `threading.Lock`. (Anggota 1)

## Skenario gangguan (consumer mati lalu nyala lagi)
- Hasil pengamatan: ...

## Refleksi Akhir Semester
- Bagian tersulit sepanjang semester: ...
- Bagaimana 15 tugas saling terhubung (dari sudut pandang kelompok kami): ...

## Log Penggunaan AI (Level 2)

> Wajib diisi sesuai kebijakan Level 2 di [`../RUBRIK-UMUM.md`](../RUBRIK-UMUM.md). Tulis "Tidak memakai AI" pada baris pertama jika memang tidak dipakai. Hanya untuk brainstorming ide/outline — bukan untuk kode/analisis/teks akhir.

| Tanggal | Tool AI | Prompt yang diberikan | Ringkasan saran/ide AI | Bagaimana diolah jadi tulisan/kode sendiri |
|---|---|---|---|---|
| ... | ... | ... | ... | ... |
