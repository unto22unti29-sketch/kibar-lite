# Aturan Layanan IB Ulang — Simulasi Codex 1.0

## Makna transaksi
Tombol IB pada kartu ternak berarti **catat pelayanan IB baru (IB ulang)**, bukan mengedit transaksi IB lama. Setiap kunjungan/pelayanan IB menghasilkan satu baris baru pada `inseminations`. Riwayat sebelumnya bersifat append-only dan tidak boleh ditimpa.

## Rumus nomor pelayanan
Untuk satu identitas ternak:
`nomor_ib_baru = jumlah_riwayat_ib_ternak + 1`

Urutan ditampilkan berdasarkan tanggal pelayanan menaik; jika tanggal sama, gunakan waktu pencatatan/ID sebagai pemecah seri yang stabil. Nomor adalah hasil hitung, bukan nomor yang dapat diketik petugas. Jangan mengubah tanggal transaksi lama untuk mengatur ulang nomor.

## Identitas ternak
Pada implementasi simulasi saat ini, pencocokan historis menggunakan gabungan nama ternak, nama peternak, kecamatan, desa, dan jenis indukan. Ini hanya heuristik simulasi. Data produksi harus memakai `animal_id` permanen sebagai foreign key; nama ternak tidak boleh menjadi identitas unik karena dapat sama.

## Data transaksi baru
Salin referensi identitas ternak dari hasil pencarian yang dipilih (identitas ditampilkan read-only), lalu simpan tanggal pelayanan, Bull, Batch, pembuat/petugas, dan ID transaksi baru. Validasi tanggal wajib, tidak boleh di masa depan, dan Bull/Batch wajib diisi. Batalkan form tidak boleh menulis apa pun.

## Integritas dan idempotensi produksi
Sebelum rilis produksi:
1. Tambahkan `animal_id` permanen dan migrasi pemetaan yang ditinjau manusia; jangan auto-merge ternak yang identitasnya ambigu.
2. Gunakan transaksi database untuk insert pelayanan + audit log.
3. Tambahkan `idempotency_key` unik per submit untuk mencegah double-tap/retry membuat transaksi ganda.
4. Terapkan constraint/index yang sesuai: FK `inseminations.animal_id`, unique idempotency key, serta indeks `(animal_id, ib_date, created_at)`.
5. Audit actor, timestamp, action, old/new values; jangan mengubah/menghapus transaksi lama melalui alur IB ulang.
6. RLS wajib memastikan petugas hanya menambah pelayanan pada ternak yang berada dalam cakupan tugasnya. Validasi di server/database, bukan UI saja.

## Hubungan dengan PKB dan kelahiran
PKB harus menunjuk ke transaksi IB spesifik yang diperiksa melalui `insemination_id`. Hasil POSITIF hanya boleh dicatat setelah pemeriksaan PKB nyata dan hasilnya dimasukkan petugas. Jangan otomatis membuat hasil POSITIF berdasarkan umur kalender atau nomor IB. Catatan kelahiran harus ditautkan ke rangkaian ternak dan transaksi/kehamilan yang benar.

## Batas perubahan
Aturan ini untuk cabang simulasi dan data sintetis. Jangan jalankan migrasi, mengubah Supabase produksi, mengubah scheduler, atau menyentuh baseline v7.0 tanpa persetujuan terpisah.