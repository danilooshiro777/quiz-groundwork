# Mapa de Telas — Groundwork Funnel

Inventário de tudo que pode renderizar em cada tela do `FLOW` ([index.html:514](index.html)),
construído por auditoria estática do código (busca por todo `if(s==="...")` e toda função
de tela). Objetivo: antes de propor um mecanismo novo numa tela, checar a linha dessa tela
aqui — evita descobrir sobreposição só depois de já ter montado o mockup.

**Como manter atualizado:** toda vez que um mecanismo novo for aplicado a uma tela, rodar
`grep -n 's==="<tela>"' index.html` e `grep -n "^  <tela>(){" -A 20 index.html`, e
atualizar a linha correspondente aqui.

`FLOW = ["s0","q1","q2","q3","q4","r1","q5","rev5","q6","r2","q7","q8","rev8","q9","prime","r3","q10","load","email","name","result"]`

| # | Tela | Conteúdo base | Mecanismos condicionais | Condição de disparo |
|---|---|---|---|---|
| 1 | `s0` | Intro + "Tap to start" | **Mecanismo 14** (barra 15% + "A head start, on us."); **Mecanismo 18** (banner de retomada, substitui o conteúdo padrão) | Mecanismo 14 sempre; Mecanismo 18 só se existir `localStorage` com progresso incompleto (`0<done<10`) |
| 2 | `q1` | Pergunta 1/10 | **Mecanismo 02** (marcos 25/50/75% em `head()`), **Mecanismo 04** (`:active` scale), **T2** (pulso ao marcar), **Mecanismo 18** (toast de badge) | Marcos/badge dependem de `answeredCount()`; badge dispara ao cruzar 25/50/75/100% |
| 3 | `q2` | Pergunta 2/10 | Mesmos de `q1` | — |
| 4 | `q3` | Pergunta 3/10 (multi-select) | Mesmos de `q1` | — |
| 5 | `q4` | Pergunta 4/10 | Mesmos de `q1` + **Mecanismo 05** (auto-avanço) + **Mecanismo 06** (kicker "Naming it is how the signal starts coming through." + botão "Name it") | Auto-avanço: 360ms após clique em escolha única, sem `Continue`. Mecanismo 06 sempre presente nessa tela |
| 6 | `r1` | Texto de reforço + selo "12,783 real accounts" | **Mecanismo 01** (toast de correlação) | `predictVillain()!=="internal_block"` E correlação real (`n>=2`) — dispara ~900ms depois de chegar. Cede o toast pro Mecanismo 18 se os dois disputarem o mesmo instante (guarda `toastBusy`; hoje nunca colide de fato, ver nota abaixo). Fica 2,6s na faixa do topo e compete um pouco com o início da leitura do título; mantido assim por decisão de 2026-10-23 (ver `LOG_MECANISMOS_PENDENTES.md`) |
| 7 | `q5` | Pergunta 5/10 | Mesmos de `q1` + **Mecanismo 05** (auto-avanço, atrasado quando `toastBusy`: 2,6s se a próxima tela é revelação, 1,5s se é pergunta comum — coincide com o badge de 50%) + **Mecanismo 06** (kicker "The ones you recognize stop running in the background." + botão "Let it out") | Mecanismo 06 sempre presente nessa tela |
| 8 | `rev5` | Reveal "we kind of knew you'd pick that one" | **T3** (900ms "Tuning in"), **Mecanismo 12** (blur + "Reveal my read"), **Mecanismo 17** (tags "When does it hit hardest?") | Só existe se `predictVillain()==="internal_block"` E `q5` respondida ≠ "none" |
| 9 | `q6` | Pergunta 6/10 | Mesmos de `q1` + **Mecanismo 05** (auto-avanço) | — |
| 10 | `r2` | Stat 97.87% | **Mecanismo 13** (radar de sinal, "Your signal map so far"), **Mecanismo 10** (status banner, "You're already through more than half of this...") | Sempre |
| 11 | `q7` | Campo de idade (não é multi-choice) | **Mecanismo 02** (marcos, via `head()` em `V.q7()`), **Mecanismo 18** (toast de badge, via `oninput`) | Mesma regra de marco dos demais `q*`. **Fora do Mecanismo 05** — não é escolha única via `question()` |
| 12 | `q8` | Pergunta 8/10 | Mesmos de `q1` + **Mecanismo 01** (toast) + **Mecanismo 05** (auto-avanço, atrasado quando `toastBusy`: 2,6s se a próxima tela é revelação, 1,5s se é pergunta comum — coincide com o badge de 75% e/ou o toast do Mecanismo 01) | Toast: `predictPersona()===null` E correlação real. Mesma regra de prioridade do Mecanismo 18 que em `r1` |
| 13 | `rev8` | Reveal "confirms what we've suspected" | **T3**, **Mecanismo 12** (blur + "Reveal my read"), **pergunta de tag `q8_realness`** ("How real does it feel right now?", **obrigatória** para revelar, seleção única, guardada junto das respostas; desde 2026-10-28). Na `rev5` as tags também passaram a ser obrigatórias para revelar | Só existe se persona prevista bater com a persona de `q8` |
| 14 | `q9` | Pergunta 9/10 | Mesmos de `q1` + **Mecanismo 05** (auto-avanço) | — |
| 15 | `prime` | Priming (respiração/palavra) | Nenhum mecanismo extra | — |
| 16 | `r3` | Citações acadêmicas | Nenhum mecanismo extra | — |
| 17 | `q10` | Pergunta 10/10 | Mesmos de `q1` (badge de 100% dispara aqui). **Fora do Mecanismo 05** — decisão explícita do usuário de manter manual | — |
| 18 | `load` | Animação de carregamento | Nenhum mecanismo extra (já tem a própria animação) | — |
| 19 | `email` | Gate de e-mail | **Mecanismo 18.1** (grava lead no Supabase, sem UI própria) | Ao clicar "Continue" com e-mail válido |
| 20 | `name` | Gate de nome | **Mecanismo 18.1** (atualiza o lead com o nome, sem UI própria) | Ao clicar "Continue" com nome preenchido |
| 21 | `result` | Resultado final | **T4** (contador `0/3`→`3/3`); **Mecanismo 18** limpa o `localStorage` de progresso ao chegar aqui (sem UI própria); **Mecanismo 18.1** marca o lead como `completed:true` com `villain`/`persona` (sem UI própria) | Sempre |

