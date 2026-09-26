# Log de Decisões — UX/Comportamento (Groundwork Funnel)

Este arquivo registra toda proposta de mecanismo de UX/comportamento discutida sobre o
`index.html`, independente de ter sido aplicada, rejeitada, substituída por alternativa,
ou deixada pendente. Objetivo: nada se perde entre sessões — qualquer decisão (ou não
decisão) fica documentada com o motivo, pra retomar sem re-explicar do zero.

## Como ler cada entrada

- **Status:** ✅ Aplicado · 🔲 Pendente (proposto, aguardando decisão) · 🚫 Rejeitado (não será
  construído como pedido) · 🔁 Substituído (entrou uma alternativa no lugar do pedido original)
- **Mecanismo:** nome do que foi discutido
- **Pedido original:** o que foi solicitado, como foi solicitado
- **Decisão:** o que foi decidido e por quê
- **Onde entraria:** telas do `FLOW` afetadas
- **Próximo passo:** o que falta pra destravar (se aplicável)

---

## 2026-09-24 — Ritmo `r1 → q5 → rev5` (compounding do T3)

**Status:** 🔲 Pendente — usuário decidiu deixar como está por enquanto (revisar depois)

**Contexto:** Depois de aplicar o T3 (janela de antecipação de 900ms antes da revelação em
`rev5`/`rev8`), identifiquei que essa pausa se compõe mal com a estrutura pré-existente do
`FLOW` especificamente no ramo `q4 → r1 → q5 → rev5`: duas telas de leitura longa (`r1` e
`rev5`) separadas por uma única pergunta, e agora `rev5` chega com uma pausa extra logo
depois de outro bloco de texto já pesado.

**Risco identificado:** pra quem cai nessa ramificação (vilão previsto = `internal_block`),
o ritmo fica *ler → clicar 1x → esperar → ler de novo*, podendo gerar sensação de
"desaceleração" em vez de "precisão de leitura" — o oposto do efeito que o T3 busca.

**Onde entraria:** `r1` → `q5` → `rev5` (index.html, telas do `FLOW`)

**Opções levantadas (nenhuma aplicada ainda):**
1. Encurtar a pausa do T3 especificamente quando `rev5` vem logo depois de um bloco `r*`
   (ex.: 500ms em vez de 900ms só nesse caso)
2. Deixar como está — hipótese de que pra esse público (crença interna como causa raiz) a
   ênfase extra pode ajudar em vez de atrapalhar
3. Aguardar dado real de usuário (taxa de abandono nesse trecho específico) antes de mexer

**Decisão:** usuário optou por deixar como está por enquanto, sem aplicar nenhuma das 3
opções.

**Próximo passo:** revisar quando houver dado de comportamento real (analytics) desse
trecho específico do funil, ou se o usuário quiser retomar a discussão por critério
qualitativo.

---

## 2026-09-25 — Pacote de mecanismos de Growth/Gamificação (8 itens propostos)

Contexto: pedido para implementar otimização de LTV/Completion Rate/Engajamento cobrindo
todo o `FLOW`, organizado em 3 módulos com 8 mecanismos nomeados. Triagem feita antes de
qualquer implementação.

### 2.1 — Toasts de atividade de comunidade em tempo real

**Status:** 🚫 Rejeitado

**Mecanismo:** popups/toasts mostrando volumetria de usuários ativos em tempo real (ex.:
"23 pessoas vendo isso agora", "Fulano comprou há 2 minutos")

**Pedido original:** Módulo 2, item de "Social Proof" — sinalização de atividade viva da
comunidade.

**Decisão:** recusado como pedido, independente de aprovação do usuário.

**Por quê:** isso exigiria fabricar números de atividade ao vivo que não existem e
apresentá-los como se existissem — não é uma questão de "precisa de aprovação de copy",
é que a própria funcionalidade seria enganosa pro usuário final do produto. Diferente de
uma trava de copy (que é sobre não mudar texto sem autorização do dono do produto), aqui o
problema é a natureza do dado: prova social fabricada apresentada como real é prática
enganosa de interface, e isso eu não construo mesmo com sinal verde.

