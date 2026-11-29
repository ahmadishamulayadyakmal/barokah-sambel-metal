-- Run this migration in the Supabase SQL Editor on an existing project.
-- Transaction access remains denied until authenticated, outlet-scoped
-- RLS policies are designed and added.

ALTER TABLE public.transaksi ENABLE ROW LEVEL SECURITY;

DROP POLICY IF EXISTS "Allow public read" ON public.transaksi;
DROP POLICY IF EXISTS "Allow public insert" ON public.transaksi;
DROP POLICY IF EXISTS "Allow public update" ON public.transaksi;

-- Ensure views do not bypass the caller's row-level security policies.
ALTER VIEW public.v_ringkasan_bulanan SET (security_invoker = true);
ALTER VIEW public.v_pemasukan_channel SET (security_invoker = true);
ALTER VIEW public.v_pengeluaran_kategori SET (security_invoker = true);
