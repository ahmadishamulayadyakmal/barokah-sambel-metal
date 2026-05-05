# BRIEFING: Barokah Keuangan App — untuk Claude Code
# Simpan file ini, baca dulu sebelum mulai sesi Claude Code

## ════════════════════════════════════════════════
## KONTEKS PROYEK
## ════════════════════════════════════════════════

Nama bisnis  : Restoran Barokah
Jenis        : Aplikasi pencatatan keuangan multi-outlet
Outlet       : Semeru, Bung Tomo, Raung
Data awal    : private transaksi (private date range) dari Excel

## ════════════════════════════════════════════════
## KREDENSIAL SUPABASE (JANGAN DISEBARKAN)
## ════════════════════════════════════════════════

Project ID   : uxbmqmrqxuloquzpbvfn
Project URL  : https://uxbmqmrqxuloquzpbvfn.supabase.co
Publishable  : sb_publishable_MKJ5c-9OWpwhXyYrbWh0Cg_qtggQzBN
API REST URL : https://uxbmqmrqxuloquzpbvfn.supabase.co/rest/v1/

CATATAN: Publishable key = pengganti "anon key" di Supabase versi baru.
Aman dipakai di frontend/browser. JANGAN gunakan secret key di frontend.

## ════════════════════════════════════════════════
## FILE YANG SUDAH DISIAPKAN
## ════════════════════════════════════════════════

01_setup_database.sql  → Buat semua tabel, index, RLS policy, views
02_import_data.sql     → Import private transaksi dari Excel
barokah_app.html       → Prototype UI lengkap (dashboard + form kasir)
transaksi_seed.json    → Data transaksi dalam format JSON (backup)

## ════════════════════════════════════════════════
## STRUKTUR DATABASE (sudah ada di 01_setup_database.sql)
## ════════════════════════════════════════════════

Tabel utama:
- transaksi     : id, tanggal, outlet, jenis, channel, kategori,
                  metode_bayar, deskripsi, qty, jumlah, catatan, created_at
- outlets       : id, nama, warna, aktif
- ref_channel   : id, nama, aktif
- ref_kategori  : id, nama, aktif

Views (sudah dibuat):
- v_ringkasan_bulanan     : total pemasukan/pengeluaran/laba per bulan per outlet
- v_pemasukan_channel     : breakdown pemasukan per channel per bulan
- v_pengeluaran_kategori  : breakdown pengeluaran per kategori per bulan

