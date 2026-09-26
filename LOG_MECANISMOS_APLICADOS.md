# Mecanismos Aplicados — Groundwork Funnel

Tudo que já está de verdade no `index.html`, testado ao vivo, com commit. Pra ver as
opções que perderam em cada decisão de copy/design, ver [LOG_OPCOES_DESCARTADAS.md](LOG_OPCOES_DESCARTADAS.md).
Pra ver onde cada mecanismo se encaixa no fluxo e o que mais roda na mesma tela, ver
[LOG_MAPA_DE_TELAS.md](LOG_MAPA_DE_TELAS.md).

---

## T1 — Redução de fricção decisória (Lei de Hick)

**Commit:** `700283e`

Menu "Screens" (navegação de debug) só existe atrás de `?debug=1`. Sem isso na URL, o
usuário real não vê nenhuma opção extra na tela `s0` além de "Tap to start".

---

## T2 — Pulso tátil ao selecionar

**Commit:** `7e3ee4d`

Animação `tapPulse` (`@keyframes`, scale 1→1.035→1) disparada via classe `.tap`, aplicada
só no elemento recém-clicado, só quando a opção vira "marcada" (nunca ao desmarcar em
perguntas multi-select).

---

## T3 — Janela de antecipação antes da revelação

**Commit:** `4c4c1bd`

`rev5`/`rev8` abrem com indicador "Tuning in" por 900ms antes do conteúdo aparecer.
Fallback instantâneo pra `prefers-reduced-motion`.

**Nota:** existe uma composição de ritmo identificada entre esse mecanismo e a estrutura
`r1 → q5 → rev5` — ver [LOG_MECANISMOS_PENDENTES.md](LOG_MECANISMOS_PENDENTES.md).

---

## T4 — Contador de compromisso

**Commit:** `4ea3560`

Bloco `.yes` na tela `result`: cada clique único num dos 3 botões de confirmação soma um
contador `0/3`→`3/3` com barra preenchendo em terços. Reclique não duplica.

---

## Mecanismo 01 — Toast de correlação (Dynamic Reward Milestone)

**Commit:** `a92ae41` (implementação inicial) · `f8a8c51` (correção de bug) · `9c1850c`
(trava de disparo único)

**O quê:** toast discreto no rodapé, ~2.6s, calculado 100% das respostas reais (via
`tally()`, sem alterar a função). Nunca mostra `n < 2`.

**Texto final (verbatim, fornecido pelo usuário em `PROMPT_TOAST_CORRELACAO.md`):**
> "Something's coming through — {n} of your last {of} answers line up."

**Onde dispara:** `r1` (logo após `q4`) se `predictVillain()!=="internal_block"`; `q8`
(logo após `q7`) se `predictPersona()===null`. Nunca redundante com `rev5`/`rev8` — a regra
de disparo é o espelho exato da condição que abre essas telas.

**Trava de sessão:** dispara no máximo 1x por sessão inteira (flag `hintShown`, resetada
no "Start over") — decisão tomada depois que o usuário identificou que repetir a mesma
frase duas vezes (mesmo com números diferentes) soaria robótico.

**Bug corrigido:** `correlationHint()` quebrava com `TypeError` sempre que `q7` (único
campo sem objeto de opções em `Q`) entrava no cálculo — deixava o toast pós-Q7
silenciosamente quebrado. Corrigido pulando perguntas sem `.o`, mantendo-as contadas no
total de "respondidas".

**Onde entrou:** `correlationHint()`, `showHintToast()`, `maybeShowHint()` (novas funções),
hook em `render()`. `tally()`/`predictVillain()`/`predictPersona()` não foram alteradas.

---

## Mecanismo 02 — Goal-Gradient UI

**Commit:** `e934d8e` (implementação) · `5c30e10` (recalculado pro Mecanismo 14)

Marcos fixos (25/50/75%) sobre `.track/.fill`, acendendo conforme `answeredCount()` avança.
Testado ao vivo: marco de 25% acende após a 3ª resposta, 50% após a 5ª.

Depois do Mecanismo 14 (barra com bônus de 15%), os marcos foram recalculados pra
continuar representando o progresso real de perguntas (`left: 15 + (p/100)*85`), não a
posição visual comprimida.

**Onde entrou:** `.track`/`.fill` (CSS), `head()` (JS) — usada em `q1`–`q10`.

---

## Mecanismo 04 — Active Agency (60fps)

**Commit:** `a92ae41`

`.opt:active{transform:scale(.985);transition:transform .08s ease-out}` — puro CSS, zero
copy. Validado com uma demo exagerada (15%) fora do `index.html` antes de aprovar o valor
sutil real (1.5%).

---

## Mecanismo 12 — Progressive Reveal (blur), versão corrigida