**Alternativa em aberto:** se existir fonte de dado real conectável (analytics de tráfego,
webhook de vendas, contagem real de sessões simultâneas), a mecânica de exibição (toast) em
si é neutra — o problema é só o conteúdo fabricado. Se o usuário trouxer uma fonte real, a
proposta pode ser reaberta como 🔲 Pendente em vez de 🚫 Rejeitado.

**Onde entraria (se reaberto com dado real):** qualquer tela do `FLOW`, mais provável em
`r1`/`r2`/`result`.

---

### 2.2 — Sinalização de performance vs. média de mercado

**Status:** 🔲 Pendente — aguardando fonte de dado real

**Mecanismo:** comparar a resposta/pontuação do usuário com uma "média de mercado" ou média
de outros usuários.

**Pedido original:** Módulo 2, "Sinalizações visuais de performance em relação à média de
mercado".

**Decisão:** não recusado, mas não pode ser construído com número inventado pelo mesmo
motivo do item 2.1. Precisa de um dado real por trás (ex.: média real calculada a partir de
respostas anteriores reais, se essa base existir em algum lugar).

**Onde entraria:** provavelmente `r2` (que já usa `T.STAT`) ou `result`.

**Próximo passo:** usuário confirmar se existe uma base de dados real de respostas
anteriores pra calcular essa média, ou se o item fica descartado por falta de fonte.

---

### 2.3 — Popups de insight parcial em intervalos dinâmicos (Dynamic Reward Milestones)

**Status:** ✅ Aplicado — commit `a92ae41`

**Mecanismo:** popups de insight parcial disparados em intervalos dinâmicos durante o
bloco de perguntas.

**Pedido original:** Módulo 1, item 1 — sem especificar se o conteúdo do insight seria
sobre o próprio usuário ou comparativo a outros usuários (population-level).

**Alternativa proposta (no lugar do pedido original):** em vez de estatística sobre
terceiros (que cairia no mesmo problema do item 2.1/2.2 se fosse inventada), usar um
insight **auto-referente**, calculado 100% a partir das respostas reais que a própria
pessoa já deu (via `tally()`/`S.a`, sem alterar a lógica de pontuação) — ex.: "3 das suas
últimas 4 respostas apontam na mesma direção." Zero dado fabricado, zero alteração no
motor de pontuação, mas ainda assim **copy nova** (precisa de aprovação de texto).

**Por quê:** mantém o efeito de "recompensa parcial no meio do percurso" sem violar a regra
de não fabricar dado sobre terceiros.

**Onde entraria:** meio do bloco de perguntas, ex. depois de `q4` ou `q6`.

**Atualização 2026-09-25:** no pedido do "Bloco 1" (Mecanismo 01), o usuário usou
espontaneamente o mesmo exemplo auto-referente ("3 of your last 4 inputs correlate") —
confirmou alinhamento com a alternativa proposta em vez do formato original (estatística de
terceiros).

**3 variações apresentadas em mockup (descartadas em favor do texto final):**
- A: "Analysis: {n} of your last {of} answers point the same way."
- B: "Pattern noticed — {n} of {of} answers align."
- C: "{n}/{of} answers are already telling the same story."

O usuário levou essas 3 pra decidir em outro chat. Texto final entregue pelo usuário em
`PROMPT_TOAST_CORRELACAO.md` (verbatim, "não reescrever, não parafrasear") — não é nenhuma
das 3 acima, veio como veredito externo: **"Something's coming through — {n} of your last
{of} answers line up."** — evita as palavras "pattern" e "Noise" (já reservadas em outros
pontos da copy) e qualquer rótulo estilo "Analysis:"/dashboard, pra manter o tom de leitura
pessoal do resto do produto.

