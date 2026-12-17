-- Nereden katılıyoruz? · Supabase şeması
-- Supabase > SQL Editor'de bir kez çalıştır. Tekrar çalıştırmak güvenli.

-- 1) Oturumlar: her bootcamp/grup bir satır (DA12, DA13, DS05 …)
create table if not exists public.cohorts (
  code       text primary key check (code ~ '^[A-Za-z0-9_-]{2,20}$'),
  title      text not null,
  is_open    boolean not null default true,
  created_at timestamptz not null default now()
);

-- 2) Geçerli seçenekler: 81 il (plaka ile) + yurt dışı
create table if not exists public.places (
  name  text primary key,
  kind  text not null check (kind in ('il', 'yurtdisi')),
  plaka smallint unique
);

insert into public.places (name, kind, plaka) values
  ('Adana', 'il', 1),
  ('Adıyaman', 'il', 2),
  ('Afyonkarahisar', 'il', 3),
  ('Ağrı', 'il', 4),
  ('Amasya', 'il', 5),
  ('Ankara', 'il', 6),
  ('Antalya', 'il', 7),
  ('Artvin', 'il', 8),
  ('Aydın', 'il', 9),
  ('Balıkesir', 'il', 10),
  ('Bilecik', 'il', 11),
  ('Bingöl', 'il', 12),
  ('Bitlis', 'il', 13),
  ('Bolu', 'il', 14),
  ('Burdur', 'il', 15),
  ('Bursa', 'il', 16),
  ('Çanakkale', 'il', 17),
  ('Çankırı', 'il', 18),
  ('Çorum', 'il', 19),
  ('Denizli', 'il', 20),
  ('Diyarbakır', 'il', 21),
  ('Edirne', 'il', 22),
  ('Elazığ', 'il', 23),
  ('Erzincan', 'il', 24),
  ('Erzurum', 'il', 25),
  ('Eskişehir', 'il', 26),
  ('Gaziantep', 'il', 27),
  ('Giresun', 'il', 28),
  ('Gümüşhane', 'il', 29),
  ('Hakkari', 'il', 30),
  ('Hatay', 'il', 31),
  ('Isparta', 'il', 32),
  ('Mersin', 'il', 33),
  ('İstanbul', 'il', 34),
  ('İzmir', 'il', 35),
  ('Kars', 'il', 36),
  ('Kastamonu', 'il', 37),
  ('Kayseri', 'il', 38),
  ('Kırklareli', 'il', 39),
  ('Kırşehir', 'il', 40),
  ('Kocaeli', 'il', 41),
  ('Konya', 'il', 42),
  ('Kütahya', 'il', 43),
  ('Malatya', 'il', 44),
  ('Manisa', 'il', 45),
  ('Kahramanmaraş', 'il', 46),
  ('Mardin', 'il', 47),
  ('Muğla', 'il', 48),
  ('Muş', 'il', 49),
  ('Nevşehir', 'il', 50),
  ('Niğde', 'il', 51),
  ('Ordu', 'il', 52),
  ('Rize', 'il', 53),
  ('Sakarya', 'il', 54),
  ('Samsun', 'il', 55),
  ('Siirt', 'il', 56),
  ('Sinop', 'il', 57),
  ('Sivas', 'il', 58),
  ('Tekirdağ', 'il', 59),
  ('Tokat', 'il', 60),
  ('Trabzon', 'il', 61),
  ('Tunceli', 'il', 62),
  ('Şanlıurfa', 'il', 63),
  ('Uşak', 'il', 64),
  ('Van', 'il', 65),
  ('Yozgat', 'il', 66),
  ('Zonguldak', 'il', 67),
  ('Aksaray', 'il', 68),
  ('Bayburt', 'il', 69),
  ('Karaman', 'il', 70),
  ('Kırıkkale', 'il', 71),
  ('Batman', 'il', 72),
  ('Şırnak', 'il', 73),
  ('Bartın', 'il', 74),
  ('Ardahan', 'il', 75),
  ('Iğdır', 'il', 76),
  ('Yalova', 'il', 77),
  ('Karabük', 'il', 78),
  ('Kilis', 'il', 79),
  ('Osmaniye', 'il', 80),
  ('Düzce', 'il', 81),
  ('Yurt dışı · ABD', 'yurtdisi', null),
  ('Yurt dışı · Birleşik Krallık', 'yurtdisi', null),
  ('Yurt dışı · Avrupa', 'yurtdisi', null)
on conflict (name) do nothing;

-- 3) Oylar: kişi başı oturum başına tek satır (anonim auth kullanıcısı)
create table if not exists public.city_votes (
  cohort     text not null references public.cohorts(code) on delete cascade,
  voter_id   uuid not null default auth.uid(),
  city       text not null references public.places(name),
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  primary key (cohort, voter_id)
);

create or replace function public.touch_updated_at()
returns trigger language plpgsql as $$
begin new.updated_at := now(); return new; end $$;

drop trigger if exists city_votes_touch on public.city_votes;
create trigger city_votes_touch before update on public.city_votes
for each row execute function public.touch_updated_at();

-- 4) Yetkiler (yeni projelerde tablolar API'ye otomatik açılmayabilir)
grant usage on schema public to anon, authenticated;
grant select on public.cohorts, public.places to anon, authenticated;
grant select, insert, update on public.city_votes to authenticated;

-- 4b) RLS
alter table public.cohorts    enable row level security;
alter table public.places     enable row level security;
alter table public.city_votes enable row level security;

drop policy if exists "cohorts okunur" on public.cohorts;
create policy "cohorts okunur" on public.cohorts
  for select to anon, authenticated using (true);

drop policy if exists "places okunur" on public.places;
create policy "places okunur" on public.places
  for select to anon, authenticated using (true);

-- Oylar sadece rastgele kimlik + şehir içerir; realtime için okunabilir olmalı
drop policy if exists "oylar okunur" on public.city_votes;
create policy "oylar okunur" on public.city_votes
  for select to authenticated using (true);

drop policy if exists "kendi oyunu ekler" on public.city_votes;
create policy "kendi oyunu ekler" on public.city_votes
  for insert to authenticated
  with check (
    voter_id = (select auth.uid())
    and exists (select 1 from public.cohorts c where c.code = cohort and c.is_open)
  );

drop policy if exists "kendi oyunu günceller" on public.city_votes;
create policy "kendi oyunu günceller" on public.city_votes
  for update to authenticated
  using (voter_id = (select auth.uid()))
  with check (
    voter_id = (select auth.uid())
    and exists (select 1 from public.cohorts c where c.code = cohort and c.is_open)
  );
-- Silme politikası yok: oyları yalnızca sen (SQL Editor) silebilirsin.

-- 5) Sayım fonksiyonu (harita bunu çağırır)
create or replace function public.cohort_counts(p_cohort text)
returns table (city text, n bigint)
language sql stable security invoker set search_path = public as $$
  select v.city, count(*)::bigint from public.city_votes v
  where v.cohort = p_cohort group by v.city
$$;
grant execute on function public.cohort_counts(text) to authenticated;

-- 6) Realtime: tablo değişince haritalar anında güncellensin
do $$ begin
  alter publication supabase_realtime add table public.city_votes;
exception when duplicate_object then null; end $$;

-- 7) İlk oturum
insert into public.cohorts (code, title) values ('DA12', 'DA12 · Nereden katılıyoruz?')
on conflict (code) do nothing;