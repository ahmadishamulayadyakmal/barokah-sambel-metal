-- ============================================================
-- BAROKAH KEUANGAN — Database Setup
-- Paste seluruh file ini ke Supabase SQL Editor lalu klik Run
-- ============================================================

-- 1. TABEL OUTLETS
CREATE TABLE IF NOT EXISTS outlets (
  id   SERIAL PRIMARY KEY,
  nama TEXT NOT NULL UNIQUE,
  warna TEXT DEFAULT '#888888',
  aktif BOOLEAN DEFAULT true,
  created_at TIMESTAMPTZ DEFAULT NOW()
);

-- 2. TABEL TRANSAKSI (inti)
CREATE TABLE IF NOT EXISTS transaksi (
  id           UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  tanggal      DATE NOT NULL,
  outlet       TEXT NOT NULL REFERENCES outlets(nama),
  jenis        TEXT NOT NULL CHECK (jenis IN ('Pemasukan','Pengeluaran')),
  channel      TEXT,          -- untuk Pemasukan: Cash, Gojek, Grab, Shopee, QRIS
  kategori     TEXT,          -- untuk Pengeluaran: Bahan Baku, Beban Operasional, dll
  metode_bayar TEXT,          -- Cash, Transfer
  deskripsi    TEXT,
  qty          INTEGER DEFAULT 0,
  jumlah       BIGINT NOT NULL CHECK (jumlah >= 0),
  catatan      TEXT,
  created_at   TIMESTAMPTZ DEFAULT NOW()
);

-- 3. TABEL REFERENSI CHANNEL
CREATE TABLE IF NOT EXISTS ref_channel (
  id    SERIAL PRIMARY KEY,
  nama  TEXT NOT NULL UNIQUE,
  aktif BOOLEAN DEFAULT true
);

-- 4. TABEL REFERENSI KATEGORI PENGELUARAN
CREATE TABLE IF NOT EXISTS ref_kategori (
  id    SERIAL PRIMARY KEY,
  nama  TEXT NOT NULL UNIQUE,
  aktif BOOLEAN DEFAULT true
);

-- ============================================================
-- SEED DATA REFERENSI
-- ============================================================

INSERT INTO outlets (nama, warna) VALUES
  ('Semeru',    '#c8f135'),
  ('Bung Tomo', '#3af0a2'),
  ('Raung',     '#f0a23a')
ON CONFLICT (nama) DO NOTHING;

INSERT INTO ref_channel (nama) VALUES
  ('Cash'), ('Gojek'), ('Grab'), ('Shopee'), ('QRIS')
ON CONFLICT (nama) DO NOTHING;

INSERT INTO ref_kategori (nama) VALUES
  ('Bahan Baku'),
  ('Beban Operasional'),
  ('Beban Pemeliharaan'),
  ('Beban Administrasi'),
  ('Prive'),
  ('Pembelian Aset'),
  ('Lain-lain')
ON CONFLICT (nama) DO NOTHING;

-- ============================================================
-- INDEX untuk performa query dashboard
-- ============================================================
CREATE INDEX IF NOT EXISTS idx_transaksi_tanggal  ON transaksi(tanggal);
CREATE INDEX IF NOT EXISTS idx_transaksi_outlet   ON transaksi(outlet);
CREATE INDEX IF NOT EXISTS idx_transaksi_jenis    ON transaksi(jenis);

-- ============================================================
-- ROW LEVEL SECURITY (RLS) — aktifkan agar aman di frontend
-- ============================================================
ALTER TABLE transaksi    ENABLE ROW LEVEL SECURITY;
ALTER TABLE outlets      ENABLE ROW LEVEL SECURITY;
ALTER TABLE ref_channel  ENABLE ROW LEVEL SECURITY;
ALTER TABLE ref_kategori ENABLE ROW LEVEL SECURITY;

-- Remove policies from previous setup runs that exposed transaction data.
DROP POLICY IF EXISTS "Allow public read" ON transaksi;
DROP POLICY IF EXISTS "Allow public insert" ON transaksi;
DROP POLICY IF EXISTS "Allow public update" ON transaksi;
DROP POLICY IF EXISTS "Allow public read" ON outlets;
DROP POLICY IF EXISTS "Allow public read" ON ref_channel;
DROP POLICY IF EXISTS "Allow public read" ON ref_kategori;

-- Reference data is non-sensitive and may be read publicly.
CREATE POLICY "Allow public read" ON outlets      FOR SELECT USING (true);
CREATE POLICY "Allow public read" ON ref_channel  FOR SELECT USING (true);
CREATE POLICY "Allow public read" ON ref_kategori FOR SELECT USING (true);

-- Transactions intentionally have no policies: access is denied until
-- authenticated, outlet-scoped policies are configured.

-- ============================================================
-- VIEW: ringkasan per bulan per outlet (untuk dashboard)
-- ============================================================
CREATE OR REPLACE VIEW v_ringkasan_bulanan
WITH (security_invoker = true) AS
SELECT
  DATE_TRUNC('month', tanggal) AS bulan,
  outlet,
  SUM(CASE WHEN jenis = 'Pemasukan'   THEN jumlah ELSE 0 END) AS total_pemasukan,
  SUM(CASE WHEN jenis = 'Pengeluaran' THEN jumlah ELSE 0 END) AS total_pengeluaran,
  SUM(CASE WHEN jenis = 'Pemasukan'   THEN jumlah
           WHEN jenis = 'Pengeluaran' THEN -jumlah ELSE 0 END) AS laba_rugi,
  COUNT(*) AS jumlah_transaksi
FROM transaksi
GROUP BY DATE_TRUNC('month', tanggal), outlet
ORDER BY bulan DESC, outlet;

-- VIEW: ringkasan per channel
CREATE OR REPLACE VIEW v_pemasukan_channel
WITH (security_invoker = true) AS
SELECT
  DATE_TRUNC('month', tanggal) AS bulan,
  outlet,
  channel,
  SUM(jumlah) AS total,
  COUNT(*) AS jumlah_transaksi
FROM transaksi
WHERE jenis = 'Pemasukan' AND channel IS NOT NULL
GROUP BY DATE_TRUNC('month', tanggal), outlet, channel
ORDER BY bulan DESC, total DESC;

-- VIEW: ringkasan per kategori pengeluaran
CREATE OR REPLACE VIEW v_pengeluaran_kategori
WITH (security_invoker = true) AS
SELECT
  DATE_TRUNC('month', tanggal) AS bulan,
  outlet,
  kategori,
  SUM(jumlah) AS total,
  COUNT(*) AS jumlah_transaksi
FROM transaksi
WHERE jenis = 'Pengeluaran' AND kategori IS NOT NULL
GROUP BY DATE_TRUNC('month', tanggal), outlet, kategori
ORDER BY bulan DESC, total DESC;

-- ============================================================
-- SELESAI — lanjut ke file 02_import_data.sql
-- ============================================================
