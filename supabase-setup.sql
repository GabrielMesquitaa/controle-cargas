-- =====================================================================
-- Controle de cargas: tabela e regras de acesso no Supabase
-- Cole tudo no SQL Editor (New query) e clique em Run.
-- ANTES: na última parte, troque SEU-EMAIL@exemplo.com pelo(s) e-mail(s)
-- de quem vai usar o sistema. Pode rodar de novo sem problema.
-- =====================================================================

-- 1. Lista de e-mails que podem ver e mexer nos dados
create table if not exists public.equipe_acesso (
  email text primary key
);
alter table public.equipe_acesso enable row level security;
revoke all on public.equipe_acesso from anon, authenticated, public;

-- Diz se quem está logado está na lista acima
create or replace function public.tem_acesso() returns boolean
language sql stable security definer set search_path = public as $$
  select exists (
    select 1 from public.equipe_acesso
    where lower(email) = lower(coalesce(auth.jwt() ->> 'email', ''))
  );
$$;
revoke all on function public.tem_acesso() from public, anon;
grant execute on function public.tem_acesso() to authenticated;

-- 2. Os dados do sistema (cargas, retidas, parciais, dados SEFAZ, configuração)
create table if not exists public.registros (
  colecao        text not null check (colecao in ('cargas','retidas','parciais','sefaz','config')),
  id             text not null,
  dados          jsonb not null,
  atualizado_em  timestamptz not null default now(),
  atualizado_por text,
  primary key (colecao, id)
);
alter table public.registros enable row level security;

-- Sem login (ou fora da lista): não vê nem altera nada
revoke all on public.registros from anon, public;
grant select, insert, update, delete on public.registros to authenticated;

drop policy if exists "equipe le"     on public.registros;
drop policy if exists "equipe insere" on public.registros;
drop policy if exists "equipe altera" on public.registros;
drop policy if exists "equipe apaga"  on public.registros;
create policy "equipe le"     on public.registros for select to authenticated using (public.tem_acesso());
create policy "equipe insere" on public.registros for insert to authenticated with check (public.tem_acesso());
create policy "equipe altera" on public.registros for update to authenticated using (public.tem_acesso()) with check (public.tem_acesso());
create policy "equipe apaga"  on public.registros for delete to authenticated using (public.tem_acesso());

-- Grava sozinho quando e quem alterou cada registro
create or replace function public.marca_alteracao() returns trigger
language plpgsql set search_path = public as $$
begin
  new.atualizado_em  := now();
  new.atualizado_por := auth.jwt() ->> 'email';
  return new;
end $$;
drop trigger if exists registros_marca on public.registros;
create trigger registros_marca before insert or update on public.registros
  for each row execute function public.marca_alteracao();

-- 3. Atualização ao vivo (quem está com o site aberto vê as mudanças na hora)
do $$
begin
  if not exists (select 1 from pg_publication_tables
                 where pubname = 'supabase_realtime' and schemaname = 'public' and tablename = 'registros') then
    alter publication supabase_realtime add table public.registros;
  end if;
end $$;

-- 4. Quem pode usar: TROQUE pelos e-mails da equipe, separados por vírgula
--    Ex.: ('fulano@empresa.com'), ('ciclano@empresa.com')
insert into public.equipe_acesso (email) values
  ('SEU-EMAIL@exemplo.com')
on conflict do nothing;
