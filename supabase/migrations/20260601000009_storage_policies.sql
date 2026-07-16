-- ============================================
-- STORAGE BUCKET POLICIES
-- ============================================
-- Run this AFTER creating buckets in the Supabase dashboard:
-- avatars (Public), verification-docs (Private),
-- assignment-attachments (Private), submission-attachments (Private),
-- community-media (Public)

-- ============================================
-- Avatars bucket policies (Public bucket)
-- ============================================

-- Anyone can view avatars
create policy "Avatar images are publicly accessible"
  on storage.objects for select
  using (bucket_id = 'avatars');

-- Users can upload their own avatar
create policy "Users can upload avatar"
  on storage.objects for insert
  with check (
    bucket_id = 'avatars'
    and auth.uid()::text = (storage.foldername(name))[1]
  );

-- Users can update their own avatar
create policy "Users can update own avatar"
  on storage.objects for update
  using (
    bucket_id = 'avatars'
    and auth.uid()::text = (storage.foldername(name))[1]
  );

-- Users can delete their own avatar
create policy "Users can delete own avatar"
  on storage.objects for delete
  using (
    bucket_id = 'avatars'
    and auth.uid()::text = (storage.foldername(name))[1]
  );

-- ============================================
-- Assignment attachments bucket (Private)
-- ============================================

-- Group members and teachers can read
create policy "Group members can read assignment attachments"
  on storage.objects for select
  using (
    bucket_id = 'assignment-attachments'
    and (
      -- Teacher can read their own group's attachments
      exists (
        select 1 from public.class_groups cg
        where cg.teacher_id = auth.uid()
          and (storage.foldername(name))[1] in (
            select a.id::text from public.assignments a
            where a.group_id = cg.id
          )
      )
      or
      -- Student can read assignments in their groups
      exists (
        select 1 from public.group_members gm
        join public.assignments a on a.group_id = gm.group_id
        where gm.student_id = auth.uid()
          and gm.status = 'active'
          and (storage.foldername(name))[1] = a.id::text
      )
    )
  );

-- Teachers can upload assignment attachments
create policy "Teachers can upload assignment attachments"
  on storage.objects for insert
  with check (
    bucket_id = 'assignment-attachments'
    and exists (
      select 1 from public.class_groups cg
      where cg.teacher_id = auth.uid()
    )
  );

-- ============================================
-- Submission attachments bucket (Private)
-- ============================================

-- Students can read their own submissions
create policy "Students can read own submission attachments"
  on storage.objects for select
  using (
    bucket_id = 'submission-attachments'
    and exists (
      select 1 from public.submissions s
      where s.student_id = auth.uid()
        and (storage.foldername(name))[1] = s.id::text
    )
  );

-- Teachers can read submissions in their groups
create policy "Teachers can read submission attachments"
  on storage.objects for select
  using (
    bucket_id = 'submission-attachments'
    and exists (
      select 1 from public.submissions s
      join public.assignments a on a.id = s.assignment_id
      where a.created_by = auth.uid()
        and (storage.foldername(name))[1] = s.id::text
    )
  );

-- Students can upload submission attachments
create policy "Students can upload submission attachments"
  on storage.objects for insert
  with check (
    bucket_id = 'submission-attachments'
    and exists (
      select 1 from public.submissions s
      where s.student_id = auth.uid()
        and (storage.foldername(name))[1] = s.id::text
    )
  );

-- ============================================
-- Community media bucket (Public)
-- ============================================

-- Anyone can view community media
create policy "Community media is publicly accessible"
  on storage.objects for select
  using (bucket_id = 'community-media');

-- Verified teachers can upload community media
create policy "Verified teachers can upload community media"
  on storage.objects for insert
  with check (
    bucket_id = 'community-media'
    and exists (
      select 1 from public.teacher_profiles tp
      where tp.id = auth.uid() and tp.is_verified = true
    )
  );

-- ============================================
-- Verification docs bucket (Private)
-- ============================================

-- Only the uploading teacher and service role can read
create policy "Teachers can read own verification docs"
  on storage.objects for select
  using (
    bucket_id = 'verification-docs'
    and auth.uid()::text = (storage.foldername(name))[1]
  );

-- Teachers can upload verification docs
create policy "Teachers can upload verification docs"
  on storage.objects for insert
  with check (
    bucket_id = 'verification-docs'
    and auth.uid()::text = (storage.foldername(name))[1]
  );
