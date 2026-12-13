# KIBAR Lite — Paket Backup Awal

Status: **SOURCE SNAPSHOT TERSIMPAN DAN DIVERIFIKASI**  
Tanggal pencatatan: 13 Desember 2026

## Identitas versi yang dikunci
- Deploy: https://6b1938029eb9b85ddb5db194--kibar-lite.netlify.app/
- Deploy ID: 6b1938029eb9b85ddb5db194
- Commit sumber aplikasi: c0aac700096b56222dc6aaeacdfd38d7fa4678df
- Repo: unto22unti29-sketch/kibar-lite
- PR: #6
- Cabang backup: backup/kibar-beta-pr6-20261213
- Commit cabang backup saat verifikasi: a9dc21c12e588ea8cf1b1333e02c3ca8fa79db7b

## Isi yang sudah diverifikasi
- Seluruh pohon source dari commit terpilih menjadi dasar cabang backup.
- Pemeriksaan Git tree lengkap: 23 entri, `truncated=false`.
- Halaman utama: `index.html` (145,154 bytes).
- Halaman petugas: `petugas/index.html` (16,482 bytes).
- Tiga file migrasi versi terpilih.
- Empat source Supabase Edge Functions aktif yang diambil dari proyek Supabase dan ditambahkan ke cabang backup.
- Manifest audit dan catatan pemulihan.

## Cara mengakses
Buka cabang backup di GitHub:
https://github.com/unto22unti29-sketch/kibar-lite/tree/backup/kibar-beta-pr6-20261213

## Batasan paket ini
Paket ini adalah **backup awal sisi source code di GitHub**, bukan full recovery archive dan belum berupa ZIP unduhan yang sudah diuji. Database/data, Auth, Storage, secrets, konfigurasi hosting lengkap, dan simulasi pemulihan belum termasuk. Jangan gunakan dokumen ini sebagai bukti bahwa sistem telah dapat dipulihkan di hosting baru.

## Aturan perlindungan
- Versi sumber 9 Desember tetap menjadi acuan.
- Tidak ada merge ke main.
- Tidak ada migrasi atau perubahan data produksi.
- Jangan menyimpan secret atau password di repository.
- KIBAR Lite tetap terpisah dari Sambel Kentir.
