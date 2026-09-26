# Mecanismos Pendentes — Groundwork Funnel

Itens não recusados, mas que ainda faltam dado, decisão, ou mockup antes de poder ir pro
`index.html` real.

---

## Ritmo `r1 → q5 → rev5` (compounding do T3)

**Data:** 2026-09-24 · **Status:** usuário decidiu deixar como está por enquanto

Depois do T3 (janela de antecipação de 900ms em `rev5`/`rev8`), identifiquei que essa
pausa se compõe mal com `q4 → r1 → q5 → rev5`: duas telas de leitura longa (`r1` e `rev5`)
separadas por uma única pergunta, e `rev5` chega com pausa extra logo depois de outro
bloco de texto já pesado. Risco: pra quem cai no ramo `internal_block`, o ritmo vira
*ler → clicar 1x → esperar → ler de novo* — sensação de "desaceleração" em vez de
"precisão de leitura".

**Opções levantadas, nenhuma aplicada:**
1. Encurtar a pausa do T3 quando `rev5` vem logo depois de um bloco `r*` (ex.: 500ms)
2. Deixar como está (hipótese: pra esse público, ênfase extra ajuda)
3. Aguardar dado real de abandono nesse trecho antes de mexer

**Decisão:** usuário escolheu a opção 2 por enquanto. Revisar quando houver dado de
comportamento real, ou se o usuário quiser retomar por critério qualitativo.

**⚠️ Relevante pro Mecanismo 10:** esse mesmo trecho (`r1`) é onde o Mecanismo 10 (banner)
e o Mecanismo 01 (toast) também disputam espaço — ver
[LOG_MAPA_DE_TELAS.md](LOG_MAPA_DE_TELAS.md). Qualquer decisão sobre `r1` deveria
considerar as duas questões juntas.

---

## Mecanismo 03 — Baseline Anchoring (pedido 2x)

**Pedido original (2 nomes diferentes pro mesmo mecanismo):** "Sinalização de performance
vs. média de mercado" e "Ajuste de Referência Base" — comparar a resposta/pontuação do
usuário com uma média histórica do setor (ex.: "Média histórica do setor: 45%").

**Trava:** precisa de uma base de dado real por trás (ex.: média calculada a partir de
respostas anteriores reais). O pedido chama o número de "real", mas rotular algo de real
no pedido não o torna real — nenhuma fonte foi indicada até agora.

**Onde entraria:** provavelmente `r2` (já usa `T.STAT`) ou `result`.

**Próximo passo:** usuário confirmar se existe uma base de dados real de respostas
anteriores, ou o item fica descartado por falta de fonte.

---

## Mecanismo 05 — Frictionless Kinetic Flow (auto-avanço)

Auto-avanço de tela após seleção em perguntas de escolha única (latência sub-180ms),
removendo o botão "Continue" redundante.

**Observação:** só pode se aplicar a perguntas `multi:false` — em multi-select (`q3`) o
auto-avanço quebraria a possibilidade de marcar mais de uma opção. Precisa de mockup
separando os dois casos.

**Onde entraria:** `question()`, perguntas de escolha única (`q1`, `q2`, `q4`, `q5`, `q6`,
`q8`, `q9`).

**Próximo passo:** mockup Antes/Depois quando o usuário quiser retomar.

---

## Mecanismo 06 — Cognitive Relief Framing

Reformular headers/chamadas pra posicionar o avanço do fluxo como "única via de alívio" de
um ponto de atrito identificado.

**Trava:** depende de texto novo (headers, CTAs) — cai na Trava de Copy. Precisa decidir
se o usuário quer que eu proponha frases (sujeitas a aprovação) ou se fica só reorganização
visual sem nova palavra.

**Onde entraria:** headers de tela (`.qtitle`, `.qhelp`), possivelmente `q4`/`q5`.

**Próximo passo:** usuário definir se topa discutir copy nova pra esse item.

---

## `localStorage` — persistência de progresso + badges (pedido 3x)

**Pedidos originais (3 nomes diferentes, mesmo tema central):**
- "Persistent Data Sinking" — salvar badges desbloqueados, pontos de seção e dados do
  perfil, alimentando um mini painel persistente
- "Owned Engagement Triggers" (Mecanismo 07) — salvar progresso incompleto pra retomar
  exatamente de onde parou
- Persistência cumulativa nos botões de confirmação do T4

**Parte sem ressalva ética:** salvar `S` (respostas reais) em `localStorage` pra sobreviver
a um reload, e persistir o contador `0/3`→`3/3` do T4 entre sessões — funcionalidade real,
sem nenhuma fabricação de dado.

**Parte que precisa de definição:** "badges" é um conceito que não existe no produto hoje —
precisa decidir quais existem, quantos, como se chamam, antes de implementar.

**Bug real encontrado numa demo (2026-09-25):** a primeira tentativa de implementação
**grava** no `localStorage` mas **não lê de volta** no boot — um reload zera os badges
visualmente mesmo com dado salvo (confirmado ao vivo: `localStorage.getItem(...)` mostrava
`unlocked:true` antes do reload e `unlocked:false` depois, porque o cálculo do estado
inicial ignora o que já estava salvo). Precisa de uma camada extra (ler o `localStorage`
antes de calcular o estado inicial) antes de qualquer versão ir pro `index.html` real.

**Onde entraria:** estado global `S`, boot do app, bloco `.yes` em `result`.

**Próximo passo:** (1) definir os badges com o usuário, (2) corrigir a lógica de leitura
antes de escrever, (3) mockup Antes/Depois final.

---

## Mecanismos 08/09 — Matriz de Simplicidade de Fogg

Uma ação por tela (já é assim hoje), cards com no mínimo 56px de altura, autofoco
automático em campos de input, eliminação de scroll.

**Observação:** parte disso já pode estar OK (o funil já é decisão-por-tela). Precisa de
auditoria rápida de altura real dos `.opt`/inputs e teste de autofoco em `q7` (idade),
`email`, `name` antes de propor mudança.

**Onde entraria:** `.opt` (CSS), `V.q7`/`V.email`/`V.name` (JS, autofoco).

**Próximo passo:** auditoria + mockup quando o usuário quiser retomar.
