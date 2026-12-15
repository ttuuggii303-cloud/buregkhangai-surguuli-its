-- Бүрэгхангай сургуулийн ирцийн апп — Supabase хүснэгтүүд
-- Supabase → SQL Editor → New query → энэ бүгдийг буулгаад RUN дарна.

create table if not exists teachers (
  id   text primary key,        -- багшийн нэр (жижиг үсгээр)
  name text not null,
  pin  text not null            -- ПИН-ийн SHA-256 хэш
);

create table if not exists students (
  code  text primary key,       -- S7EACYB гэх мэт
  name  text not null,
  cls   text default '',
  phone text,                   -- утасны дугаарын хэш (сурагч өөрөө бүртгүүлсэн бол)
  last4 text
);
create index if not exists students_phone_idx on students(phone);

create table if not exists records (
  id      text primary key,     -- огноо_код → нэг сурагч өдөрт нэг л бүртгэл
  code    text not null,
  date    text not null,        -- 2026-12-15
  ts      bigint not null,      -- дэлхийн цагаар (мс)
  time    text not null,        -- 08:03:21
  late    int  default 0,       -- хоцорсон минут
  teacher text default '',
  src     text default ''
);
create index if not exists records_date_idx on records(date);

create table if not exists settings (
  id    text primary key,
  start text default '08:00',
  grace int  default 0
);

-- Апп нэвтрэхгүйгээр (anon түлхүүрээр) уншиж, бичих зөвшөөрөл
alter table teachers enable row level security;
alter table students enable row level security;
alter table records  enable row level security;
alter table settings enable row level security;

drop policy if exists "app all" on teachers;
drop policy if exists "app all" on students;
drop policy if exists "app all" on records;
drop policy if exists "app all" on settings;
create policy "app all" on teachers for all to anon using (true) with check (true);
create policy "app all" on students for all to anon using (true) with check (true);
create policy "app all" on records  for all to anon using (true) with check (true);
create policy "app all" on settings for all to anon using (true) with check (true);

-- Бусад багшийн утсанд шууд (realtime) харагдуулах
alter publication supabase_realtime add table teachers, students, records, settings;
