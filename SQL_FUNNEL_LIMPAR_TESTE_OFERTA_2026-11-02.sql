-- Limpeza dos eventos de teste da oferta (2026-11-02): apaga SÓ a sessão de teste fixa.
-- Só é preciso rodar se o teste de envio ao banco de produção for feito.

delete from public.funnel_events
where session_id = '00000000-0000-4000-8000-00000000c0de';

select count(*) as linhas_de_teste_restantes
from public.funnel_events
where session_id = '00000000-0000-4000-8000-00000000c0de';
