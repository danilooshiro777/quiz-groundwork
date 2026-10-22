-- Migração de 2026-10-22: leads sem duplicação e sem linha órfã.
-- Aplicada no projeto Supabase groundwork-quiz (uhendqwqvuosergjsmbc) pelo SQL Editor.
-- Reversão: SQL_LEADS_ROLLBACK_2026-10-22.sql
--
-- O que muda:
--  1. e-mail sempre normalizado (minúsculas, sem espaços) dentro da função;
--  2. e-mail inválido é recusado (erro 22023 "invalid_email"), não gravado;
--  3. `lead_id` (uuid secreto gerado no navegador, um por visita): se a pessoa corrige o e-mail,
--     a MESMA linha é atualizada, em vez de nascer uma segunda linha com o e-mail errado;
--  4. índice único em lower(email) + check de e-mail normalizado: duplicata por maiúscula/minúscula
--     passa a ser impossível no banco, não só no quiz.
-- Compatibilidade: p_lead_id tem default null, então a versão atual do quiz (que ainda não manda
-- lead_id) continua funcionando, agora com e-mail normalizado e validado.

begin;

alter table public.leads add column if not exists lead_id uuid;
create unique index if not exists leads_lead_id_key on public.leads (lead_id);
create unique index if not exists leads_email_lower_key on public.leads (lower(email));
alter table public.leads drop constraint if exists leads_email_normalized;
alter table public.leads add constraint leads_email_normalized check (email = lower(btrim(email)));

-- a assinatura muda (7º parâmetro), então a antiga sai: duas versões juntas deixariam o PostgREST ambíguo
drop function if exists public.upsert_lead(text, text, jsonb, boolean, text, text);

create function public.upsert_lead(
  p_email text,
  p_name text default null,
  p_answers jsonb default null,
  p_completed boolean default null,
  p_villain text default null,
  p_persona text default null,
  p_lead_id uuid default null
) returns void
language plpgsql
security definer
set search_path = public
as $f$
declare
  e text := lower(btrim(p_email));
  r_email uuid;
  r_lead uuid;
begin
  if e is null or e !~ '^[^\s@]+@[^\s@]+\.[^\s@]{2,}$' then
    raise exception 'invalid_email' using errcode = '22023';
  end if;

  select id into r_email from public.leads where email = e;
  if p_lead_id is not null then
    select id into r_lead from public.leads where lead_id = p_lead_id;
  end if;

  -- a pessoa corrigiu o e-mail para um que já existe em outra linha: vale a linha desse e-mail
  if r_lead is not null and r_email is not null and r_lead <> r_email then
    delete from public.leads where id = r_lead;
    r_lead := null;
  end if;

  if r_lead is not null then
    update public.leads set
      email = e,
      name = coalesce(p_name, name),
      answers = coalesce(p_answers, answers),
      completed = coalesce(p_completed, completed),
      villain = coalesce(p_villain, villain),
      persona = coalesce(p_persona, persona),
      updated_at = now()
    where id = r_lead;
  elsif r_email is not null then
    update public.leads set
      lead_id = coalesce(p_lead_id, lead_id),
      name = coalesce(p_name, name),
      answers = coalesce(p_answers, answers),
      completed = coalesce(p_completed, completed),
      villain = coalesce(p_villain, villain),
      persona = coalesce(p_persona, persona),
      updated_at = now()
    where id = r_email;
  else
    insert into public.leads (email, name, answers, completed, villain, persona, lead_id)
    values (e, p_name, p_answers, coalesce(p_completed, false), p_villain, p_persona, p_lead_id);
  end if;
end;
$f$;

revoke all on function public.upsert_lead(text, text, jsonb, boolean, text, text, uuid) from public;
grant execute on function public.upsert_lead(text, text, jsonb, boolean, text, text, uuid) to anon, authenticated;

commit;