**Regra extra de não-redundância (definida pelo usuário):** o toast só dispara em `r1`
(logo após `q4`) se `predictVillain()!=="internal_block"` — a única trilha que pode levar
a `rev5` mais adiante — e só dispara em `q8` (logo após `q7`) se `predictPersona()===null`
— só quando não há persona líder que poderia disparar `rev8`. Nunca os dois reveals
(toast leve vs. reveal em tela cheia) ao mesmo tempo.

**Decisão:** aplicado e testado ao vivo em `localhost:5173`, dois cenários:
1. Trilha sem `internal_block` (Q1/Q3/Q4 = "money"): toast disparou ~900ms após chegar em
   `r1`, com texto exato confirmado via inspeção do DOM: "Something's coming through — 3 of
   your last 4 answers line up." (n e of 100% reais, calculados de `S.a`).
2. Trilha `internal_block` (Q3="How I see myself", Q4="Old pain I still carry"): toast NÃO
   disparou (elemento nem chega a ser criado no DOM) — e `rev5` disparou normalmente logo
   depois, confirmando que a regra de não-redundância funciona e que o T3 não foi quebrado.

Zero erro de console nos dois cenários.

**Onde entrou:** `correlationHint()`, `showHintToast()`, `maybeShowHint()` (novas funções)
e hook em `render()`, sem alterar `tally()`/`predictVillain()`/`predictPersona()`.

**Bug encontrado e corrigido (2026-09-25, commit `f8a8c51`):** ao testar um combo de
respostas que passa pela `q7`, `correlationHint()` quebrava com `TypeError: Cannot read
properties of undefined (reading 'o')` — `q7` é a única pergunta sem objeto de opções em
`Q` (é um campo livre de idade, renderizado por `V.q7()`), e a função tentava ler
`Q[k].o` pra toda pergunta respondida sem prever esse caso. Na prática, isso deixava o
toast pós-Q7 **sempre quebrado em silêncio** (a tela continuava funcionando normal, só o
toast nunca aparecia). Corrigido pulando perguntas sem `.o` no cálculo do eixo, mantendo
elas contadas no total de "respondidas".

**Descoberta de UX (2026-09-25):** as duas condições de disparo (`r1` e `q8`) são
independentes entre si — é possível responder de um jeito que aciona as duas na mesma
sessão. Testado ao vivo: Q1="why" (neutro), Q3="health", Q4="wornout" (ambas eixo
`health_burnout`) faz `predictVillain()="health_burnout"` (≠ internal_block, libera o
toast de Q4) E cria empate entre `professional`/`family` em `predictPersona()` (libera o
toast de Q7, já que empate = `null`). Usuário levantou a preocupação de que repetir a
mesma frase (só trocando os números) soaria robótico e quebraria a ilusão de leitura
pessoal — decisão: **toast dispara no máximo 1x por sessão** (commit `9c1850c`), via flag
`hintShown` resetada no botão "Start over".

---

### 2.4 — Goal-Gradient UI (barra de progresso com marcos)

**Status:** ✅ Aplicado — commit `e934d8e`

**Mecanismo:** marcos visuais fixos (25/50/75%) sobre a barra `.track/.fill` existente,
acendendo conforme o usuário avança nas 10 perguntas.

**Pedido original:** Módulo 1, item 2 (repetido como Mecanismo 02 no "Bloco 1" de
2026-09-25).

**Decisão:** proposta 100% baseada em dado real (`answeredCount()` já existente), sem copy
nova além de elementos visuais. Aplicado e testado ao vivo em `localhost:5173`: marco de
25% acende após a 3ª resposta, marco de 50% após a 5ª — comportamento confirmado por
screenshot em ambos os pontos, zero erro de console.

**Onde entrou:** `.track`/`.fill` (CSS) e `head()` (JS), usada em todas as telas `q1`–`q10`.

---

### 2.5 — Seletores interativos fluidos a 60fps (Mecanismo 04)

**Status:** ✅ Aplicado — commit `a92ae41`

**Mecanismo:** extensão do pulso tátil já aplicado no T2, adicionando resposta visual
também durante o toque (`:active`), não só depois do clique confirmado.

