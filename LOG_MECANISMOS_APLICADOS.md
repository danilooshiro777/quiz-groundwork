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

## Mecanismo 18 — Badges de progresso real + persistência/retomada

**Commit:** `0962489`

**Histórico:** pedido 3x com nomes diferentes ("Persistent Data Sinking", "Owned Engagement
Triggers"/Mecanismo 07, persistência do T4) — fundidos num único item pendente. Ficou
bloqueado por (1) badges serem um conceito sem definição no produto e (2) um bug real
encontrado numa demo: a implementação gravava no `localStorage` mas nunca lia de volta no
boot, zerando o progresso visualmente a cada reload mesmo com dado salvo.

**Texto final (fornecido pelo usuário via chat de copy, 2026-09-26):** 4 badges ligados a
marcos reais de `answeredCount()` — nunca e-mail/nome, que o próprio chat de copy apontou
como dado interno de sistema, não conquista da pessoa:

| Marco | Badge | Toast |
|---|---|---|
| 25% das perguntas | Static Thinning | "Static thinning — 25% read." |
| 50% das perguntas | Signal Tuning In | "Tuning in — 50% read." |
| 75% das perguntas | Signal Coming Into Focus | "Coming into focus — 75% read." |
| 100% das perguntas | Signal Read | "Signal read — diagnosis complete." |

**Vocabulário evitado, por regra explícita do chat de copy:** nada de "lock/locked" (o
produto já usa "Blocked Signal" pro problema — travar não pode soar como conquista) nem
"clear/cleared" nos badges/toast (quem limpa o sinal é a oferta paga, não o quiz gratuito).

**Onde dispara:** toast em tempo real, a cada resposta, calculado sobre `answeredCount()`
real — nunca uma tela de recap. Dispara 1x por marco (`shownBadges`, um `Set` persistido).
Toast reaproveita o mesmo componente visual do Mecanismo 01 (`#hintToast`); se os dois
puderem disparar na mesma resposta, o badge tem prioridade (`toastBusy`) e o toast do
Mecanismo 01 é adiado pro próximo gatilho elegível, sem marcar `hintShown`.

**Bug corrigido:** boot agora lê o `localStorage` (`loadProgress()`) antes do primeiro
`render()`, calcula quantas perguntas o snapshot salvo já tem respondidas, e só then decide
se oferece retomada — nunca aplica o snapshot em `S` sem o usuário escolher.

**Retomada — não é silenciosa (decisão explícita do chat de copy):** se existir progresso
salvo incompleto (`0 < done < 10`), a tela `s0` troca o conteúdo padrão por um banner:
> "You were this close to the signal — pick up where you left off, question {n}?"

**Nota de revisão (2026-09-26):** o texto original do chat de copy era "Pick up where the
signal left off — question {n}?". O usuário trouxe uma proposta alternativa ("We were on
the verge of identifying the signal—pick up where you left off—question {n}?"), sinalizei
que ficava redundante (duas formas de dizer "retomar" na mesma frase) e longa pra caixa do
banner, sugeri uma versão enxuta, e o texto final acima foi o que o usuário escolheu — ver
as três versões completas em [LOG_OPCOES_DESCARTADAS.md](LOG_OPCOES_DESCARTADAS.md).

com botão **"Continue"** (aplica o snapshot em `S`, restaura `shownBadges`, pula direto pra
próxima pergunta não respondida) e **"Clear it and restart"** (`clearProgress()`, `S` e
`shownBadges` resetados, tela `s0` volta ao normal).

**Limpeza automática:** `localStorage` é limpo no "Start over" (botão `again` em `result`) e
assim que a tela `result` é alcançada — evita oferecer retomada de uma sessão já concluída.

**Escopo cortado:** a persistência do contador `0/3→3/3` do T4 (um dos 3 pedidos originais)
não fazia parte da especificação final e ficou de fora — ver
[LOG_MECANISMOS_PENDENTES.md](LOG_MECANISMOS_PENDENTES.md).

**Testado ao vivo:** servidor local, `?debug=1` — badge de 25% disparou exatamente ao
responder a 3ª pergunta (`q3`), badge de 50% ao responder a 5ª (`q5`), `localStorage`
confirmado gravando `{a, name, email, age, badges}` após cada resposta. Reload no meio do
quiz mostrou o banner de retomada com o número de pergunta correto ("question 4"), "Continue"
recolocou exatamente em `q4` sem re-disparar o badge de 25% já visto, e "Clear it and
restart" voltou ao `s0` padrão com `localStorage` confirmado vazio. Zero erro de console em
todos os passos.

**Onde entrou:** `loadProgress()`/`saveProgress()`/`clearProgress()`/`computeDoneFrom()`
(novas), `BADGES`, `shownBadges`, `resumeSnapshot` (novos), `checkBadges()` (nova),
`showHintToast()` renomeada para `showToast()` com `toastBusy` adicionado, `s0()` (branch de
retomada), `question()`/`V.q7` (chamadas a `checkBadges()`/`saveProgress()`), `render()`
(limpeza ao chegar em `result`), botão `again` (limpeza ao reiniciar). `tally()` e as demais
funções do motor de pontuação não foram alteradas.

---

## Mecanismo 18.1 — Captura de lead via Supabase (recuperação por e-mail)

**Commits:** `0962489`→ integração inicial · `7de0760` → correção da causa raiz do bug de RLS

**O quê:** assim que a pessoa digita um e-mail válido, grava `{email, name, answers}` numa
tabela `leads` no Supabase (backend próprio, não é `localStorage`). Atualiza esse mesmo
registro a cada tela seguinte (`name`, `result`, com `villain`/`persona`/`completed`).
Objetivo: recuperação via e-mail marketing de quem abandona o quiz depois de dar o e-mail
mas antes de terminar — o Mecanismo 18 (local) não resolve isso porque não sai do
navegador da própria pessoa.

**Por que numerado como 18.1 e não 19:** é uma extensão direta do Mecanismo 18 (mesma
motivação — não perder progresso/contato da pessoa) só que com backend real em vez de
`localStorage`. O número 19 ficou reservado pra um mecanismo futuro diferente.

**A novela do RLS (vale a pena registrar, custou ~3h de investigação):** toda tentativa de
`insert`/`upsert` na tabela `leads` via API (`anon`/`sb_publishable_` key) falhava com
`"new row violates row-level security policy"` (`42501`, HTTP 401) — mesmo com a política
de RLS mais liberada possível (`for insert to public with check (true)`), mesmo com todos
os `grants` corretos, mesmo rodando `set role anon; insert...` direto no SQL Editor sem
erro nenhum. Testado com as duas gerações de chave (legada JWT e `sb_publishable_` nova),
via `curl` e via `supabase-js` real no navegador, em **dois projetos Supabase diferentes**
(um recriado do zero) — erro idêntico nos dois. `service_role` (que ignora RLS) funcionava
perfeitamente, isolando o problema especificamente na resolução do papel `anon`.

**Causa raiz real, achada por fora (usuário trouxe a pista de um resumo de vídeo/fórum):**
o PostgREST monta toda query de `INSERT`/`UPSERT` com uma cláusula `RETURNING *` implícita
por baixo dos panos (confirmado direto no log do Postgres) — **mesmo quando o cliente não
pede o dado de volta**. Isso exige que o papel que está inserindo tenha visibilidade de
`SELECT` sobre a linha, mesmo só pra devolver o resultado internamente. Como a tabela
`leads` nunca teve política de `SELECT` pra `anon` (decisão consciente, ver
[LOG_OPCOES_DESCARTADAS.md](LOG_OPCOES_DESCARTADAS.md) — não queríamos que qualquer
visitante conseguisse listar a tabela de leads pela API), **toda** transação de escrita
morria nesse `RETURNING` interno, mesmo a INSERT em si sendo permitida.

**A correção:** `Prefer: return=minimal` no header elimina a necessidade do `RETURNING`
(confirmado via `curl`: `INSERT` simples com esse header retornou `201` sem exigir SELECT).
Mas `UPSERT` via `on_conflict`/`resolution=merge-duplicates` **continua** exigindo SELECT
mesmo com `return=minimal` (o Postgres precisa "enxergar" se já existe conflito pra decidir
entre inserir ou atualizar). Solução final: abandonar `upsert()` do `supabase-js` e usar
`fetch()` cru — primeira sincronização da sessão é um `POST` simples (insere), todas as
seguintes são um `PATCH` filtrado por e-mail (`?email=eq....`, sem `ON CONFLICT`), com uma
flag local `leadSynced` controlando qual dos dois usar. Isso preserva a trava de SELECT
(anon nunca consegue ler a tabela) e funciona 100% com `return=minimal`.

**Armadilha durante o diagnóstico:** um teste de verificação via `curl` usando só o header
`apikey` (sem `Authorization: Bearer`) pareceu mostrar a tabela com 0 linhas mesmo depois
de inserts bem-sucedidos — quase gerou um alarme falso de "dado não está persistindo".
Confirmado direto via SQL Editor que era erro de teste (faltou o header), não um bug novo.

**Onde entrou:** `SUPABASE_URL`, `SUPABASE_ANON_KEY` (novas constantes), `syncLead()`
(nova, reescrita), chamadas em `V.email`/`V.name` (no clique de "Continue") e em `render()`
(ao chegar em `result`, com `completed:true, villain, persona`). SDK `@supabase/supabase-js`
removido do `<head>` — não é mais necessário, tudo via `fetch()` nativo.

**Testado ao vivo:** fluxo completo e-mail → nome, `POST` retornando `201`, `PATCH`
retornando `204`, registros confirmados via SQL direto no painel.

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
