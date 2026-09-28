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

**Mockup mostrado (2026-09-28, sem código no `index.html` real):** duas barras horizontais
comparando "You: 97.87%" (o `T.STAT` que já existe) vs. "Sector historical average: 45%" —
o número da média foi deixado propositalmente marcado como `⚠️ MOCKUP — numero fake` na
demo, já que é exatamente o dado que falta. Ver print/demo em
`preview_mecanismo_03.html` (scratchpad, não commitado).

**Atualização importante — a trava pode ter um caminho de destravar agora:** desde que o
Mecanismo 18.1 entrou no ar, toda pessoa que completa o quiz e dá e-mail já tem as
respostas reais gravadas na coluna `answers` (jsonb) da tabela `leads` no Supabase. Com
volume suficiente de linhas, dá pra calcular uma média real de verdade via uma query/função
no banco — isso não existia como fonte antes do Mecanismo 18.1.

**Por que ainda está pendente, não aplicado:** (1) o banco está vazio agora (limpamos os
testes) — não tem volume nenhum de dado real ainda pra calcular média nenhuma; (2) falta
decidir a partir de quantas respostas uma média fica "confiável" o suficiente pra mostrar
sem parecer forçada; (3) falta decidir quem/o que calcula esse número (uma função no
Postgres, rodando com que frequência) — nada disso foi desenhado ainda, só a possibilidade
foi identificada.

**Próximo passo:** esperar volume real de leads no Supabase, decidir o critério mínimo de
confiabilidade, e então desenhar a função de cálculo — ou deixar descartado indefinidamente
se o usuário preferir não usar esse dado voluntariamente coletado dessa forma.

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

## Persistência do contador `0/3→3/3` do T4 (escopo cortado do Mecanismo 18)

**Pedido original:** um dos 3 pedidos fundidos no Mecanismo 18 era "persistência cumulativa
nos botões de confirmação do T4" — o contador de `result` sobreviver a um reload.

**Por que ficou de fora:** a especificação final que fechou o Mecanismo 18 (veredito do chat
de copy, 2026-09-26) cobriu só os 4 badges de progresso + banner de retomada — não mencionou
o T4. Além disso, o Mecanismo 18 aplicado limpa o `localStorage` assim que a tela `result` é
alcançada (`clearProgress()` em `render()`), então mesmo que o contador fosse salvo, não
sobreviveria a um reload feito depois do resultado carregado — precisaria de uma chave de
storage separada, não a mesma usada pro progresso das perguntas.

**Onde entraria:** bloco `.yes` em `result`, função `renderResult()`.

**Próximo passo:** decidir se ainda faz sentido — o `result` de um HTML estático sem conta de
usuário significa que "retomar a confirmação" só vale pra quem não fechou a aba, cenário
estreito. Retomar só se o usuário quiser priorizar.

---

## Mecanismos 08/09 — Matriz de Simplicidade de Fogg

Uma ação por tela (já é assim hoje), cards com no mínimo 56px de altura, autofoco
automático em campos de input, eliminação de scroll.

**Observação:** parte disso já pode estar OK (o funil já é decisão-por-tela). Precisa de
auditoria rápida de altura real dos `.opt`/inputs e teste de autofoco em `q7` (idade),
`email`, `name` antes de propor mudança.

**Onde entraria:** `.opt` (CSS), `V.q7`/`V.email`/`V.name` (JS, autofoco).

**Próximo passo:** auditoria + mockup quando o usuário quiser retomar.
