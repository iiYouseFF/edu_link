-- ============================================
-- MIGRATION 010: QR Code Attendance & Payment Tracking
-- ============================================

-- Add payment tracking fields to attendance_records
alter table public.attendance_records
  add column if not exists payment_status text default 'unpaid'
    check (payment_status in ('paid','will_pay','unpaid')),
  add column if not exists recorded_by uuid references public.profiles(id),
  add column if not exists note text;

-- Auto-match session: find the active class session for a teacher right now
create or replace function public.find_active_session(p_teacher_id uuid)
returns uuid
language sql
security definer
stable
as $$
  select cs.id
  from public.class_sessions cs
  join public.class_groups cg on cg.id = cs.group_id
  where cg.teacher_id = p_teacher_id
    and cs.session_date = current_date
    and cs.start_time <= (now() at time zone 'UTC')::time
    and cs.end_time >= (now() at time zone 'UTC')::time
  order by cs.start_time desc
  limit 1;
$$;

-- Get student info for QR scan result
create or replace function public.get_student_by_id(p_student_id uuid)
returns json
language sql
security definer
stable
as $$
  select json_build_object(
    'id', p.id,
    'full_name', p.full_name,
    'avatar_url', p.avatar_url,
    'phone', p.phone
  )
  from public.profiles p
  where p.id = p_student_id and p.role = 'student';
$$;