**Pedido original:** Módulo 1, item 3 (repetido como Mecanismo 04 no "Bloco 1").

**Decisão:** `.opt:active{transform:scale(.985);transition:transform .08s ease-out}` — puro
CSS, zero copy. Efeito é sutil demais pra aparecer em screenshot estático (por natureza, dura
~80ms); validado com uma demo lado-a-lado exagerada (15%) num arquivo de preview separado
(fora do `index.html`) antes da aprovação, só pra confirmar o conceito visualmente — a
versão real aplicada usa o valor sutil (1.5%) mesmo.

**Onde entrou:** `.opt` (CSS), mesma área do T2.

---

### 2.6 — Revelação progressiva com efeito de máscara (blur) — ver seção "Bloco 2" abaixo

**Status:** ✅ Aplicado (na versão corrigida) — commit `ddd1eb9`. Detalhes completos em
"2026-09-25 — Bloco 2, item 12" mais abaixo neste arquivo.

---

### 2.7 — Endowed Progress na tela inicial (`s0`)

**Status:** 🔲 Pendente — mockup detalhado ainda não apresentado

**Mecanismo:** a barra de progresso nascer com um "bônus" inicial antes mesmo da primeira
pergunta ser respondida (efeito de progresso dotado, Nunes & Drèze 2006).

**Pedido original:** Módulo 3 — "Como configurar a barra de carregamento inicial para que
o usuário comece com um bônus de progresso de inicialização?"

**Observação importante levantada, ainda não resolvida:** esse mecanismo é eticamente mais
suave que os itens 2.1/2.2 (não fabrica dado sobre terceiros, só reformula o que a barra do
próprio usuário representa), mas exige uma decisão consciente: se a barra passa a mostrar
um valor que não corresponde a perguntas de fato respondidas, isso precisa ser transparente
o suficiente pra não virar, na prática, a mesma categoria de "número enganoso" — só que
sobre o próprio progresso do usuário em vez de sobre terceiros. Vale alinhar isso antes de
implementar.

**Onde entraria:** tela `s0`, função `head()`/`.track`.

**Próximo passo:** detalhar mockup Antes/Depois quando o usuário quiser retomar, incluindo
a resposta pra essa ressalva ética.

---

### 2.8 — `localStorage`: persistência de perfil e persistência cumulativa nos botões de confirmação

**Status:** 🔲 Pendente — mencionado, mockup detalhado ainda não apresentado

**Mecanismo:** salvar respostas/estado em `localStorage` pra (a) sobreviver a um reload sem
perder progresso, e (b) manter o estado do contador `0/3`→`3/3` do T4 persistente entre
sessões.

**Pedido original:** Módulo 3 — "elementos de personalização e salvamento de dados em
memória local... criem persistência visual cumulativa nos botões de confirmação".

**Observação:** essa é a parte legítima e sem ressalva ética do módulo 3 — é
funcionalidade real (o usuário realmente não perde o progresso dele), não uma técnica de
persuasão isolada.

**Onde entraria:** `S` (estado global), bloco `.yes` em `result` (já construído no T4).

**Próximo passo:** detalhar mockup Antes/Depois quando o usuário quiser retomar.

---

---

## 2026-09-25 — Bloco 1: Mecanismos 01 a 09 (pedido novo, triagem inicial)

Contexto: pedido para implementar "Bloco 1" da estratégia de LTV/Completion/Engajamento,
9 mecanismos nomeados. Os itens 01, 02 e 04 já estavam mapeados nas seções acima (2.3, 2.4,
2.5). Os itens abaixo são novos nesta rodada.

### 3.1 — Ajuste de Referência Base (Baseline Anchoring) — Mecanismo 03

**Status:** ⚠️ Pendente — mesma trava do item 2.2, ainda sem fonte de dado real

**Mecanismo:** exibir benchmark histórico do setor (ex.: "Média histórica do setor: 45%")
como âncora visual antes do escore pessoal.

