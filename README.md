# BakatApps – Aplikasi Presensi Karyawan

Presensi dengan selfie + GPS, izin/cuti, dan dashboard admin. Satu file HTML, data di Supabase (free), hosting GitHub Pages.

## Setup (±10 menit)

**1. Supabase**
1. Buat project di [supabase.com](https://supabase.com) (paket Free).
2. Buka **SQL Editor** → tempel seluruh isi `supabase_schema.sql` → **Run**.
3. Buka **Authentication → Providers → Email** → matikan **Confirm email** (agar karyawan langsung bisa masuk setelah daftar).
4. Buka **Project Settings → API** → salin **Project URL** dan **anon public key**.

**2. Isi konfigurasi**
Di `index.html`, ganti dua nilai ini:
```js
const CFG={url:'ISI_SUPABASE_URL',key:'ISI_SUPABASE_ANON_KEY'};
```
Kunci `anon` memang aman dipublikasikan, karena akses data dilindungi Row Level Security di `supabase_schema.sql`. Jangan pernah memakai kunci `service_role` di sini.

**3. Upload ke GitHub**
1. Buat repository baru, upload `index.html`, `supabase_schema.sql`, dan `README.md`.
2. **Settings → Pages → Branch: main / root → Save**.
3. Aplikasi aktif di `https://USERNAME.github.io/NAMA-REPO/`.
4. Di Supabase **Authentication → URL Configuration**, isi **Site URL** dengan alamat tersebut.

**4. Pemakaian pertama**
1. Buka aplikasi dan **Daftar**. Akun pertama otomatis menjadi **Admin**.
2. Tab **Admin → Kantor**: tekan *Pakai lokasi saya sekarang* saat berada di kantor, atur radius dan jam kerja, lalu simpan.
3. Bagikan link ke karyawan. Mereka mendaftar sendiri.

## Fitur
- Absen masuk/pulang dengan selfie dan validasi radius GPS
- Deteksi otomatis status Terlambat sesuai jam masuk
- Riwayat bulanan dan ringkasan kehadiran
- Pengajuan izin/cuti/sakit dan persetujuan admin
- Dashboard admin: presensi hari ini, kelola karyawan, pengaturan kantor, ekspor CSV
- Responsif untuk Android dan browser mobile (bisa ditambahkan ke layar utama lewat menu browser)

## Catatan
- Kamera dan GPS butuh **HTTPS**, sudah terpenuhi di GitHub Pages.
- Foto selfie dikompres (±15 KB) dan disimpan di tabel database, jadi aman untuk kuota free tier (500 MB).
- Validasi radius dijalankan di sisi aplikasi. Untuk anti-manipulasi lokasi yang lebih ketat, pindahkan validasi ke Supabase Edge Function.

Support Code by AndreGraf Creative
