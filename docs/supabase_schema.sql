-- Schema tabel courses untuk Course Data Manager (project latihan Supabase)
-- Jalankan di Supabase Dashboard > SQL Editor.

-- 1. Tabel
create table if not exists public.courses (
  id bigint generated always as identity primary key,
  code text not null unique,
  title text not null,
  credits int not null check (credits > 0),
  status text not null default 'planned'
    check (status in ('planned', 'active', 'done')),
  created_at timestamptz not null default now()
);

-- 2. Data awal
insert into public.courses (code, title, credits, status) values
  ('MOB01', 'Git & GitHub', 2, 'done'),
  ('MOB02', 'Dart Fundamentals', 2, 'done'),
  ('MOB03', 'Flutter UI Fundamentals', 3, 'active'),
  ('MOB04', 'Navigation', 2, 'planned'),
  ('MOB05', 'State Management', 3, 'planned')
on conflict (code) do nothing;

-- 3. Hak akses API (aman dijalankan walau akses otomatis sudah aktif)
grant usage on schema public to anon, authenticated;
grant select, insert, update, delete on public.courses to anon, authenticated;
grant usage, select on sequence public.courses_id_seq to anon, authenticated;

-- 4. Row Level Security
alter table public.courses enable row level security;

-- PERINGATAN: policy di bawah sengaja permisif HANYA untuk laboratorium.
-- Siapa pun yang memegang publishable/anon key dapat membaca, menambah,
-- mengubah, dan menghapus data. Ini BUKAN pola produksi.
drop policy if exists "lab_select_courses" on public.courses;
drop policy if exists "lab_insert_courses" on public.courses;
drop policy if exists "lab_update_courses" on public.courses;
drop policy if exists "lab_delete_courses" on public.courses;

create policy "lab_select_courses" on public.courses
  for select to anon, authenticated using (true);

create policy "lab_insert_courses" on public.courses
  for insert to anon, authenticated with check (true);

create policy "lab_update_courses" on public.courses
  for update to anon, authenticated using (true) with check (true);

create policy "lab_delete_courses" on public.courses
  for delete to anon, authenticated using (true);