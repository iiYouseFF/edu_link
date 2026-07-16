-- ============================================
-- MIGRATION 007: RLS Helper Functions + Policies
-- ============================================

-- ── Helper Functions ────────────────────────

create or replace function public.is_teacher_of_group(p_group_id uuid)
returns boolean
language sql
security definer
stable
as $$
  select exists(
    select 1 from public.class_groups
    where id = p_group_id and teacher_id = auth.uid()
  );
$$;

create or replace function public.is_member_of_group(p_group_id uuid)
returns boolean
language sql
security definer
stable
as $$
  select exists(
    select 1 from public.group_members
    where group_id = p_group_id
      and student_id = auth.uid()
      and status = 'active'
  );
$$;

create or replace function public.is_verified_teacher()
returns boolean
language sql
security definer
stable
as $$
  select exists(
    select 1 from public.teacher_profiles
    where id = auth.uid() and is_verified = true
  );
$$;

create or replace function public.get_user_role()
returns public.user_role
language sql
security definer
stable
as $$
  select role from public.profiles where id = auth.uid();
$$;

create or replace function public.is_parent_of_student(p_student_id uuid)
returns boolean
language sql
security definer
stable
as $$
  select exists(
    select 1 from public.parent_student_links
    where parent_id = auth.uid() and student_id = p_student_id
  );
$$;

-- ── Enable RLS on all tables ─────────────────

alter table public.profiles enable row level security;
alter table public.teacher_profiles enable row level security;
alter table public.class_groups enable row level security;
alter table public.invite_codes enable row level security;
alter table public.group_members enable row level security;
alter table public.parent_student_links enable row level security;
alter table public.push_tokens enable row level security;
alter table public.session_rates enable row level security;
alter table public.class_sessions enable row level security;
alter table public.attendance_records enable row level security;
alter table public.payments enable row level security;
alter table public.notifications enable row level security;
alter table public.assignments enable row level security;
alter table public.assignment_targets enable row level security;
alter table public.assignment_attachments enable row level security;
alter table public.submissions enable row level security;
alter table public.submission_attachments enable row level security;
alter table public.grades enable row level security;
alter table public.channels enable row level security;
alter table public.posts enable row level security;
alter table public.post_likes enable row level security;
alter table public.post_saves enable row level security;
alter table public.post_comments enable row level security;
alter table public.videos enable row level security;
alter table public.reports enable row level security;

-- ── profiles ─────────────────────────────────

create policy "Users read own profile"
  on public.profiles for select
  using (id = auth.uid());

create policy "Teacher reads student profile"
  on public.profiles for select
  using (
    exists (
      select 1 from public.group_members gm
      join public.class_groups cg on cg.id = gm.group_id
      where gm.student_id = public.profiles.id
        and cg.teacher_id = auth.uid()
        and gm.status = 'active'
    )
  );

create policy "Users update own profile"
  on public.profiles for update
  using (id = auth.uid());

create policy "Users insert own profile"
  on public.profiles for insert
  with check (id = auth.uid());

-- ── teacher_profiles ─────────────────────────

create policy "Users read own teacher profile"
  on public.teacher_profiles for select
  using (id = auth.uid());

create policy "Users update own teacher profile"
  on public.teacher_profiles for update
  using (id = auth.uid());

-- ── class_groups ─────────────────────────────

create policy "Teacher manages own groups"
  on public.class_groups for all
  using (teacher_id = auth.uid());

create policy "Members read joined groups"
  on public.class_groups for select
  using (is_member_of_group(id));

-- ── invite_codes ─────────────────────────────

create policy "Teacher manages own codes"
  on public.invite_codes for all
  using (is_teacher_of_group(group_id));

create policy "Authenticated users read invite codes"
  on public.invite_codes for select
  using (auth.role() = 'authenticated');

-- ── group_members ────────────────────────────

create policy "Teacher reads own group members"
  on public.group_members for select
  using (is_teacher_of_group(group_id));

create policy "Student reads own memberships"
  on public.group_members for select
  using (student_id = auth.uid());

-- ── parent_student_links ─────────────────────

create policy "Parent reads own links"
  on public.parent_student_links for select
  using (parent_id = auth.uid());

-- ── push_tokens ──────────────────────────────

create policy "Users manage own push tokens"
  on public.push_tokens for all
  using (user_id = auth.uid());

-- ── session_rates ────────────────────────────

create policy "Teacher manages own session rates"
  on public.session_rates for all
  using (is_teacher_of_group(group_id));

create policy "Student reads own session rates"
  on public.session_rates for select
  using (student_id = auth.uid());

-- ── class_sessions ───────────────────────────

create policy "Teacher manages own sessions"
  on public.class_sessions for all
  using (is_teacher_of_group(group_id));

create policy "Members read group sessions"
  on public.class_sessions for select
  using (is_member_of_group(group_id));

-- ── attendance_records ───────────────────────

