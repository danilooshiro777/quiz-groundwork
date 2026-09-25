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

**Status:** 🔁 Substituído (proposta alternativa apresentada, ainda não aprovada)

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

**Próximo passo:** usuário aprovar (ou não) a proposta alternativa e validar o texto exato
antes de qualquer implementação.

---

### 2.4 — Goal-Gradient UI (barra de progresso com marcos)

**Status:** 🔲 Pendente — mockup formal já entregue no chat, aguardando aprovação

**Mecanismo:** marcos visuais fixos (25/50/75%) sobre a barra `.track/.fill` existente,
acendendo conforme o usuário avança nas 10 perguntas.

**Pedido original:** Módulo 1, item 2.

**Decisão:** proposta 100% baseada em dado real (`answeredCount()` já existente), sem copy
nova além de elementos visuais. Mockup Antes/Depois (CSS + JS) já apresentado.

**Onde entraria:** `head()`, usada em todas as telas `q1`–`q10`.

**Próximo passo:** aprovação do usuário para implementar.

---

### 2.5 — Seletores interativos fluidos a 60fps

**Status:** 🔲 Pendente — mencionado, mockup detalhado ainda não apresentado

**Mecanismo:** extensão do pulso tátil já aplicado no T2, adicionando resposta visual
também durante o toque (`:active`), não só depois do clique confirmado.

**Pedido original:** Módulo 1, item 3.

**Onde entraria:** `.opt` (botões de pergunta), mesma área do T2.

**Próximo passo:** detalhar mockup Antes/Depois quando o usuário quiser retomar esse item.

---

### 2.6 — Revelação progressiva com efeito de máscara (blur)

**Status:** 🔲 Pendente — mencionado como evolução do T3, mockup detalhado ainda não
apresentado

**Mecanismo:** trocar o fade de opacidade puro (aplicado no T3) por um blur→foco na
transição de `rev5`/`rev8`.

**Pedido original:** Módulo 2, item de "Progressive Reveal".

**Onde entraria:** `rev5`, `rev8` (mesmas telas do T3).

**Próximo passo:** detalhar mockup Antes/Depois quando o usuário quiser retomar esse item.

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

## Itens já aplicados (referência — não fazem parte do backlog, só contexto)

| Transição | Mecanismo | Commit |
|---|---|---|
| T1 | Menu "Screens" atrás de `?debug=1` | `700283e` |
| T2 | Pulso tátil (`tap`) ao selecionar opção | `7e3ee4d` |
| T3 | Janela de antecipação (900ms) em `rev5`/`rev8` | `4c4c1bd` |
| T4 | Contador de compromisso `0/3`→`3/3` antes do checkout | `4ea3560` |
