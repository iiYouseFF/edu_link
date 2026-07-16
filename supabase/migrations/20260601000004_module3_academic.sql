-- ============================================
-- MIGRATION 004: Module 3 — Academic Workflow
-- ============================================

-- assignments: homework tasks
create table public.assignments (
  id          uuid primary key default gen_random_uuid(),
  group_id    uuid not null references public.class_groups(id) on delete cascade,
  title       text not null,
  description text,
  due_at      timestamptz not null,
  created_by  uuid not null references public.profiles(id) on delete cascade,
  created_at  timestamptz default now(),
  updated_at  timestamptz default now()
);

-- assignment_targets: per-student visibility (nullable = whole group)
create table public.assignment_targets (
  id            uuid primary key default gen_random_uuid(),
  assignment_id uuid not null references public.assignments(id) on delete cascade,
  student_id    uuid not null references public.profiles(id) on delete cascade,
  unique(assignment_id, student_id)
);

-- assignment_attachments: files/links attached to assignments
create table public.assignment_attachments (
  id            uuid primary key default gen_random_uuid(),
  assignment_id uuid not null references public.assignments(id) on delete cascade,
  file_type     public.attachment_type not null,
  file_url      text not null,
  created_at    timestamptz default now()
);

-- submissions: student homework submissions
create table public.submissions (
  id            uuid primary key default gen_random_uuid(),
  assignment_id uuid not null references public.assignments(id) on delete cascade,
  student_id    uuid not null references public.profiles(id) on delete cascade,
  is_late       boolean default false,
  submitted_at  timestamptz default now(),
  unique(assignment_id, student_id)
);

-- submission_attachments: files uploaded with submission
create table public.submission_attachments (
  id            uuid primary key default gen_random_uuid(),
  submission_id uuid not null references public.submissions(id) on delete cascade,
  file_url      text not null,
  file_type     text,
  created_at    timestamptz default now()
);

-- grades: teacher feedback on submissions
create table public.grades (
  id              uuid primary key default gen_random_uuid(),
  submission_id   uuid not null references public.submissions(id) on delete cascade,
  grade_value     text not null,
  feedback_text   text,
  feedback_voice_url text,
  graded_by       uuid not null references public.profiles(id) on delete cascade,
  graded_at       timestamptz default now(),
  unique(submission_id)
);

-- ============================================
-- TRIGGER: auto-compute is_late on submission
-- ============================================
create or replace function public.compute_is_late()
returns trigger
language plpgsql
security definer
set search_path = ''
as $$
declare
  assignment_due timestamptz;
begin
  select due_at into assignment_due
  from public.assignments
  where id = new.assignment_id;

  new.is_late := (now() > assignment_due);
  return new;
end;
$$;

create trigger on_submission_created
  before insert on public.submissions
  for each row
  execute function public.compute_is_late();

-- ============================================
-- TRIGGER: notify student when grade is posted
-- ============================================
create or replace function public.on_grade_created()
returns trigger
language plpgsql
security definer
set search_path = ''
as $$
declare
  student_uid uuid;
  assignment_title text;
begin
  select s.student_id, a.title into student_uid, assignment_title
  from public.submissions s
  join public.assignments a on a.id = s.assignment_id
  where s.id = new.submission_id;

  insert into public.notifications (recipient_id, type, title, body, related_id)
  values (
    student_uid,
    'grade',
    'Grade Posted',
    'Your submission for "' || assignment_title || '" has been graded.',
    new.id
  );

  return new;
end;
$$;

create trigger on_grade_created
  after insert on public.grades
  for each row
  execute function public.on_grade_created();

-- ============================================
-- TRIGGER: notify teacher when submission is made
-- ============================================
create or replace function public.on_submission_created()
returns trigger
language plpgsql
security definer
set search_path = ''
as $$
declare
  teacher_uid uuid;
  assignment_title text;
  student_name text;
begin
  select a.created_by, a.title, p.full_name
  into teacher_uid, assignment_title, student_name
  from public.assignments a
  join public.profiles p on p.id = new.student_id
  where a.id = new.assignment_id;

  insert into public.notifications (recipient_id, type, title, body, related_id)
  values (
    teacher_uid,
    'assignment',
    'New Submission',
    student_name || ' submitted work for "' || assignment_title || '".',
    new.id
  );

  return new;
end;
$$;

create trigger on_submission_notification
  after insert on public.submissions
  for each row
  execute function public.on_submission_created();

create trigger update_assignments_updated_at
  before update on public.assignments
  for each row
  execute function public.update_updated_at();