**Observação:** o pedido nomeia isso como "métricas e benchmarks históricos reais", mas
nenhuma fonte real foi indicada — o número de exemplo ("45%") é ilustrativo. Rotular algo
de "real" no pedido não o torna real; seguimos precisando de uma base de dado verificável
antes de implementar. Mesma trava do item 2.2 (Sinalização vs. média de mercado) — são
essencialmente o mesmo mecanismo pedido duas vezes com nomes diferentes.

**Onde entraria:** provavelmente `r2` (já usa `T.STAT`) ou `result`.

**Próximo passo:** usuário indicar fonte real de dado, ou o item fica descartado por falta
de base.

### 3.2 — Fluxo Contínuo Síncrono (Frictionless Kinetic Flow) — Mecanismo 05

**Status:** 🔲 Pendente — não implementado nesta rodada, precisa de mockup próprio

**Mecanismo:** auto-avanço de tela após seleção em perguntas de escolha única (latência
sub-180ms), removendo o botão "Continue" redundante.

**Observação:** só pode se aplicar a perguntas de escolha única (`multi:false`) — em
perguntas multi-select (ex. `q3`) o auto-avanço quebraria a possibilidade de marcar mais de
uma opção. Precisa de mockup específico separando os dois casos.

**Onde entraria:** `question()`, perguntas de escolha única (`q1`, `q2`, `q4`, `q5`, `q6`,
`q8`, `q9`).

**Próximo passo:** mockup Antes/Depois quando o usuário quiser retomar.

### 3.3 — Ancoragem de Alívio Cognitivo (Cognitive Relief Framing) — Mecanismo 06

**Status:** 🔲 Pendente — provavelmente exige copy nova

**Mecanismo:** reformular headers/chamadas pra posicionar o avanço do fluxo como "única via
de alívio" de um ponto de atrito identificado.

**Observação:** pela descrição, esse mecanismo depende de **texto novo** (headers, CTAs) —
cai direto na Trava de Copy. Preciso saber se o usuário quer que eu proponha frases
(sujeitas a aprovação de texto) ou se isso fica só como reorganização visual/estrutural sem
nova palavra.

**Onde entraria:** headers de tela (`.qtitle`, `.qhelp`), possivelmente em `q4`/`q5`.

**Próximo passo:** usuário definir se topa discutir copy nova pra esse item.

### 3.4 — Reengajamento Direcionado (Owned Engagement Triggers) — Mecanismo 07

**Status:** 🔲 Pendente — mesmo mecanismo do item 2.8, sem ressalva ética

**Mecanismo:** salvar progresso incompleto (via `localStorage`) pra permitir retomar
exatamente de onde parou em visita futura.

**Observação:** mesmo item já registrado em 2.8 — funcionalidade real, sem ressalva ética,
só falta mockup detalhado.

**Onde entraria:** estado global `S`, boot do app.

**Próximo passo:** mockup Antes/Depois quando o usuário quiser retomar.

### 3.5 — Matriz de Simplicidade de Fogg (FBM) — Mecanismos 08 e 09

**Status:** 🔲 Pendente — auditoria ainda não feita

**Mecanismo:** uma ação por tela (já é assim hoje), cards com no mínimo 56px de altura,
autofoco automático em campos de input, eliminação de scroll.

**Observação:** parte disso já pode estar OK (o funil já é uma decisão por tela). Precisa
de uma auditoria rápida de altura real dos `.opt`/inputs e teste de autofoco em `q7`
(idade), `email`, `name` antes de propor mudança.

**Onde entraria:** `.opt` (CSS), `V.q7`/`V.email`/`V.name` (JS, autofoco).

**Próximo passo:** auditoria + mockup quando o usuário quiser retomar.

---

---

## 2026-09-25 — Bloco 2: Mecanismos 10 a 18 (veredito final)

Contexto: pedido de mais 9 mecanismos, triagem completa feita, vários demonstrados ao vivo
(inclusive os recusados, mostrados exatamente como pedidos, e depois os aprovados, também
sem filtro, pra decisão informada). Resumo dos 9:

