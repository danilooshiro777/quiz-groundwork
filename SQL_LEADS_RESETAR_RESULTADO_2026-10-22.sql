-- Segunda migração de 2026-10-22: respostas novas zeram o resultado antigo.
-- Rode DEPOIS de SQL_LEADS_MIGRACAO_2026-10-22.sql (já aplicada). Reversão: SQL_LEADS_RESETAR_RESULTADO_ROLLBACK_2026-10-22.sql
--
-- Problema: quando a mesma pessoa (mesmo e-mail) refaz o quiz, as respostas da linha são trocadas pelas novas, mas
-- vilão, persona e `completed` da vez anterior ficavam (o `coalesce` mantém o valor antigo quando o novo vem vazio).
-- Se ela abandonasse no portão do e-mail, a linha ficava com respostas novas e resultado velho, que não combinam.
--
-- Agora: se as respostas que chegam são DIFERENTES das guardadas, vilão, persona e `completed` passam a valer só o que
-- vier na mesma chamada (vazio / false até o resultado novo). Se as respostas são as mesmas (e-mail -> nome ->
-- resultado do mesmo preenchimento), nada é zerado e o `coalesce` de antes continua valendo.
-- O nome não é zerado: quem volta com o mesmo e-mail é a mesma pessoa.
-- É um único `create or replace` (mesma assinatura): atômico, mantém as permissões, e se der erro nada muda.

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

  -- a pessoa corrigiu o e-mail para um que já existe em outra linha: vale a linha desse e-mail
  if r_lead is not null and r_email is not null and r_lead <> r_email then
    delete from public.leads where id = r_lead;
    r_lead := null;
  end if;

  if r_lead is not null then
    update public.leads set
      email = e,
      name = coalesce(p_name, name),
      completed = case when p_answers is not null and p_answers is distinct from answers
                       then coalesce(p_completed, false) else coalesce(p_completed, completed) end,
      villain = case when p_answers is not null and p_answers is distinct from answers
                     then p_villain else coalesce(p_villain, villain) end,
      persona = case when p_answers is not null and p_answers is distinct from answers
                     then p_persona else coalesce(p_persona, persona) end,
      answers = coalesce(p_answers, answers),
      updated_at = now()
    where id = r_lead;
  elsif r_email is not null then
    update public.leads set
      lead_id = coalesce(p_lead_id, lead_id),
      name = coalesce(p_name, name),
      completed = case when p_answers is not null and p_answers is distinct from answers
                       then coalesce(p_completed, false) else coalesce(p_completed, completed) end,
      villain = case when p_answers is not null and p_answers is distinct from answers
                     then p_villain else coalesce(p_villain, villain) end,
      persona = case when p_answers is not null and p_answers is distinct from answers
                     then p_persona else coalesce(p_persona, persona) end,
      answers = coalesce(p_answers, answers),
      updated_at = now()
    where id = r_email;
  else
    insert into public.leads (email, name, answers, completed, villain, persona, lead_id)
    values (e, p_name, p_answers, coalesce(p_completed, false), p_villain, p_persona, p_lead_id);
  end if;
end;
$f$;
