-- ============================================
-- MIGRATION 006: Performance Indexes
-- ============================================

-- profiles
create index idx_profiles_role on public.profiles(role);

-- class_groups
create index idx_class_groups_teacher_id on public.class_groups(teacher_id);

-- invite_codes
create index idx_invite_codes_code on public.invite_codes(code);
create index idx_invite_codes_group_id on public.invite_codes(group_id);

-- group_members
create index idx_group_members_group_id on public.group_members(group_id);
create index idx_group_members_student_id on public.group_members(student_id);

-- session_rates
create index idx_session_rates_group_id on public.session_rates(group_id);

-- class_sessions
create index idx_class_sessions_group_id on public.class_sessions(group_id);
create index idx_class_sessions_date on public.class_sessions(session_date);

-- attendance_records
create index idx_attendance_records_session_id on public.attendance_records(session_id);
create index idx_attendance_records_student_id on public.attendance_records(student_id);

-- payments
create index idx_payments_student_id on public.payments(student_id);
create index idx_payments_group_id on public.payments(group_id);
create index idx_payments_teacher_id on public.payments(teacher_id);
create index idx_payments_status on public.payments(status);
create index idx_payments_due_date on public.payments(due_date);

-- notifications
create index idx_notifications_recipient_id on public.notifications(recipient_id);
create index idx_notifications_is_read on public.notifications(is_read);
create index idx_notifications_created_at on public.notifications(created_at desc);

-- assignments
create index idx_assignments_group_id on public.assignments(group_id);
create index idx_assignments_due_at on public.assignments(due_at);

-- assignment_attachments
create index idx_assignment_attachments_assignment_id on public.assignment_attachments(assignment_id);

-- submissions
create index idx_submissions_assignment_id on public.submissions(assignment_id);
create index idx_submissions_student_id on public.submissions(student_id);

-- submission_attachments
create index idx_submission_attachments_submission_id on public.submission_attachments(submission_id);

-- grades
create index idx_grades_submission_id on public.grades(submission_id);

-- posts
create index idx_posts_author_id on public.posts(author_id);
create index idx_posts_channel_id on public.posts(channel_id);
create index idx_posts_created_at on public.posts(created_at desc);

-- post_likes
create index idx_post_likes_post_id on public.post_likes(post_id);
create index idx_post_likes_user_id on public.post_likes(user_id);

-- post_saves
create index idx_post_saves_post_id on public.post_saves(post_id);
create index idx_post_saves_user_id on public.post_saves(user_id);

-- post_comments
create index idx_post_comments_post_id on public.post_comments(post_id);

-- videos
create index idx_videos_post_id on public.videos(post_id);
create index idx_videos_status on public.videos(status);

-- reports
create index idx_reports_status on public.reports(status);
