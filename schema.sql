-- Campus Companion — Supabase schema
-- Run this once in your Supabase project's SQL Editor (see SUPABASE_SETUP.md).
-- Creates every table the app needs, plus Row Level Security (RLS) policies
-- that are the *real* enforcement of "students can't post announcements" —
-- not just something the Flutter app politely agrees not to do.

-- ---------------------------------------------------------------------
-- profiles: one row per user, keyed by their Supabase Auth id
-- ---------------------------------------------------------------------
create table profiles (
  id uuid references auth.users on delete cascade primary key,
  name text not null default '',
  email text not null default '',
  course text default 'Undeclared',
  level text default '100 Level',
  role text default 'student' check (role in ('student', 'lecturer', 'admin'))
);

alter table profiles enable row level security;

create policy "Users can view own profile"
  on profiles for select using (auth.uid() = id);
create policy "Users can insert own profile"
  on profiles for insert with check (auth.uid() = id);
create policy "Users can update own profile"
  on profiles for update using (auth.uid() = id);

-- ---------------------------------------------------------------------
-- courses: attendance tracking, one row per course per student
-- ---------------------------------------------------------------------
create table courses (
  id uuid default gen_random_uuid() primary key,
  user_id uuid references auth.users not null,
  name text not null,
  code text not null,
  color_index int default 0,
  attended int default 0,
  total int default 0
);

alter table courses enable row level security;

create policy "Users manage their own courses"
  on courses for all
  using (auth.uid() = user_id)
  with check (auth.uid() = user_id);

-- ---------------------------------------------------------------------
-- tasks: assignments/deadlines, one row per task per student
-- ---------------------------------------------------------------------
create table tasks (
  id uuid default gen_random_uuid() primary key,
  user_id uuid references auth.users not null,
  title text not null,
  subject text not null,
  due_date timestamptz not null,
  completed boolean default false,
  priority text default 'medium' check (priority in ('low', 'medium', 'high'))
);

alter table tasks enable row level security;

create policy "Users manage their own tasks"
  on tasks for all
  using (auth.uid() = user_id)
  with check (auth.uid() = user_id);

-- ---------------------------------------------------------------------
-- gpa_entries: one row per course-grade entry per student
-- ---------------------------------------------------------------------
create table gpa_entries (
  id uuid default gen_random_uuid() primary key,
  user_id uuid references auth.users not null,
  course text not null,
  credit_units numeric not null,
  grade text not null check (grade in ('A', 'B', 'C', 'D', 'E', 'F'))
);

alter table gpa_entries enable row level security;

create policy "Users manage their own gpa entries"
  on gpa_entries for all
  using (auth.uid() = user_id)
  with check (auth.uid() = user_id);

-- ---------------------------------------------------------------------
-- timetable: weekly class schedule, one row per class per student
-- ---------------------------------------------------------------------
create table timetable (
  id uuid default gen_random_uuid() primary key,
  user_id uuid references auth.users not null,
  day text not null,
  start_time text not null,
  end_time text not null,
  course text not null,
  room text default 'TBA',
  color_index int default 0
);

alter table timetable enable row level security;

create policy "Users manage their own timetable"
  on timetable for all
  using (auth.uid() = user_id)
  with check (auth.uid() = user_id);

-- ---------------------------------------------------------------------
-- announcements: SHARED across every student — this is the "admin server"
-- part. Every signed-in user can read it; only admin/lecturer profiles can
-- write to it. That check happens here, in the database, not in the app.
-- ---------------------------------------------------------------------
create table announcements (
  id uuid default gen_random_uuid() primary key,
  title text not null,
  body text not null,
  category text default 'School' check (category in ('School', 'Class', 'Event', 'Exam')),
  posted_at timestamptz default now(),
  posted_by text default 'Admin',
  posted_by_uid uuid references auth.users default auth.uid()
);

alter table announcements enable row level security;

create policy "Any signed-in user can read announcements"
  on announcements for select
  using (auth.role() = 'authenticated');

create policy "Only admin/lecturer profiles can post announcements"
  on announcements for insert
  with check (
    exists (
      select 1 from profiles
      where profiles.id = auth.uid()
      and profiles.role in ('admin', 'lecturer')
    )
  );

create policy "Only admin/lecturer profiles can delete announcements"
  on announcements for delete
  using (
    exists (
      select 1 from profiles
      where profiles.id = auth.uid()
      and profiles.role in ('admin', 'lecturer')
    )
  );

-- ---------------------------------------------------------------------
-- Realtime: enable live sync for the tables the app subscribes to via
-- .stream() (see lib/providers/app_state.dart). Without this, reads/writes
-- still work, but changes won't push to other open sessions automatically.
-- ---------------------------------------------------------------------
alter publication supabase_realtime add table courses;
alter publication supabase_realtime add table tasks;
alter publication supabase_realtime add table gpa_entries;
alter publication supabase_realtime add table timetable;
alter publication supabase_realtime add table announcements;