**Commit:** `ddd1eb9`

**Correção importante:** a primeira versão (timer fixo, blur→foco automático em 450ms) foi
identificada pelo usuário como sem sentido — um blur que se resolve sozinho sem ação do
usuário não retém informação nenhuma, é só decoração com nome científico emprestado.

**Versão aplicada:** o blur (6px) só se desfaz quando a pessoa clica em **"Reveal my
read"** — um botão diferente do "Continue", que só aparece depois do clique. Fluxo:
texto nasce borrado → pessoa marca tags opcionais (Mecanismo 17, só em `rev5`) → clica
"Reveal my read" → blur desaparece → botão "Continue" novo aparece → avança.

**Onde entrou:** `rev5` (com tags) e `rev8` (sem tags, mesmo gate). `wireGate()` (nova
função).

---

## Mecanismo 13 — Dynamic Competence Chart

**Commit:** `ddd1eb9`

Radar SVG (3 eixos: `concrete_lack`/`health_burnout`/`internal_block`), calculado 100% de
`tally()` real. Rótulo: **"Your signal map so far"**.

**Onde entrou:** `r2`, função `competenceChart()` (nova).

---

## Mecanismo 14 — Endowed Progress

**Commit:** `5c30e10`

Barra `.track/.fill` (que antes não existia em `s0`) nasce em 15%, legenda **"A head
start, on us."** abaixo. `head()` comprime a escala real (0–10 respostas) dentro dos 85%
restantes: `pct = 15 + (done/10)*85`, terminando em 100% na 10ª resposta.

**Nota de correção:** a legenda originalmente pedida ("Inicialização estrutural
concluída") foi recusada por inventar um evento técnico falso — ver
[LOG_MECANISMOS_REJEITADOS.md](LOG_MECANISMOS_REJEITADOS.md) pro raciocínio completo.

**Testado ao vivo:** com 1/10 respondida, barra em 23.5% — confere com a fórmula.

---

## Mecanismo 10 — Status Banner (versão final, corrigida)

**Commit:** `8ab45b6`

**Histórico:** rejeitado duas vezes antes de chegar nessa versão — ver
[LOG_MECANISMOS_REJEITADOS.md](LOG_MECANISMOS_REJEITADOS.md) pro pedido original
("system status: structural error active") e a tentativa de reformulação sob o nome
"Predictive Risk Baseline Placement", ambos recusados por afirmar um estado de sistema
fabricado.

**Texto final (fornecido pelo usuário, 2026-09-26):**
> "You're already through more than half of this. Unresolved noise compounds the longer
> it's left — finding it is the first step."

**Por que passa no critério:** a primeira frase é um dado real e sempre verdadeiro na
posição estrutural de `r2` no `FLOW` (6 de 10 perguntas já respondidas nesse ponto do
percurso, fixo pra qualquer usuário que chegue até ali) — não depende de fabricar nada. A
segunda frase reusa a metáfora "noise" já estabelecida no produto, sem afirmar detecção
específica de nenhum estado novo.

**Posicionamento:** `r2`, logo abaixo do `.chartCard` (Mecanismo 13) e acima do
`navHTML("Continue")` — escolhida entre 3 opções por não ter nenhuma sobreposição com
outro mecanismo condicional (diferente de `r1`, que já tem o toast do Mecanismo 01). Ver
raciocínio completo em [LOG_MAPA_DE_TELAS.md](LOG_MAPA_DE_TELAS.md).

**Testado ao vivo:** servidor local, `?debug=1`, tela `r2` — banner renderiza abaixo do
radar de sinal, layout sem quebra, zero erro de console.

**Onde entrou:** `.statusBanner` (CSS nova), string adicionada em `r2()`.

---

## Mecanismo 16 — Fricção Progressiva (auditoria, sem mudança de código)

**Data:** 2026-09-25

Auditoria das 21 telas do `FLOW` por nível de fricção/sensibilidade: só `email` (posição
18/20) e `name` (posição 19/20) pedem dado identificável, e ambas já ficam nas duas
últimas telas antes do resultado. `q7` (idade, posição 11/20) é o único dado demográfico
no meio do percurso, e não identifica ninguém sozinho.

**Veredito:** o funil já estava 100% alinhado. Nenhuma reordenação foi necessária.

---

## Mecanismo 17 — Tags de coautoria

**Commit:** `ddd1eb9`

Combinado com o Mecanismo 12. Tags "Mornings"/"Work calls"/"Late at night"/"Around family"
sob a pergunta "When does it hit hardest?" — texto mantido como estava, sem mudança.
Clicáveis, alternam estado (`.tagChip.on`), opcionais.

**Onde entrou:** `rev5` (não está em `rev8`).