create policy "Teacher manages own attendance"
  on public.attendance_records for all
  using (
    exists (
      select 1 from public.class_sessions cs
      where cs.id = session_id and is_teacher_of_group(cs.group_id)
    )
  );

create policy "Student reads own attendance"
  on public.attendance_records for select
  using (student_id = auth.uid());

-- ── payments ─────────────────────────────────

create policy "Teacher manages own payments"
  on public.payments for all
  using (teacher_id = auth.uid());

create policy "Student reads own payments"
  on public.payments for select
  using (student_id = auth.uid());

create policy "Parent reads linked student payments"
  on public.payments for select
  using (is_parent_of_student(student_id));

-- ── notifications ────────────────────────────

create policy "Users manage own notifications"
  on public.notifications for all
  using (recipient_id = auth.uid());

-- ── assignments ──────────────────────────────

create policy "Teacher manages own assignments"
  on public.assignments for all
  using (created_by = auth.uid());

create policy "Members read group assignments"
  on public.assignments for select
  using (is_member_of_group(group_id));

-- ── assignment_targets ───────────────────────

create policy "Teacher manages own assignment targets"
  on public.assignment_targets for all
  using (
    exists (
      select 1 from public.assignments a
      where a.id = assignment_id and a.created_by = auth.uid()
    )
  );

create policy "Student reads own assignment targets"
  on public.assignment_targets for select
  using (student_id = auth.uid());

-- ── assignment_attachments ───────────────────

create policy "Teacher manages own assignment attachments"
  on public.assignment_attachments for all
  using (
    exists (
      select 1 from public.assignments a
      where a.id = assignment_id and a.created_by = auth.uid()
    )
  );

create policy "Members read group assignment attachments"
  on public.assignment_attachments for select
  using (
    exists (
      select 1 from public.assignments a
      where a.id = assignment_id and is_member_of_group(a.group_id)
    )
  );

-- ── submissions ──────────────────────────────

create policy "Student manages own submissions"
  on public.submissions for all
  using (student_id = auth.uid());

create policy "Teacher reads submissions of own assignments"
  on public.submissions for select
  using (
    exists (
      select 1 from public.assignments a
      where a.id = assignment_id
        and is_member_of_group(a.group_id)
        and a.created_by = auth.uid()
    )
  );

-- ── submission_attachments ───────────────────

create policy "Student manages own submission attachments"
  on public.submission_attachments for all
  using (
    exists (
      select 1 from public.submissions s
      where s.id = submission_id and s.student_id = auth.uid()
    )
  );

create policy "Teacher reads submission attachments"
  on public.submission_attachments for select
  using (
    exists (
      select 1 from public.submissions s
      join public.assignments a on a.id = s.assignment_id
      where s.id = submission_id
        and is_member_of_group(a.group_id)
        and a.created_by = auth.uid()
    )
  );

-- ── grades ───────────────────────────────────

create policy "Teacher manages grades of own submissions"
  on public.grades for all
  using (graded_by = auth.uid());

create policy "Student reads own grades"
  on public.grades for select
  using (
    exists (
      select 1 from public.submissions s
      where s.id = submission_id and s.student_id = auth.uid()
    )
  );

create policy "Parent reads linked student grades"
  on public.grades for select
  using (
    exists (
      select 1 from public.submissions s
      where s.id = submission_id and is_parent_of_student(s.student_id)
    )
  );

-- ── channels ─────────────────────────────────

create policy "Authenticated users read channels"
  on public.channels for select
  using (auth.role() = 'authenticated');

-- ── posts ────────────────────────────────────

create policy "Authenticated users read posts"
  on public.posts for select
  using (auth.role() = 'authenticated');

create policy "Verified teachers insert posts"
  on public.posts for insert
  with check (author_id = auth.uid() and is_verified_teacher());

create policy "Authors update own posts"
  on public.posts for update
  using (author_id = auth.uid());

create policy "Authors delete own posts"
  on public.posts for delete
  using (author_id = auth.uid());

-- ── post_likes ───────────────────────────────

create policy "Users manage own likes"
  on public.post_likes for all
  using (user_id = auth.uid());

-- ── post_saves ───────────────────────────────

create policy "Users manage own saves"
  on public.post_saves for all
  using (user_id = auth.uid());

-- ── post_comments ────────────────────────────

create policy "Authenticated users read comments"
  on public.post_comments for select
  using (auth.role() = 'authenticated');

create policy "Users insert own comments"
  on public.post_comments for insert
  with check (author_id = auth.uid());

create policy "Authors delete own comments"
  on public.post_comments for delete
  using (author_id = auth.uid());

-- ── videos ───────────────────────────────────

create policy "Authenticated users read videos"
  on public.videos for select
  using (auth.role() = 'authenticated');

-- ── reports ──────────────────────────────────

create policy "Users insert reports"
  on public.reports for insert
  with check (reported_by = auth.uid());

create policy "Users read own reports"
  on public.reports for select
  using (reported_by = auth.uid());
