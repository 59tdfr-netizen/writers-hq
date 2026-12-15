alter table public.writer_projects
  add column if not exists synopsis text;
