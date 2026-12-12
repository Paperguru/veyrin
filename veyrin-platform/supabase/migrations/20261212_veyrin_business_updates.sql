-- Veyrin business/admin/content upgrades
alter table public.courses add column if not exists pdf_path text;
alter table public.courses add column if not exists pdf_file_name text;
alter table public.materials add column if not exists price integer default 0;

create table if not exists public.interview_categories (
  id uuid primary key default gen_random_uuid(),
  name text unique not null,
  access_type text not null default 'free',
  price integer not null default 0,
  course_id uuid references public.courses(id) on delete set null,
  published boolean not null default true,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);
alter table public.interview_categories enable row level security;
drop policy if exists "published interview categories public" on public.interview_categories;
create policy "published interview categories public" on public.interview_categories for select using (published=true);

create table if not exists public.site_settings (
  key text primary key,
  value text not null default '',
  updated_at timestamptz not null default now()
);
alter table public.site_settings enable row level security;
drop policy if exists "public site settings read" on public.site_settings;
create policy "public site settings read" on public.site_settings for select using (true);

insert into public.interview_categories(name,access_type,price,published) values
('AI Engineer','free',0,true),('GenAI','free',0,true),('Agentic AI','free',0,true),('RAG','free',0,true),('LLM','free',0,true),('Machine Learning','free',0,true),('Data Science','free',0,true),('Python','free',0,true),('System Design','free',0,true),('MCP','free',0,true),('AI Security','free',0,true),('Evaluation','free',0,true)
on conflict (name) do nothing;

insert into public.site_settings(key,value) values
('youtube_channel_url','https://www.youtube.com/@WhatsBehindAI')
on conflict (key) do nothing;

notify pgrst,'reload schema';
