-- ============================================
-- MIGRATION 005: Module 4 — Professional Community
-- ============================================

-- channels: pedagogical topic categories
create table public.channels (
  id          uuid primary key default gen_random_uuid(),
  name        text not null unique,
  description text,
  icon_url    text,
  created_at  timestamptz default now()
);

-- seed default channels
insert into public.channels (name, description) values
  ('Classroom Management', 'Strategies for managing classroom behavior and engagement'),
  ('Curriculum Design', 'Lesson planning, syllabus design, and educational resources'),
  ('EdTech Tools', 'Technology tools and platforms for modern education'),
  ('Assessment & Grading', 'Grading strategies, rubrics, and assessment methods'),
  ('Student Motivation', 'Techniques for keeping students engaged and motivated'),
  ('Business Tips', 'Marketing, pricing, and growing your tutoring business'),
  ('General', 'Open discussion for all education-related topics');

-- posts: community feed content
create table public.posts (
  id         uuid primary key default gen_random_uuid(),
  author_id  uuid not null references public.profiles(id) on delete cascade,
  post_type  public.post_type default 'text',
  content    text not null,
  image_url  text,
  channel_id uuid references public.channels(id) on delete set null,
  created_at timestamptz default now()
);

-- post_likes: user likes on posts
create table public.post_likes (
  id         uuid primary key default gen_random_uuid(),
  post_id    uuid not null references public.posts(id) on delete cascade,
  user_id    uuid not null references public.profiles(id) on delete cascade,
  created_at timestamptz default now(),
  unique(post_id, user_id)
);

-- post_saves: user bookmarks on posts
create table public.post_saves (
  id         uuid primary key default gen_random_uuid(),
  post_id    uuid not null references public.posts(id) on delete cascade,
  user_id    uuid not null references public.profiles(id) on delete cascade,
  created_at timestamptz default now(),
  unique(post_id, user_id)
);

-- post_comments: comments on posts
create table public.post_comments (
  id         uuid primary key default gen_random_uuid(),
  post_id    uuid not null references public.posts(id) on delete cascade,
  author_id  uuid not null references public.profiles(id) on delete cascade,
  content    text not null,
  created_at timestamptz default now()
);

-- videos: Mux video metadata
create table public.videos (
  id            uuid primary key default gen_random_uuid(),
  post_id       uuid not null references public.posts(id) on delete cascade,
  mux_asset_id  text,
  mux_upload_id text,
  status        public.video_status default 'processing',
  video_url     text,
  created_at    timestamptz default now(),
  updated_at    timestamptz default now()
);

-- reports: moderation reports
create table public.reports (
  id          uuid primary key default gen_random_uuid(),
  post_id     uuid references public.posts(id) on delete cascade,
  comment_id  uuid references public.post_comments(id) on delete cascade,
  reported_by uuid not null references public.profiles(id) on delete cascade,
  reason      text not null,
  status      public.report_status default 'open',
  created_at  timestamptz default now(),
  check (
    (post_id is not null and comment_id is null) or
    (post_id is null and comment_id is not null)
  )
);

-- saved_posts: alias for post_saves (used in API)
create view public.saved_posts as
select * from public.post_saves;

create trigger update_videos_updated_at
  before update on public.videos
  for each row
  execute function public.update_updated_at();
