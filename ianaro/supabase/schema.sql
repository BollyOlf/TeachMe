-- À coller dans Supabase > SQL Editor. Même structure que la base SQLite de l'app.
create table public.series (id text primary key, label text not null, icon text not null, tint text not null, position int not null default 0);
create table public.subjects (id text primary key, name text not null, icon text not null, tint text not null, position int not null default 0);
create table public.serie_subjects (
  serie_id text not null references public.series(id) on delete cascade,
  subject_id text not null references public.subjects(id) on delete cascade,
  position int not null default 0,
  primary key (serie_id, subject_id)
);
create table public.lessons (
  id text primary key, subject_id text not null references public.subjects(id) on delete cascade,
  chapter int not null, title text not null, summary text not null default '',
  duration_min int not null default 10,
  content jsonb not null default '[]'  -- [{"t":"h|p|li|tip","text":"..."}]
);
create table public.quizzes (id text primary key, subject_id text not null references public.subjects(id) on delete cascade, title text not null);
create table public.questions (
  id text primary key, quiz_id text not null references public.quizzes(id) on delete cascade,
  position int not null default 0, prompt text not null,
  options jsonb not null,            -- ["A","B","C","D"]
  answer_index int not null, explanation text not null default ''
);
create table public.tips (id text primary key, title text not null, body text not null, category text not null default '');

-- Lecture publique du contenu
do $$
declare t text;
begin
  foreach t in array array['series','subjects','serie_subjects','lessons','quizzes','questions','tips'] loop
    execute format('alter table public.%I enable row level security', t);
    execute format('create policy "lecture publique" on public.%I for select using (true)', t);
  end loop;
end $$;
