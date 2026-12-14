alter table public.writer_synopses
  add column if not exists analysis_report jsonb,
  add column if not exists last_analyzed_at timestamptz;
