-- ============================================================
-- Banana UPSC App - Initial Database Schema
-- Run this in your Supabase SQL editor
-- ============================================================

-- Enable UUID extension
create extension if not exists "uuid-ossp";

-- ============================================================
-- Profiles (extends auth.users)
-- ============================================================
create table if not exists public.profiles (
  id uuid references auth.users on delete cascade primary key,
  name text not null default '',
  email text not null default '',
  graduation_background text,
  optional_subject text,
  attempt_stage text, -- 'Beginner' | 'Gave' | 'Mains'
  target_year integer,
  attempt_number integer,
  onboarding_complete boolean not null default false,
  created_at timestamptz not null default now()
);

alter table public.profiles enable row level security;

create policy "Users can view own profile"
  on public.profiles for select
  using (auth.uid() = id);

create policy "Users can insert own profile"
  on public.profiles for insert
  with check (auth.uid() = id);

create policy "Users can update own profile"
  on public.profiles for update
  using (auth.uid() = id);

-- ============================================================
-- Diagnostics
-- ============================================================
create table if not exists public.diagnostics (
  id uuid primary key default uuid_generate_v4(),
  user_id uuid not null references public.profiles on delete cascade,
  subject text not null,
  accuracy numeric(5, 2) not null default 0,
  time_taken integer not null default 0, -- seconds
  created_at timestamptz not null default now()
);

alter table public.diagnostics enable row level security;

create policy "Users can manage own diagnostics"
  on public.diagnostics for all
  using (auth.uid() = user_id)
  with check (auth.uid() = user_id);

-- ============================================================
-- Roadmaps
-- ============================================================
create table if not exists public.roadmaps (
  id uuid primary key default uuid_generate_v4(),
  user_id uuid not null references public.profiles on delete cascade unique,
  weeks jsonb not null default '{}'::jsonb,
  generated_at timestamptz not null default now()
);

alter table public.roadmaps enable row level security;

create policy "Users can manage own roadmap"
  on public.roadmaps for all
  using (auth.uid() = user_id)
  with check (auth.uid() = user_id);

-- ============================================================
-- Daily Tasks
-- ============================================================
create table if not exists public.daily_tasks (
  id uuid primary key default uuid_generate_v4(),
  user_id uuid not null references public.profiles on delete cascade,
  date date not null,
  task_title text not null,
  task_type text not null default 'study', -- 'study' | 'revision' | 'pyq'
  subject text not null default 'General',
  completed boolean not null default false,
  xp_value integer not null default 10,
  created_at timestamptz not null default now()
);

alter table public.daily_tasks enable row level security;

create policy "Users can manage own daily tasks"
  on public.daily_tasks for all
  using (auth.uid() = user_id)
  with check (auth.uid() = user_id);

create index if not exists daily_tasks_user_date_idx on public.daily_tasks (user_id, date);

-- ============================================================
-- User XP & Gamification
-- ============================================================
create table if not exists public.user_xp (
  user_id uuid references public.profiles on delete cascade primary key,
  total_xp integer not null default 0,
  level integer not null default 1,
  streak_days integer not null default 0,
  last_active_date date,
  badges jsonb not null default '[]'::jsonb
);

alter table public.user_xp enable row level security;

create policy "Users can manage own XP"
  on public.user_xp for all
  using (auth.uid() = user_id)
  with check (auth.uid() = user_id);

-- ============================================================
-- Chat Messages
-- ============================================================
create table if not exists public.chat_messages (
  id uuid primary key default uuid_generate_v4(),
  user_id uuid not null references public.profiles on delete cascade,
  role text not null, -- 'user' | 'model'
  content text not null,
  created_at timestamptz not null default now()
);

alter table public.chat_messages enable row level security;

create policy "Users can manage own chat messages"
  on public.chat_messages for all
  using (auth.uid() = user_id)
  with check (auth.uid() = user_id);

create index if not exists chat_messages_user_date_idx on public.chat_messages (user_id, created_at);

-- ============================================================
-- Auto-create profile on user signup (trigger)
-- ============================================================
create or replace function public.handle_new_user()
returns trigger as $$
begin
  insert into public.profiles (id, name, email)
  values (
    new.id,
    coalesce(new.raw_user_meta_data->>'full_name', split_part(new.email, '@', 1)),
    new.email
  )
  on conflict (id) do nothing;
  return new;
end;
$$ language plpgsql security definer;

create or replace trigger on_auth_user_created
  after insert on auth.users
  for each row execute procedure public.handle_new_user();
