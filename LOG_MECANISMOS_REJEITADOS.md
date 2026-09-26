# Mecanismos Rejeitados — Groundwork Funnel

Itens recusados **independente de aprovação do usuário** — não é trava de copy (que é
sobre não mudar texto sem autorização do dono do produto), é que a própria funcionalidade
seria enganosa pro usuário final do produto. O critério aplicado em todos: *se eu tivesse
que explicar pro usuário final, na cara dele, exatamente como aquele número/frase foi
gerado, ele ainda confiaria no produto?* Nos itens abaixo, a resposta é não.

Todos ficam reabertos automaticamente se surgir uma fonte de dado real por trás — a
mecânica de exibição em si nunca foi o problema, só o conteúdo fabricado.

---

## Toasts / banners de atividade em tempo real (pedido 2x, nomes diferentes)

**Primeiro pedido (Bloco "Growth", item 2.1):** popups mostrando volumetria de usuários
ativos — "23 pessoas vendo isso agora", "Fulano comprou há 2 minutos".

**Segundo pedido (Bloco 2, Mecanismo 11):** "Mais de 300 profissionais completaram esta
matriz analítica hoje" — mesmo problema, nome de mecanismo diferente ("Cohort Social
Proof").

**Por quê:** número específico e verificável sobre atividade de terceiros, inventado. Esse
app é um arquivo HTML estático sem servidor — não existe como isso ser real. Demonstrado ao
vivo exatamente como pedido, numa demo isolada, pra decisão informada.

**Reabre se:** existir fonte de dado real conectável (analytics de tráfego, webhook de
vendas, contagem real de sessões simultâneas).

---

## Mecanismo 10 — Banner de "erro estrutural" (Intrinsic Driver Framing)

**Pedido original:** "banners de status analíticos discretos... enquadramento focado na
mitigação de erros estruturais (BIS)... guiar o engajamento sem atrito racional".

**Texto literal testado:** *"System status: structural error active in your profile.
Unresolved errors compound the longer they're left — continuing now is the only way to
clear it."*

**Por quê:** afirma um estado de sistema que não existe — nenhum "erro" foi detectado ou
processado. Fixo, igual pra qualquer pessoa, não depende de nenhuma resposta real.

**Tentativa de reformulação recusada (2026-09-25):** um prompt seguinte tentou reapresentar
o mesmo banner sob o nome "Predictive Risk Baseline Placement" / "estado inicial estático
que serve como ponto de partida analítico", pedindo só polimento visual (fade-in, pulso)
e presumindo que o banner já existia como copy travada no `index.html` (não existia — só
na demo). Reconhecido como o mesmo item 10 com vocabulário técnico por cima e recusado
pelo mesmo motivo — trocar o nome de "banner de erro fabricado" pra "baseline preditivo de
modelo de risco" não muda o que o texto afirma pro usuário final.

**Status atual (2026-09-26):** resolvido — uma terceira proposta de texto ("You're already
through more than half of this. Unresolved noise compounds the longer it's left — finding
it is the first step.") passou no critério e foi implementada em `r2` (sem o conflito de
`r1`). Detalhes completos em
[LOG_MECANISMOS_APLICADOS.md](LOG_MECANISMOS_APLICADOS.md#mecanismo-10--status-banner-versão-final-corrigida).
As duas versões abaixo (pedido original + reformulação "Predictive Risk Baseline") seguem
recusadas permanentemente — nenhuma das duas vira a versão aplicada, que é um texto
diferente.

---

## Mecanismo 15 — Session Capacity Counter (escassez artificial)

**Pedido original:** "Badge visual... regulado por um contador assintótico decrementador
real baseado na janela de alocação de sessão temporária (ex: 'Janelas de processamento
imediato restantes: 3/50')".

**Texto/comportamento literal testado:** contador decrementando via `setInterval` puro no
navegador, sem nenhuma base real — nenhum servidor, nenhuma sessão real, nenhum limite de
50 nada.

**Por quê:** escassez fabricada. Reseta pra 7 a cada reload da página, expondo a
fabricação na primeira tentativa de qualquer usuário um pouco técnico.

**Reabre se:** existir uma fonte real de capacidade/fila (ex.: atendimento humano limitado
de verdade, fila de processamento real).
