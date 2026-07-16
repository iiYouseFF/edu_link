-- ============================================
-- MIGRATION 003: Module 2 — Payments & Attendance
-- ============================================

-- session_rates: per-group or per-student rate configuration
create table public.session_rates (
  id         uuid primary key default gen_random_uuid(),
  group_id   uuid not null references public.class_groups(id) on delete cascade,
  student_id uuid references public.profiles(id) on delete cascade,
  rate_type  public.rate_type default 'per_session',
  amount     numeric(10,2) not null,
  currency   text default 'EGP',
  created_at timestamptz default now(),
  unique(group_id, student_id)
);

-- class_sessions: calendar sessions for attendance
create table public.class_sessions (
  id           uuid primary key default gen_random_uuid(),
  group_id     uuid not null references public.class_groups(id) on delete cascade,
  session_date date not null,
  start_time   time,
  end_time     time,
  created_at   timestamptz default now()
);

-- attendance_records: per-student per-session
create table public.attendance_records (
  id              uuid primary key default gen_random_uuid(),
  session_id      uuid not null references public.class_sessions(id) on delete cascade,
  student_id      uuid not null references public.profiles(id) on delete cascade,
  status          public.attendance_status not null,
  affects_balance boolean default false,
  note            text,
  created_at      timestamptz default now(),
  unique(session_id, student_id)
);

-- payments: financial ledger per student per group
create table public.payments (
  id         uuid primary key default gen_random_uuid(),
  student_id uuid not null references public.profiles(id) on delete cascade,
  group_id   uuid not null references public.class_groups(id) on delete cascade,
  amount     numeric(10,2) not null,
  method     public.payment_method,
  status     public.payment_status default 'pending',
  due_date   date not null,
  paid_date  date,
  note       text,
  teacher_id uuid not null references public.profiles(id) on delete cascade,
  created_at timestamptz default now()
);

-- notifications: in-app + push notification inbox
create table public.notifications (
  id           uuid primary key default gen_random_uuid(),
  recipient_id uuid not null references public.profiles(id) on delete cascade,
  type         public.notification_type not null,
  title        text not null,
  body         text,
  related_id   uuid,
  is_read      boolean default false,
  created_at   timestamptz default now()
);
