create table public.likes (
  video_id bigint not null references public.videos(id) on delete cascade,
  voter uuid not null,
  primary key (video_id, voter)
);
create table public.comments (
  id bigint generated always as identity primary key,
  video_id bigint not null references public.videos(id) on delete cascade,
  name text not null check (char_length(name) between 1 and 40),
  body text not null check (char_length(body) between 1 and 500),
  created_at timestamptz not null default now()
);
alter table public.likes enable row level security;
alter table public.comments enable row level security;
revoke all on public.likes, public.comments from anon, authenticated;
grant select, insert on public.likes to anon;
grant select on public.comments to anon;
grant insert (video_id, name, body) on public.comments to anon;
create policy "see likes" on public.likes for select to anon using (true);
create policy "add likes" on public.likes for insert to anon with check (exists (select 1 from public.videos v where v.id = video_id));
create policy "see comments" on public.comments for select to anon using (true);
create policy "add comments" on public.comments for insert to anon with check (exists (select 1 from public.videos v where v.id = video_id));
