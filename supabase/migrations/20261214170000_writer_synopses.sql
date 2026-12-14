create table if not exists public.writer_synopses (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references auth.users(id) on delete cascade,
  project_id uuid null references public.writer_projects(id) on delete set null,
  title text not null default 'Новый синопсис' check (char_length(title) between 1 and 200),
  kind text not null default 'novel' check (kind in ('novel','short_story','chapter_outline','plotline','character_arc','other')),
  status text not null default 'draft' check (status in ('draft','in_progress','ready')),
  premise text not null default '' check (char_length(premise) <= 5000),
  synopsis text not null default '' check (char_length(synopsis) <= 30000),
  chapter_outline text not null default '' check (char_length(chapter_outline) <= 50000),
  plot_lines text not null default '' check (char_length(plot_lines) <= 30000),
  character_arcs text not null default '' check (char_length(character_arcs) <= 30000),
  editorial_notes text not null default '' check (char_length(editorial_notes) <= 20000),
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create index if not exists writer_synopses_user_updated_idx
  on public.writer_synopses (user_id, updated_at desc);
create index if not exists writer_synopses_project_idx
  on public.writer_synopses (project_id) where project_id is not null;

alter table public.writer_synopses enable row level security;
revoke all on public.writer_synopses from anon, public;
grant select, insert, update, delete on public.writer_synopses to authenticated;

drop policy if exists writer_synopses_select_own on public.writer_synopses;
create policy writer_synopses_select_own on public.writer_synopses
  for select to authenticated using ((select auth.uid()) = user_id);

drop policy if exists writer_synopses_insert_own on public.writer_synopses;
create policy writer_synopses_insert_own on public.writer_synopses
  for insert to authenticated
  with check (
    (select auth.uid()) = user_id
    and (project_id is null or exists (
      select 1 from public.writer_projects p
      where p.id = project_id and p.user_id = (select auth.uid())
    ))
  );

drop policy if exists writer_synopses_update_own on public.writer_synopses;
create policy writer_synopses_update_own on public.writer_synopses
  for update to authenticated
  using ((select auth.uid()) = user_id)
  with check (
    (select auth.uid()) = user_id
    and (project_id is null or exists (
      select 1 from public.writer_projects p
      where p.id = project_id and p.user_id = (select auth.uid())
    ))
  );

drop policy if exists writer_synopses_delete_own on public.writer_synopses;
create policy writer_synopses_delete_own on public.writer_synopses
  for delete to authenticated using ((select auth.uid()) = user_id);
