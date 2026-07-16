-- ============================================
-- MIGRATION 002: Module 1 — User Management
-- ============================================

-- profiles: 1:1 extension of auth.users
create table public.profiles (
  id         uuid primary key references auth.users(id) on delete cascade,
  role       public.user_role not null,
  full_name  text not null,
  phone      text unique,
  avatar_url text,
  created_at timestamptz default now()
);

-- teacher_profiles: extra fields for teachers only
create table public.teacher_profiles (
  id          uuid primary key references public.profiles(id) on delete cascade,
  subject     text,
  bio         text,
  is_verified boolean default false,
  updated_at  timestamptz default now()
);

-- class_groups: teacher-owned tutoring groups
create table public.class_groups (
  id         uuid primary key default gen_random_uuid(),
  teacher_id uuid not null references public.profiles(id) on delete cascade,
  name       text not null,
  subject    text,
  schedule   jsonb,
  created_at timestamptz default now(),
  updated_at timestamptz default now()
);

-- invite_codes: unique join codes per group
create table public.invite_codes (
  id         uuid primary key default gen_random_uuid(),
  group_id   uuid not null references public.class_groups(id) on delete cascade,
  code       text not null unique,
  expires_at timestamptz,
  created_at timestamptz default now()
);

-- group_members: student membership in groups
create table public.group_members (
  id         uuid primary key default gen_random_uuid(),
  group_id   uuid not null references public.class_groups(id) on delete cascade,
  student_id uuid not null references public.profiles(id) on delete cascade,
  status     public.member_status default 'active',
  joined_at  timestamptz default now(),
  unique(group_id, student_id)
);

-- parent_student_links: parent ↔ student association
create table public.parent_student_links (
  id         uuid primary key default gen_random_uuid(),
  parent_id  uuid not null references public.profiles(id) on delete cascade,
  student_id uuid not null references public.profiles(id) on delete cascade,
  created_at timestamptz default now(),
  unique(parent_id, student_id)
);

-- push_tokens: FCM/APNs device tokens
create table public.push_tokens (
  id         uuid primary key default gen_random_uuid(),
  user_id    uuid not null references public.profiles(id) on delete cascade,
  token      text not null,
  platform   text not null check (platform in ('ios','android')),
  created_at timestamptz default now(),
  unique(user_id, platform)
);

-- ============================================
-- TRIGGER: auto-create profile on signup
-- ============================================
create or replace function public.handle_new_user()
returns trigger
language plpgsql
security definer
set search_path = ''
as $$
declare
  user_role text := coalesce(new.raw_user_meta_data ->> 'role', 'student');
  user_name text := coalesce(new.raw_user_meta_data ->> 'full_name', 'User');
begin
  insert into public.profiles (id, role, full_name)
  values (new.id, user_role::public.user_role, user_name);

  if user_role = 'teacher' then
    insert into public.teacher_profiles (id) values (new.id);
  end if;

  return new;
end;
$$;

create trigger on_auth_user_created
  after insert on auth.users
  for each row
  execute function public.handle_new_user();

-- ============================================
-- TRIGGER: auto-generate invite code on group create
-- ============================================
create or replace function public.handle_new_group()
returns trigger
language plpgsql
security definer
set search_path = ''
as $$
declare
  new_code text;
begin
  new_code := upper(substr(md5(random()::text), 1, 8));
  insert into public.invite_codes (group_id, code)
  values (new.id, new_code);
  return new;
end;
$$;

create trigger on_group_created
  after insert on public.class_groups
  for each row
  execute function public.handle_new_group();

-- ============================================
-- TRIGGER: update updated_at on profile update
-- ============================================
create or replace function public.update_updated_at()
returns trigger
language plpgsql
as $$
begin
  new.updated_at = now();
  return new;
end;
$$;

create trigger update_teacher_profiles_updated_at
  before update on public.teacher_profiles
  for each row
  execute function public.update_updated_at();

create trigger update_class_groups_updated_at
  before update on public.class_groups
  for each row
  execute function public.update_updated_at();