Data referensi:
- Outlet    : Semeru (#c8f135), Bung Tomo (#3af0a2), Raung (#f0a23a)
- Channel   : Cash, Gojek, Grab, Shopee, QRIS
- Kategori  : Bahan Baku, Beban Operasional, Beban Pemeliharaan,
              Beban Administrasi, Prive, Pembelian Aset, Lain-lain
- Metode    : Cash, Transfer

## ════════════════════════════════════════════════
## FITUR YANG DIBUTUHKAN
## ════════════════════════════════════════════════

[PRIORITAS 1 — MVP]
✅ Form input transaksi → simpan ke Supabase (realtime)
✅ Dashboard: KPI cards, bar chart tren bulanan, donut chart channel
✅ Filter per outlet dan per bulan
✅ Tabel transaksi terbaru (realtime update)
✅ Mobile-friendly (kasir input dari HP)

[PRIORITAS 2 — Setelah MVP jalan]
⬜ Login sederhana per outlet (password kasir)
⬜ Laporan PDF bulanan (ekspor 1 klik)
⬜ Notifikasi jika pengeluaran melebihi target
⬜ Grafik perbandingan antar outlet

## ════════════════════════════════════════════════
## TECH STACK YANG DIREKOMENDASIKAN
## ════════════════════════════════════════════════

Frontend : Next.js 14 (App Router) atau Vite + Vanilla JS (lebih simple)
Database : Supabase (PostgreSQL + realtime)
Styling  : Tailwind CSS
Deploy   : Vercel (gratis)
Charts   : Chart.js atau Recharts

ALTERNATIF LEBIH SIMPLE (tanpa framework):
Bisa langsung HTML + Vanilla JS + Supabase JS SDK
(file barokah_app.html sudah 80% jadi, tinggal connect ke Supabase)

## ════════════════════════════════════════════════
## PROMPT UNTUK CLAUDE CODE — PASTE INI PERTAMA KALI
## ════════════════════════════════════════════════

---MULAI PROMPT---

Saya punya proyek aplikasi keuangan untuk Restoran Barokah (3 outlet).
Semua file ada di folder ini. Tolong baca BRIEFING.md dulu sebelum mulai.

TUGAS UTAMA:
Koneksikan aplikasi web yang sudah ada (barokah_app.html) ke Supabase
supaya data transaksi tersimpan permanen dan dashboard update realtime.

LANGKAH YANG DIMINTA:

1. SETUP DATABASE SUPABASE
   - Buka file 01_setup_database.sql dan jelaskan isinya ke saya
   - Minta saya paste ke Supabase SQL Editor dan konfirmasi setelah selesai
   - Setelah tabel dibuat, minta saya jalankan 02_import_data.sql untuk
     import private transaksi historis

2. KONEKSIKAN FRONTEND KE SUPABASE
   - Ambil file barokah_app.html sebagai base
   - Integrasikan Supabase JS SDK (via CDN, tidak perlu npm)
   - Credentials:
     URL: https://uxbmqmrqxuloquzpbvfn.supabase.co
     Key: sb_publishable_MKJ5c-9OWpwhXyYrbWh0Cg_qtggQzBN
   - Form input → INSERT ke tabel transaksi di Supabase
   - Dashboard KPI → SELECT dari v_ringkasan_bulanan
   - Tabel transaksi → realtime subscription (Supabase Realtime)
   - Chart channel → SELECT dari v_pemasukan_channel
   - Chart kategori → SELECT dari v_pengeluaran_kategori

3. FITUR FILTER
   - Filter bulan: dropdown bulan yang ada di database
   - Filter outlet: Semua / Semeru / Bung Tomo / Raung
   - Semua chart dan KPI update saat filter berubah

4. OUTPUT
   - Satu file HTML final (barokah_app_live.html) yang bisa dibuka
     langsung di browser tanpa server — semua via Supabase REST API
   - Atau jika lebih baik pakai Next.js, setup proyeknya dan deploy ke Vercel

CATATAN PENTING:
- Desain UI sudah ada di barokah_app.html — JANGAN ubah tampilannya,
  hanya ganti data hardcode menjadi data dari Supabase
- Prioritaskan yang bisa jalan dulu (MVP), fitur tambahan belakangan
- Kalau ada error Supabase, tunjukkan pesan error lengkapnya ke saya

---AKHIR PROMPT---

## ════════════════════════════════════════════════
## CHECKLIST SEBELUM MULAI DI CLAUDE CODE
## ════════════════════════════════════════════════

[ ] Install Claude Code: npm install -g @anthropic-ai/claude-code
[ ] Buat folder: mkdir barokah-app && cd barokah-app
[ ] Copy semua file ke folder ini:
    - BRIEFING.md (file ini)
    - 01_setup_database.sql
    - 02_import_data.sql
    - barokah_app.html
    - transaksi_seed.json
[ ] Buka Supabase dashboard di browser (standby untuk jalankan SQL)
[ ] Jalankan: claude
[ ] Paste PROMPT di atas

## ════════════════════════════════════════════════
## TIPS BEKERJA DENGAN CLAUDE CODE
## ════════════════════════════════════════════════

1. Claude Code akan minta konfirmasi sebelum edit file — selalu baca dulu
2. Kalau ada error, copy pesan error lengkapnya dan paste ke Claude Code
3. Katakan "lanjutkan" jika Claude Code berhenti di tengah jalan
4. Jika mau kembali ke versi sebelumnya: "rollback perubahan terakhir"
5. Setelah selesai, minta Claude Code untuk "buat dokumentasi singkat cara deploy"
