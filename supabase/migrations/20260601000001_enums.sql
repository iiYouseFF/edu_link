-- ============================================
-- MIGRATION 001: Enumerated Types
-- ============================================

create type public.user_role as enum ('teacher','student','parent');
create type public.member_status as enum ('active','removed');
create type public.rate_type as enum ('per_session','fixed_monthly');
create type public.payment_method as enum ('cash','transfer','other');
create type public.payment_status as enum ('pending','paid','overdue');
create type public.attendance_status as enum ('present','absent','late');
create type public.attachment_type as enum ('pdf','image','link','voice_note');
create type public.notification_type as enum ('payment_reminder','assignment','grade','attendance','community');
create type public.post_type as enum ('text','video');
create type public.video_status as enum ('processing','ready','failed');
create type public.report_status as enum ('open','reviewed','dismissed');