---

## Conflitos conhecidos

### `r1` — Mecanismo 01 (toast) vs. Mecanismo 10 (banner) — resolvido em 2026-09-26

O Mecanismo 10 foi implementado em `r2`, não em `r1` (opção 3 das 3 avaliadas — ver
[LOG_OPCOES_DESCARTADAS.md](LOG_OPCOES_DESCARTADAS.md)), justamente pra evitar esse
cruzamento. `r1` continua só com o toast do Mecanismo 01, sem mudança.

Nenhum conflito ativo no momento.

### Mecanismo 01 (toast) vs. Mecanismo 18 (toast de badge) — prevenido por design

Os dois reaproveitam o mesmo elemento visual (`#hintToast`). Marcos do Mecanismo 18 batem em
`done=3,5,8,10` (25/50/75/100% de 10 perguntas); os dois gatilhos do Mecanismo 01 batem em
`done=4` (tela `r1`) e `done=7` (tela `q8`) — nenhum número coincide, então hoje os dois
nunca disparam ao mesmo tempo. Ainda assim, o código tem uma guarda (`toastBusy`) pro caso
de essa numeração mudar no futuro: o badge sempre tem prioridade, e o Mecanismo 01 adia
pro próximo gatilho elegível em vez de simplesmente sumir.

### `q5`/`q8` — Mecanismo 05 (auto-avanço) vs. toast (Mecanismo 01/18) — resolvido em 2026-09-28

**Achado durante a implementação do Mecanismo 05:** o toast (`#hintToast`) é anexado ao
`document.body`, fora da área que `render()` substitui — então ele sobrevive à troca de
tela. Com auto-avanço fixo em 360ms, isso criava dois problemas reais: em `q5`, o badge de
50% mostra o texto **"Tuning in — 50% read."** exatamente quando a tela troca pra `rev5`,
que tem seu próprio indicador T3 com o mesmo texto **"Tuning in"** (bolinhas animadas) —
duas vezes a mesma frase sobrepostas por quase 1s. Em `q8`, o toast (badge de 75% ou
Mecanismo 01) mal teria tempo de aparecer antes da tela virar `rev8`.

**Correção:** o auto-avanço passou a checar a flag `toastBusy` no momento do clique — se um
toast acabou de disparar nessa resposta, o avanço espera 2.6s (duração do toast) em vez do
tempo padrão. Como `toastBusy` é compartilhado entre Mecanismo 01 e Mecanismo 18, a
correção cobre os dois sem precisar tratar caso a caso. Testado ao vivo em `q5`: toast
"Tuning in — 50% read." ficou visível pelos 2.6s completos, tela só trocou pra `rev5`
depois — zero sobreposição de texto.

### Mecanismo 05.1 (fill + opt-out via Back) — mecanismo global, não por tela

O fill no botão de avançar aparece em qualquer tela com auto-avanço ativo (`q4`, `q5`,
`q6`, `q8`, `q9`). O opt-out (`autoAdvanceOff`) é ainda mais amplo: o botão "Back" existe
em praticamente toda tela do `FLOW`, e o primeiro clique nele, em qualquer lugar, desliga o
auto-avanço pro resto da sessão — não é uma condição por tela, é uma flag de sessão que a
partir daquele ponto afeta todas as telas restantes com auto-avanço. Ver
[LOG_MECANISMOS_APLICADOS.md](LOG_MECANISMOS_APLICADOS.md#mecanismo-051--fill-no-botão--opt-out-silencioso-via-back).
