-- Reversão de SQL_LEADS_RESETAR_RESULTADO_2026-10-22.sql: volta a função upsert_lead à versão da primeira migração
-- (SQL_LEADS_MIGRACAO_2026-10-22.sql), em que o resultado antigo é mantido quando chegam respostas novas.

create or replace function public.upsert_lead(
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