| # | Mecanismo | Status | Commit |
|---|---|---|---|
| 10 | Alinhamento de drivers motivacionais (banner "system status: structural error") | 🚫 Rejeitado | — |
| 11 | Cohort social proof ("300 profissionais hoje") | 🚫 Rejeitado | — |
| 12 | Progressive reveal (blur) | ✅ Aplicado (versão corrigida) | `ddd1eb9` |
| 13 | Dynamic competence chart (radar SVG) | ✅ Aplicado | `ddd1eb9` |
| 14 | Endowed progress na `s0` (barra 15%) | ✅ Aplicado — legenda "A head start, on us." | `5c30e10` |
| 15 | Session capacity counter ("3/50 vagas") | 🚫 Rejeitado | — |
| 16 | Fricção progressiva (ordem das perguntas) | ✅ Já compatível, sem mudança necessária | — |
| 17 | Tags de coautoria | ✅ Aplicado | `ddd1eb9` |
| 18 | Badges + persistência local | ⚠️ Pendente — bug real encontrado (ver abaixo) | — |

### 10, 11, 15 — Rejeitados (mesma categoria: dado fabricado)

Todos os três foram demonstrados ao vivo **exatamente como pedidos**, sem meu filtro, pra
o usuário decidir com clareza:
- **10:** banner fixo "System status: structural error active in your profile..." — não
  depende de nenhuma resposta real, aparece igual pra qualquer pessoa.
- **11:** mesmo problema do Bloco 1 item 2.1, nome diferente.
- **15:** contador "Janelas de processamento imediato restantes: 3/50" — decrementa via
  `setInterval` sem nenhuma base real; reseta pra 7 a cada reload, expondo a fabricação.

Todos ficam fora por fabricarem estado/dado que não existe, mesmo sob aprovação.

### 12 — Progressive reveal (blur) — história da correção

**Primeira versão** (timer fixo, blur→foco automático em 450ms) foi identificada pelo
usuário como sem sentido: "blur" deveria reter informação, mas um blur que se resolve
sozinho sem nenhuma ação do usuário não retém nada — é só decoração com um nome
científico emprestado (Zeigarnik) que não se aplicava de verdade.

**Opções apresentadas pro botão de liberar (descartadas em favor da escolhida):**
- A: "Reveal my read" ← **escolhida**
- B: "Unlock this"
- C: "Show me"

**Correção (o que foi aplicado):** o blur agora só se desfaz quando a pessoa clica em
**"Reveal my read"** (opção A, aprovada pelo usuário) — um botão diferente do "Continue",
que só aparece depois. Fluxo real: texto nasce borrado (ilegível de propósito) → pessoa marca
tags opcionais (Mecanismo 17) → clica "Reveal my read" → blur desaparece → um botão
"Continue" novo aparece → pessoa avança. Agora sim é Zeigarnik de verdade: a informação
fica genuinamente retida até uma ação real.

Aplicado em `rev5` (com tags) e `rev8` (sem tags, mesmo gate). Testado ao vivo nas duas
telas, zero erro de console.

### 13 — Dynamic Competence Chart

Radar SVG com os 3 eixos-vilão (`concrete_lack`/`health_burnout`/`internal_block`),
calculado 100% de `tally()` real, sem alterar a função.

**Opções apresentadas pro rótulo (descartadas em favor da escolhida):**
- A: "Your signal map so far" ← **escolhida**
- B: "Where your signal is strongest"
- C: "Your read, mapped"

Rótulo aprovado: **"Your signal map so far"** (opção A). Aplicado em `r2`.

### 14 — Endowed Progress

**Status:** ✅ Aplicado — commit `5c30e10`

Conceito (barra nascer em 15%) foi aplicado, mas com a legenda original pedida
("Inicialização estrutural concluída") **recusada** por inventar um evento técnico falso
pra justificar o número — mesma categoria dos itens 10/11/15, só que sobre o próprio
progresso do usuário em vez de sobre terceiros.

**Alternativas honestas propostas (descartadas em favor da opção final):**
- A: sem legenda nenhuma — só a barra em 15%, sem texto (estilo LinkedIn)
- B: "You already started"
- C: "First step already taken"

