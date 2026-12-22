create table public.videos (
  id bigint generated always as identity primary key,
  title text not null check (char_length(title) between 1 and 100),
  channel text not null check (char_length(channel) between 1 and 40),
  path text not null unique,
  approved boolean not null default true, -- use false to approve each video yourself
  created_at timestamptz not null default now()
);
alter table public.videos enable row level security;
revoke all on public.videos from anon, authenticated;
grant select on public.videos to anon;
grant insert (title, channel, path) on public.videos to anon;
create policy "see approved" on public.videos for select to anon using (approved);
create policy "add videos" on public.videos for insert to anon with check (true);

insert into storage.buckets (id, name, public, file_size_limit, allowed_mime_types)
values ('videos', 'videos', true, 52428800, array['video/mp4','video/webm']);
create policy "upload videos" on storage.objects for insert to anon with check (bucket_id = 'videos');
