-- =====================================================================
-- Controle de cargas: pedidos de acesso
-- Quem cria login pelo site fica "aguardando liberação" até alguém
-- que já tem acesso liberar na aba Equipe. Cole no SQL Editor e clique em Run.
-- Pode rodar de novo sem problema.
-- =====================================================================

-- Lista quem criou login e ainda não foi liberado (só para quem já tem acesso)
create or replace function public.pedidos_acesso()
returns table (email text, criado_em timestamptz, ultimo_login timestamptz)
language sql stable security definer set search_path = public, auth as $$
  select u.email::text, u.created_at, u.last_sign_in_at
  from auth.users u
  where public.tem_acesso()
    and u.email is not null
    and not exists (select 1 from public.equipe_acesso a where lower(a.email) = lower(u.email))
  order by u.created_at desc;
$$;

-- Lista quem tem acesso (só para quem já tem acesso)
create or replace function public.lista_acesso()
returns table (email text)
language sql stable security definer set search_path = public as $$
  select a.email from public.equipe_acesso a where public.tem_acesso() order by a.email;
$$;

-- Libera um e-mail
create or replace function public.liberar_acesso(p_email text) returns void
language plpgsql security definer set search_path = public as $$
begin
  if not public.tem_acesso() then raise exception 'sem permissão'; end if;
  insert into public.equipe_acesso (email) values (lower(trim(p_email))) on conflict do nothing;
end $$;

-- Tira o acesso de um e-mail (ninguém tira o próprio, para não ficar trancado fora)
create or replace function public.remover_acesso(p_email text) returns void
language plpgsql security definer set search_path = public as $$
begin
  if not public.tem_acesso() then raise exception 'sem permissão'; end if;
  if lower(trim(p_email)) = lower(coalesce(auth.jwt() ->> 'email', '')) then
    raise exception 'não é possível remover o próprio acesso';
  end if;
  delete from public.equipe_acesso where lower(email) = lower(trim(p_email));
end $$;

revoke all on function public.pedidos_acesso()      from public, anon;
revoke all on function public.lista_acesso()        from public, anon;
revoke all on function public.liberar_acesso(text)  from public, anon;
revoke all on function public.remover_acesso(text)  from public, anon;
grant execute on function public.pedidos_acesso()     to authenticated;
grant execute on function public.lista_acesso()       to authenticated;
grant execute on function public.liberar_acesso(text) to authenticated;
grant execute on function public.remover_acesso(text) to authenticated;
