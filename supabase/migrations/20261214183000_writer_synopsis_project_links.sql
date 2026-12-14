create table if not exists public.writer_synopsis_projects (
  synopsis_id uuid not null references public.writer_synopses(id) on delete cascade,
  project_id uuid not null references public.writer_projects(id) on delete cascade,
  user_id uuid not null references auth.users(id) on delete cascade,
  created_at timestamptz not null default now(),
  primary key (synopsis_id, project_id)
);
create index if not exists writer_synopsis_projects_user_project_idx on public.writer_synopsis_projects(user_id, project_id);
alter table public.writer_synopsis_projects enable row level security;
drop policy if exists writer_synopsis_projects_select_own on public.writer_synopsis_projects;
drop policy if exists writer_synopsis_projects_insert_own on public.writer_synopsis_projects;
drop policy if exists writer_synopsis_projects_delete_own on public.writer_synopsis_projects;
drop policy if exists writer_synopsis_projects_update_own on public.writer_synopsis_projects;
create policy writer_synopsis_projects_select_own on public.writer_synopsis_projects for select using (user_id = (select auth.uid()));
create policy writer_synopsis_projects_insert_own on public.writer_synopsis_projects for insert with check (
  user_id = (select auth.uid())
  and exists (select 1 from public.writer_synopses s where s.id = synopsis_id and s.user_id = (select auth.uid()))
  and exists (select 1 from public.writer_projects p where p.id = project_id and p.user_id = (select auth.uid()))
);
create policy writer_synopsis_projects_delete_own on public.writer_synopsis_projects for delete using (user_id = (select auth.uid()));
create policy writer_synopsis_projects_update_own on public.writer_synopsis_projects for update using (user_id = (select auth.uid()))
with check (
  user_id = (select auth.uid())
  and exists (select 1 from public.writer_synopses s where s.id = synopsis_id and s.user_id = (select auth.uid()))
  and exists (select 1 from public.writer_projects p where p.id = project_id and p.user_id = (select auth.uid()))
);
insert into public.writer_synopsis_projects(synopsis_id, project_id, user_id)
select s.id, s.project_id, s.user_id from public.writer_synopses s
where s.project_id is not null
on conflict (synopsis_id, project_id) do nothing;
