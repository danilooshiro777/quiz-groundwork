-- Reversão da migração de 2026-10-22 (SQL_LEADS_MIGRACAO_2026-10-22.sql).
-- Restaura a função upsert_lead exatamente como estava antes (definição lida do banco em 2026-10-22)
-- e remove o que a migração acrescentou.

begin;

drop function if exists public.upsert_lead(text, text, jsonb, boolean, text, text, uuid);

create function public.upsert_lead(
  p_email text,
  p_name text default null::text,
  p_answers jsonb default null::jsonb,
  p_completed boolean default null::boolean,
  p_villain text default null::text,
  p_persona text default null::text
) returns void
language plpgsql
security definer
set search_path to 'public'
as $f$
begin
  insert into public.leads (email, name, answers, completed, villain, persona)
  values (p_email, p_name, p_answers, coalesce(p_completed, false), p_villain, p_persona)
  on conflict (email) do update set
    name = coalesce(excluded.name, public.leads.name),
    answers = coalesce(excluded.answers, public.leads.answers),
    completed = coalesce(excluded.completed, public.leads.completed),
    villain = coalesce(excluded.villain, public.leads.villain),
    persona = coalesce(excluded.persona, public.leads.persona),
    updated_at = now();
end;
$f$;

revoke all on function public.upsert_lead(text, text, jsonb, boolean, text, text) from public;
grant execute on function public.upsert_lead(text, text, jsonb, boolean, text, text) to anon, authenticated;

alter table public.leads drop constraint if exists leads_email_normalized;
drop index if exists public.leads_email_lower_key;
drop index if exists public.leads_lead_id_key;
alter table public.leads drop column if exists lead_id;

commit;
