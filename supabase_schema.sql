-- BakatApps – jalankan seluruh isi file ini di Supabase → SQL Editor → Run
-- Support Code by AndreGraf Creative

create table public.profiles (
  id uuid primary key references auth.users(id) on delete cascade,
  full_name text not null default '',
  nip text, position text,
  role text not null default 'employee' check (role in ('admin','employee')),
  created_at timestamptz default now()
);

create table public.settings (
  id int primary key default 1 check (id = 1),
  office_name text default 'Kantor Pusat',
  lat double precision default -6.9667,
  lng double precision default 110.4167,
  radius_m int default 100,
  work_start time default '08:00',
  work_end time default '17:00'
);
insert into public.settings (id) values (1);

create table public.attendance (
  id bigint generated always as identity primary key,
  user_id uuid not null references public.profiles(id) on delete cascade,
  work_date date not null default current_date,
  check_in timestamptz default now(),
  check_in_lat double precision, check_in_lng double precision, check_in_photo text,
  check_out timestamptz,
  check_out_lat double precision, check_out_lng double precision, check_out_photo text,
  status text default 'Hadir',
  unique (user_id, work_date)
);

create table public.leaves (
  id bigint generated always as identity primary key,
  user_id uuid not null references public.profiles(id) on delete cascade,
  type text not null, start_date date not null, end_date date not null, reason text,
  status text not null default 'Menunggu',
  created_at timestamptz default now()
);

-- Helper
create function public.is_admin() returns boolean
language sql security definer set search_path = public stable
as $$ select exists (select 1 from profiles where id = auth.uid() and role = 'admin') $$;

create function public.set_role(uid uuid, r text) returns void
language plpgsql security definer set search_path = public
as $$ begin
  if not is_admin() then raise exception 'Hanya admin'; end if;
  update profiles set role = r where id = uid;
end $$;

-- Profil otomatis dibuat saat daftar. Akun PERTAMA otomatis jadi admin.
create function public.handle_new_user() returns trigger
language plpgsql security definer set search_path = public
as $$ begin
  insert into profiles (id, full_name, role)
  values (new.id, coalesce(new.raw_user_meta_data->>'full_name',''),
          case when exists (select 1 from profiles) then 'employee' else 'admin' end);
  return new;
end $$;
create trigger on_auth_user_created after insert on auth.users
for each row execute function public.handle_new_user();

-- Keamanan: karyawan tidak boleh mengubah role sendiri
revoke update on public.profiles from authenticated;
grant update (full_name, nip, position) on public.profiles to authenticated;

-- Row Level Security
alter table public.profiles   enable row level security;
alter table public.settings   enable row level security;
alter table public.attendance enable row level security;
alter table public.leaves     enable row level security;

create policy "profil: lihat sendiri/admin" on public.profiles for select using (id = auth.uid() or is_admin());
create policy "profil: ubah sendiri"        on public.profiles for update using (id = auth.uid());

create policy "setelan: semua user login baca" on public.settings for select to authenticated using (true);
create policy "setelan: admin ubah"            on public.settings for update using (is_admin());

create policy "absen: lihat sendiri/admin" on public.attendance for select using (user_id = auth.uid() or is_admin());
create policy "absen: tambah sendiri"      on public.attendance for insert with check (user_id = auth.uid());
create policy "absen: ubah sendiri"        on public.attendance for update using (user_id = auth.uid());

create policy "izin: lihat sendiri/admin" on public.leaves for select using (user_id = auth.uid() or is_admin());
create policy "izin: ajukan sendiri"      on public.leaves for insert with check (user_id = auth.uid());
create policy "izin: admin putuskan"      on public.leaves for update using (is_admin());
