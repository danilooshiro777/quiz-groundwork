-- Limpeza dos envios de teste de 2026-10-22: apaga SÓ as linhas de teste
-- (e-mails claude-teste-...@example.com e old-client-...@example.com). O total final deve ser 0.

delete from public.leads
where email like 'claude-teste-%@example.com'
   or email like 'old-client-%@example.com';

select count(*) as total_de_leads from public.leads;