**Texto final aprovado pelo usuário:** "A head start, on us." — não veio de nenhuma das
opções A/B/C acima; o usuário levou o resumo pra decidir em outro chat e trouxe esse texto
como veredito. Reconhece que a pessoa já deu um passo real (abriu o link, chegou até ali)
sem inventar nenhum processo técnico.

**Implementação:** a tela `s0` (que antes não tinha nenhuma barra de progresso) ganhou uma
barra `.track/.fill` nascendo em 15%, com a legenda logo abaixo. A partir daí, `head()`
comprime a escala real de respostas (0–10) dentro dos 85% restantes da barra
(`pct = 15 + (done/10)*85`), terminando em 100% quando as 10 perguntas são respondidas. Os
marcos do Mecanismo 02 (25/50/75%) foram recalculados pra continuar marcando o progresso
real de perguntas (não a posição visual comprimida). Testado ao vivo: com 1/10 respondida,
barra em 23.5% — confere com a fórmula.

### 16 — Fricção progressiva

**Auditoria formal (2026-09-25):** mapeei as 21 telas do `FLOW` ([index.html:514](../quiz-groundwork/index.html)) por
nível de fricção/sensibilidade:
- Posições 1–17: só múltipla escolha, opinião e auto-avaliação — zero campo de texto livre
  ou dado identificável
- Posição 11 (`q7`, idade): único dado demográfico leve no meio do percurso — não
  identifica ninguém sozinho
- Posição 18 (`email`) e 19 (`name`): únicos campos de texto livre / PII do funil inteiro,
  nas duas últimas telas antes do resultado (90% e 95% do percurso)

**Veredito:** o funil já está 100% alinhado com o mecanismo. Nenhuma reordenação
necessária.

### 17 — Tags de coautoria

Combinado com o Mecanismo 12 (ver acima) — as tags "Mornings"/"Work calls"/"Late at
night"/"Around family" sob a pergunta "When does it hit hardest?" (texto mantido como
estava, aprovado pelo usuário sem mudança). Aplicado em `rev5`.

### 18 — Badges + persistência — bug real encontrado, ainda pendente

Demo ao vivo revelou que a implementação inicial **grava** no `localStorage` mas **não lê
de volta** no boot — um reload zera os badges visualmente mesmo com dado salvo. Precisa de
uma camada extra (ler o `localStorage` antes de calcular o estado inicial) antes de poder
ir pro `index.html` real. Além disso, "badges" é um conceito novo que não existe no
produto hoje — precisa definir quais existem antes de implementar.

---

## Itens já aplicados (referência — não fazem parte do backlog, só contexto)

| Transição | Mecanismo | Commit |
|---|---|---|
| T1 | Menu "Screens" atrás de `?debug=1` | `700283e` |
| T2 | Pulso tátil (`tap`) ao selecionar opção | `7e3ee4d` |
| T3 | Janela de antecipação (900ms) em `rev5`/`rev8` | `4c4c1bd` |
| T4 | Contador de compromisso `0/3`→`3/3` antes do checkout | `4ea3560` |
| Mecanismo 02 | Goal-Gradient UI — marcos 25/50/75% na barra de progresso | `e934d8e` |
| Mecanismo 04 | `:active` scale (1.5%) nas opções de pergunta | `a92ae41` |
| Mecanismo 01 | Toast de correlação real ("Something's coming through…") após Q4/Q7, sem redundância com rev5/rev8 | `a92ae41` |
| Mecanismo 12 | Progressive reveal (blur), gated por ação real ("Reveal my read") | `ddd1eb9` |
| Mecanismo 13 | Dynamic competence chart (radar SVG, dado real) | `ddd1eb9` |
| Mecanismo 17 | Tags de coautoria em `rev5` | `ddd1eb9` |
| Mecanismo 14 | Endowed Progress — barra nasce em 15% na `s0` ("A head start, on us.") | `5c30e10` |
