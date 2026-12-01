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
| 100% das perguntas | Signal Read | "Signal coming through — 100% read." (trocado em 2026-11-03; antes: "Signal read — diagnosis complete.") |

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

**Decisão de produto (2026-10-22, confirmada pelo usuário):** isso é intencional. Quem chega no resultado e fecha a
página recomeça do zero; o resultado não é recuperável. A liberação posterior por e-mail (link assinado, só para quem
controla o e-mail) foi considerada e fica como ideia futura, em `LOG_MECANISMOS_PENDENTES.md`.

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

**Commits:** `0962489` → integração inicial · `7de0760` → 1ª tentativa de correção (incompleta,
ver abaixo) · `29ce1d9` → renomeado de 19 pra 18.1 · `78df1a5` → correção final (função RPC +
fila serial)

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

**1ª tentativa de correção (`7de0760`), incompleta:** `Prefer: return=minimal` no header
elimina a necessidade do `RETURNING` num `INSERT` simples (confirmado via `curl`: retornou
`201` sem exigir SELECT). Daí a ideia foi: primeira sincronização = `POST` simples (insere),
seguintes = `PATCH` filtrado por e-mail (`?email=eq....`, sem `ON CONFLICT`, com flag local
`leadSynced` controlando qual usar) — pra fugir do `UPSERT`/`ON CONFLICT`, que também exige
SELECT pra resolver o conflito. **Isso pareceu funcionar** (testes rápidos via `curl`
mostraram `204` de sucesso), mas um teste de confirmação mais completo pedido pelo usuário
("pode confirmar que ficou tudo certo?") revelou o problema: **`UPDATE` sofre do mesmo mal
que `INSERT`** — pra aplicar o filtro `email=eq....`, o Postgres também precisa de
visibilidade de `SELECT` sobre a linha. Sem política de SELECT, o `PATCH` "não encontra"
nenhuma linha pra atualizar, roda um update de 0 linhas, e **mesmo assim retorna `204`**
(sucesso, sem erro nenhum) — silenciosamente não fazia nada. `name`, `completed`, `villain`
ficavam sempre `null`/`false`, mesmo com todo o fluxo "funcionando" sem erro no console.

**Correção final (`78df1a5`):** criada uma função no Postgres, `upsert_lead(...)`, marcada
`security definer` — roda com o privilégio de quem criou a função (não do `anon` que chama
ela), então enxerga a tabela livremente por dentro, sem precisar de nenhuma política de
SELECT/INSERT/UPDATE pra `anon`. A função faz o `INSERT ... ON CONFLICT (email) DO UPDATE`
internamente. No lado do Supabase: `grant execute` dessa função pro `anon`/`authenticated`,
e **revogados** os grants diretos de INSERT/UPDATE na tabela + removidas as políticas de
RLS antigas — agora `anon` não consegue tocar na tabela `leads` de jeito nenhum, só chamar
essa função específica (mais trancado que antes, não menos). No cliente: `syncLead()` só
faz um `POST` pra `/rest/v1/rpc/upsert_lead`, sempre — sem branch de insert-vs-update,
porque isso já é resolvido dentro da função.

**Bug 2, achado na mesma rodada de confirmação:** as telas `name` e `result` são adjacentes
no `FLOW` (sem tela entre elas), então os dois `syncLead()` disparam com ~4ms de diferença
— uma corrida real entre duas chamadas concorrentes na mesma linha, que intermitentemente
deixava o `completed:true` do resultado ser sobrescrito. Corrigido com uma fila serial
(`leadSyncChain`, uma promise encadeada) — cada chamada só sai depois que a anterior
terminou, garantindo a ordem independente de timing de rede.

**Armadilha durante o diagnóstico (não é bug, foi erro de teste meu):** uma verificação via
`curl` usando só o header `apikey` (sem `Authorization: Bearer`) mostrou a tabela com 0
linhas mesmo depois de inserts bem-sucedidos — quase virou um alarme falso de "dado não
persiste". Confirmado via SQL Editor que era só o header faltando, não um bug novo.

**Onde entrou:** `SUPABASE_URL`, `SUPABASE_ANON_KEY` (novas constantes), `syncLead()` e
`leadSyncChain` (reescritas), chamadas em `V.email`/`V.name` e em `render()` (ao chegar em
`result`). SDK `@supabase/supabase-js` removido — tudo via `fetch()` nativo. No banco:
função `public.upsert_lead()` (nova), grants/políticas antigas da tabela `leads` revogados.

**Testado ao vivo, duas vezes seguidas, com verificação de rede detalhada:** fluxo completo
e-mail → nome → resultado, confirmando via `service_role` no SQL Editor que `name`,
`villain`, `persona` e `completed` chegam certos **em toda execução**, não só às vezes.

---

### Revisão do 18.1 (2026-10-22): sem duplicata, sem linha órfã, captura ao digitar

**Achados do teste ao vivo:** (1) o envio só acontecia no clique em "Continue", ao contrário do que este log dizia
("assim que digita"); (2) a validação era só `includes("@")`: aceitava "@" e dois e-mails colados; (3) o e-mail ia como
digitado e o banco tinha `UNIQUE (email)` comum, então "Ana@x.com" e "ana@x.com" viravam dois leads; (4) corrigir o
e-mail depois de avançar deixava a linha com o e-mail errado no banco.

**Banco** (migração aplicada pelo usuário no SQL Editor em 2026-10-22; arquivos `SQL_LEADS_MIGRACAO_2026-10-22.sql` e
`SQL_LEADS_ROLLBACK_2026-10-22.sql`): coluna `lead_id uuid` + índice único; índice único em `lower(email)` e check
`email = lower(btrim(email))`; `upsert_lead` ganhou o 7º parâmetro `p_lead_id` (default null), normaliza o e-mail,
recusa e-mail inválido (erro 22023 `invalid_email`), atualiza a MESMA linha quando o `lead_id` já existe (corrigir o
e-mail não cria linha nova) e funde as linhas quando a pessoa corrige para um e-mail que já existe. A versão antiga de
6 parâmetros saiu (duas versões deixariam o PostgREST ambíguo); quem ainda chama no formato antigo continua funcionando.

**Quiz:** `validEmail` (`algo@dominio.tld`, sem espaço e com um único "@"), `cleanEmail` (trim + minúsculas), `gw_lid`
(lead_id por preenchimento, separado do `gw_tid` da telemetria; troca ao chegar no resultado), captura ao digitar com
espera de 1,2s depois da última tecla, ao sair do campo e quando a aba some (`visibilitychange`), `keepalive:true`,
deduplicação do corpo já enviado (volta a tentar se o envio falhar). Textos e pontuação intactos; novo SHA-256 do
`<script>`: `d14e5814a051bc0bca270dd4bb08a6902ddb517c0f5d7b53715824e1d2b38b3b`.

**Testado:** local (gravador de rede) e contra o banco real: e-mail digitado com maiúsculas chega em minúsculas;
corrigir o e-mail na mesma visita deixa 1 linha; mesmo e-mail em maiúsculas com `lead_id` novo adota a linha (0
duplicata); corrigir para e-mail existente funde (1 linha, nome e `completed` preservados); e-mails inválidos dão 400
`invalid_email`; formato antigo é aceito e normalizado. Linhas de teste apagadas (total de leads voltou a 0).

**Limites conhecidos:** e-mail que parece válido mas está errado (`ana@gmial.com`) não é detectado; quem larga a página
exatamente num endereço incompleto-mas-válido (ex.: `ana@exemplo.co`) fica com esse endereço; a captura antes do clique
em "Continue" e a idade dentro das respostas pedem revisão de consentimento (CASL) com o advogado. A tabela `leads`
ainda tem privilégio de SELECT para `anon` (sem política, o RLS devolve vazio); revogar seria defesa em profundidade.

---

### 18.1: lead_id por preenchimento e retomada no portão do e-mail (2026-10-22, mesmo dia)

**Problema (duas pessoas no mesmo aparelho):** o `lead_id` ficava guardado no aparelho e só trocava ao chegar no
resultado. Se a primeira pessoa saísse depois de digitar o e-mail e a segunda começasse no mesmo aparelho, a segunda
reaproveitava o `lead_id` e o servidor atualizava a linha da primeira (o lead da primeira se perdia, e o nome podia
misturar). Confirmado que "Tap to start" não trocava.

**Agora:** o `lead_id` vive só em memória (nasce a cada abertura da página; não existe mais `gw_lid` no aparelho) e
troca em "Tap to start", em "Clear it and restart" e ao chegar no resultado. Corrigir o e-mail na mesma visita continua
atualizando a mesma linha; a mesma pessoa voltando com o mesmo e-mail cai na mesma linha (o servidor une pelo e-mail);
voltando com outro e-mail vira uma segunda linha em vez de substituir.

**Retomada no portão do e-mail:** o progresso com as 10 respostas (antes ignorado) agora também gera o banner de
retomada, com o texto "You were this close to the signal — pick up where you left off, one last step?", e "Continue"
leva direto à tela do e-mail com as respostas restauradas. E-mail e nome NÃO ficam guardados no aparelho (uma segunda
pessoa não vê o e-mail da primeira). O banner de quem saiu no meio (perguntas 1 a 9) não mudou.

**Testado ao vivo contra o banco real** (Pessoa A digita o e-mail e sai; A volta pela retomada nova e usa o mesmo
e-mail em maiúsculas; Pessoa B chega ao mesmo aparelho, clica em "Clear it and restart", faz o quiz com outro e-mail):
`lead_id` trocou em cada passo (clear, tap, resultado); A ficou com 1 linha, intacta, e B com a sua; sem duplicata.
Linhas de teste apagadas (leads = 0). Textos e pontuação intactos; novo SHA-256 do `<script>`: `3c01274799f3385ae4b436d8cc6844faa98fb721b58a8bd5aa6d0fc064fc9afd`.

---

### 18.1: respostas novas zeram o resultado antigo (2026-10-22, mesmo dia)

**Problema:** quando a mesma pessoa (mesmo e-mail) refazia o quiz, as respostas da linha eram trocadas pelas novas, mas
vilão, persona e `completed` da vez anterior ficavam (o `coalesce` mantém o valor antigo quando o novo vem vazio). Se
abandonasse no portão do e-mail, a linha ficava com respostas novas e resultado velho.

**Banco** (aplicado pelo usuário no SQL Editor; `SQL_LEADS_RESETAR_RESULTADO_2026-10-22.sql`, reversão em
`SQL_LEADS_RESETAR_RESULTADO_ROLLBACK_2026-10-22.sql`): `create or replace` da `upsert_lead` (mesma assinatura): se
`p_answers` chega e é DIFERENTE (`is distinct from`, comparação jsonb: a ordem das chaves não importa) das guardadas,
vilão, persona e `completed` passam a valer só o que vier na mesma chamada (vazio / false). Respostas iguais: nada é
zerado. O nome nunca é zerado. O quiz não mudou para isso.

**Testado no banco real** (e-mail de teste, depois apagado; leads = 0): concluir (3 envios) mantém o resultado; voltar
com o mesmo e-mail em maiúsculas e respostas diferentes e abandonar no portão deixa 1 linha com respostas novas e
resultado vazio, nome preservado; concluir de novo grava o resultado novo; mesmas respostas (inclusive com as chaves em
outra ordem) não zeram nada; formato antigo (sem `lead_id`): só o nome não zera, respostas diferentes zeram.

---

### Correção do "Back" nas telas de revelação (2026-10-23)

**Achado (teste do Mecanismo 05):** o avanço (`next()`) pula `rev5` e `rev8` quando a frase delas não vale para a pessoa
(`rev5`: vilão previsto `internal_block` e Q5 diferente de "None"; `rev8`: persona prevista igual à persona da Q8), mas o
"Back" só fazia `go(i-1)`, "uma tela para trás na lista". Quem não se encaixava via, ao voltar da Q6 ou da Q9, uma
revelação que o quiz tinha escondido na ida ("Something here… we kind of knew you'd pick that one" / "That confirms what
we've suspected…"), uma afirmação sem base. Defeito de antes das mudanças de hoje.

**Correção:** a regra de pular virou uma função só, `skipScreen(s)`, usada por `next()` e por um novo `prev()`; os dois
"Back" (`wire()` e `wireGate()`) chamam `prev()`. O primeiro "Back" continua desligando o auto-avanço (Mecanismo 05.1).

**Testado:** ida até a Q9 e volta apertando "Back" até o início, nos 4 casos (nenhuma revelação, só `rev5`, só `rev8`,
as duas): em todos a volta passa exatamente pelas mesmas telas da ida, em ordem inversa; revelação vista na ida aparece
na volta, revelação pulada na ida não aparece. Observação: a tela de priming não tem botão "Back" (só "Skip this" e
"Continue"), então a volta não atravessa o priming. Textos e pontuação intactos; novo SHA-256 do `<script>`: `80489cf5166e61ec79f68041004273d41430b52cc9cb7e2ae38a8d4543c961da`.

---

## Mecanismo 05 — Frictionless Kinetic Flow (auto-avanço)

**Data:** 2026-09-28

**O quê:** ao marcar uma opção em pergunta de escolha única, a tela avança sozinha,
sem precisar clicar em "Continue". Baseado no Fogg Behavior Model / redução de fricção —
cada clique extra é uma chance a mais de a pessoa hesitar ou desistir.

**Escopo (v2, refinado a partir de uma v1 mais ampla):**
- **Manuais (sem auto-avanço):** `q1`, `q2`, `q3` (multi-select — nunca poderia ter
  auto-avanço, quebraria a seleção múltipla), `q10` (decisão explícita do usuário — servir
  de pausa deliberada antes do gate de e-mail/nome).
- **Auto-avanço (900ms):** `q4`, `q5`, `q6`, `q8`, `q9`.

**Por que `q1`–`q3` ficaram de fora (mudança de escopo, v1→v2):** a proposta original
cobria toda pergunta de escolha única, incluindo `q1`/`q2`. O usuário pediu pra reconsiderar
("e se depois da Q3 entrasse o auto avanço?") — manter o início do funil manual evita a
pessoa ser jogada pra próxima pergunta antes de se situar no formato do quiz.

**Conflito encontrado e corrigido (mesma sessão):** o toast do Mecanismo 18 (badges) e do
Mecanismo 01 (correlação) é um elemento fixo (`#hintToast`) fora da área trocada por
`render()` — sobrevive à troca de tela. Com um tempo fixo curto, isso causava sobreposição
real em `q5` (badge de 50% mostra "Tuning in — 50% read." bem quando a tela troca pra
`rev5`, que tem seu próprio indicador com o mesmo texto "Tuning in") e cortava o tempo de
leitura em `q8`. Corrigido checando a flag `toastBusy`: se um toast acabou de disparar
nessa resposta, o avanço espera 2.6s (duração do toast) em vez do tempo padrão. Ver
detalhe completo em
[LOG_MAPA_DE_TELAS.md](LOG_MAPA_DE_TELAS.md#q5q8--mecanismo-05-auto-avanço-vs-toast-mecanismo-0118--resolvido-em-2026-09-28).

**Testado ao vivo:** servidor local, `?debug=1`. `q4` (sem toast nesse ponto): clique →
avança pra `r1` sem precisar de "Continue". `q5` (badge de 50% disparado nessa resposta):
clique → toast "Tuning in — 50% read." visível por 2.6s completos, sem a tela trocar por
baixo → só então avança pra `rev5`, sem sobreposição de texto. `q1`/`q2`/`q3` confirmados
manuais (opção marcada, "Continue" habilitado, sem avanço automático).

**Onde entrou:** `AUTO_ADVANCE_FROM` (nova constante), `.opt.onclick` dentro de
`question()` — `setTimeout(next, ms)` condicionado a
`!multi && turnedOn && !autoAdvanceOff && AUTO_ADVANCE_FROM.includes(key)`. Nenhuma
mudança em `Q`/`R`/`T`, `tally()` ou telas de reforço/reveal (`r1`–`r3`, `rev5`, `rev8`),
que continuam 100% manuais.

---

### Ajuste do tempo do auto-avanço nas Q5 e Q8: híbrida (2026-10-23)

**Contexto:** quando uma resposta abre um toast (badge de 50% na Q5, de 75% na Q8), o avanço esperava o toast inteiro
(2,6s) antes de trocar de tela, para ele não dividir a tela com o indicador "Tuning in" da `rev5`/`rev8`. Medido ao vivo:
o avanço trocava a tela no mesmo milissegundo em que o toast sumia; na Q5 o botão fica fora da tela, então a espera era
2,6s de tela parada. Depois que o toast foi para o topo (sem cobrir conteúdo), a espera longa só continuava a fazer
sentido antes de uma revelação.

**Híbrida aplicada:** `const revNext=/^rev[58]$/.test(FLOW[i+1])&&!skipScreen(FLOW[i+1]); const ms=toastBusy?(revNext?2600:1500):900;`
Se a próxima tela é uma revelação que vai aparecer: 2,6s (suspense limpo, sem toast por cima). Se é uma pergunta comum:
1,5s (o toast passa por cima dela por ~1,1s sem cobrir nada). Sem toast: 0,9s como antes.

**Testado** (cópia de teste, depois de aplicado no projeto): Q5 com revelação 2617ms; Q5 sem 1526ms; Q8 com 2617ms; Q8 sem
1526ms; Q4/Q6/Q9 ~920ms. Mostrado em duas corridas completas e lentas (com as duas revelações, e sem nenhuma): a
`rev5` e a `rev8` abriram limpas quando aparecem, e as Q6/Q9 abriram direto quando não. Textos e pontuação intactos;
novo SHA-256 do `<script>`: `175b789b2dbe05e08d6b886e5a182ae5529f4fc0505808a5b563a7f5516f00f7`.

## Mecanismo 05.1 — Fill no botão + opt-out silencioso via "Back"

**Data:** 2026-09-28

**O quê:** dois ajustes ao Mecanismo 05, pedidos pelo usuário depois de ver a v1 (avanço em
360ms sem feedback visual) ao vivo:

1. **Fill no botão:** o botão de avançar (qualquer um, nas telas com auto-avanço) enche da
   esquerda pra direita com um brilho claro por cima da cor normal, durando exatamente o
   tempo até o avanço disparar. Dá a sensação de "carregando/pontuando" que o usuário pediu,
   inspirada no contador `0/3→3/3` do T4 — mas implementada como preenchimento de tempo
   (não contador cumulativo), já que aqui é clique único, não 3 confirmações distintas.
2. **Tempo do auto-avanço subiu de 360ms → 900ms:** o valor original era rápido demais pro
   fill ser percebido como preenchendo (era só um "flash") — nem a ferramenta de screenshot
   do assistente conseguia capturar o meio da animação em 360ms, sinal de que o olho humano
   também não teria essa chance. 900ms deixa o fill visível e ainda é bem mais rápido que um
   ciclo manual de apertar um botão separado (~800ms-1.5s na prática).
3. **Opt-out silencioso via "Back":** o primeiro clique em "Back", em qualquer tela do quiz,
   desliga o auto-avanço pro resto da sessão — sem toast, sem aviso nenhum, sem elemento de
   UI novo. Resolve a pergunta "e se a pessoa se sentir incomodada com a velocidade?" sem
   precisar de um toggle de configuração (que contradiria o próprio objetivo do Mecanismo 05
   de remover decisão) e sem depender de reação em tempo real durante o fill (testamos: 900ms
   ainda é curto demais pra alguém decidir cancelar dentro da janela — por isso o desligamento
   acontece via um clique feito *depois*, sem pressão de tempo).

**Descartado no caminho:** uma primeira versão mostrava um toast "Auto-advance turned off —
go at your own pace." ao desligar. O usuário pediu pra tirar — fica 100% silencioso.

**Testado ao vivo, do zero em `s0`:** `Tap to start` → Q1/Q2/Q3 manuais → Q4 respondida →
fill visível no botão "Name it" → avança sozinho pra `r1` em 900ms → clique em "Back" →
volta pra Q4, **sem toast** → segue até Q5 → responde → fica parada, confirmando que o
desligamento vale pro resto da sessão, não só na tela onde clicou Back. Zero erro de
console.

**Reteste em 2026-10-28 (375x812, cópia sem banco, código atual):**
- Fill na Q4 (sem toast): duração CSS 900ms, largura linear 0→89% aos 812ms, avanço aos ~900ms; o botão da tela
  seguinte volta a 0%.
- Fill na Q5 (toast "Tuning in — 50% read." ativo, próxima tela é pergunta comum): duração 1500ms, linear até 92% aos
  1,4s, avanço aos ~1,6s (espera híbrida de 2026-10-23).
- "Back" na Q6: volta à Q5 sem nenhum toast (nem no clique, nem 1s depois); a resposta da Q5 continua marcada; responder
  de novo na Q5 não anima o fill (sem `transitionDuration`) e não avança, nem em 3,5s. O desligamento segue valendo
  para as perguntas seguintes (usado o botão "Continue" para avançar à mão).
- Posição do botão na página (altura 812): Q5 topo 830/base 884 (**fora da tela**, precisa rolar), Q6 529/583,
  Q8 650/704, Q9 500/555; Q4 visível, rente à borda de baixo. Em telas mais baixas (ex.: 667px) mais perguntas ficam
  com o botão fora da tela, e o fill não é visto.
- Movimento reduzido: o CSS global (`transition:none`) faz o fill aparecer cheio de uma vez; o avanço continua no mesmo tempo.
- Não coberto por mudança: `autoAdvanceOff` é só uma variável em memória (não vai para `localStorage`), então recarregar
  a página ou retomar pelo banner liga o auto-avanço de novo.

**Onde entrou:** `.ctaFill` (CSS nova), `navHTML()` (elemento `<span class="ctaFill">`
adicionado dentro do botão), `autoAdvanceOff` (nova variável de sessão), `wire()` (Back
seta `autoAdvanceOff=true` antes de navegar), `.opt.onclick` dentro de `question()`
(anima o fill via `requestAnimationFrame` + `transitionDuration`, tempo padrão subiu pra
900ms). Nenhuma mudança em `Q`/`R`/`T`.

---

## Mecanismo 06 — Cognitive Relief Framing

**Data:** 2026-09-28

**O quê:** em `q4` e `q5` — as duas perguntas mais introspectivas/pesadas do funil —, o
avanço passa a ser enquadrado como "via de alívio" do que acabou de ser nomeado. Dois
elementos novos por tela, nenhum toque em `Q`/`R`/`T`:
- Uma linha nova (kicker) acima do título da pergunta.
- O texto do botão de avançar, só nessas duas telas (nas demais continua "Continue").

**Texto final (fornecido pelo usuário via chat de copy, 2026-09-28):**

| Tela | Kicker | Botão |
|---|---|---|
| `q4` | "Naming it is how the signal starts coming through." | "Name it" |
| `q5` | "The ones you recognize stop running in the background." | "Let it out" |

**Por que esse texto exato (raciocínio do chat de copy):** "coming through" em `q4` reusa a
mesma palavra já usada no toast de correlação do Mecanismo 01 ("Something's coming
through..."), amarrando a experiência ao mesmo fio em vez de introduzir imagem nova no
ponto mais pesado do quiz. "Running in the background" em `q5` mantém o tema de sinal/ruído
sem usar "noise" (reservado aos 3 resultados finais: Cutoff/Overload/Origin Noise) nem
"pattern" (reservado ao rótulo do resultado). Nenhuma das duas frases promete resolução —
descrevem só o efeito imediato de nomear/reconhecer algo, nunca "limpar" o bloqueio (isso é
entrega da oferta paga, não do quiz). Aplicado só em `q4`/`q5` de propósito — generalizar
pra outras perguntas satura o efeito exatamente onde ele mais importa (maior risco de
abandono).

**Testado ao vivo:** servidor local, `?debug=1`. `q4` mostra o kicker e o botão "Name it";
clique na opção aciona o Mecanismo 05 normalmente (auto-avanço pra `r1` sem interferência).
`q5` mostra o kicker e o botão "Let it out". Zero erro de console.

**Reteste em 2026-10-28 (375x812 e 320x568, cópia sem banco, código atual):**
- Botão e kicker em todas as perguntas: Q1-Q3 "Continue"; **Q4 "Name it" + kicker "Naming it is how the signal starts coming
  through."**; **Q5 "Let it out" + kicker "The ones you recognize stop running in the background."**; Q6-Q9 "Continue";
  Q10 "See my result". Kicker só existe em Q4 e Q5. Textos idênticos aos de `RELIEF_KICKER`/`RELIEF_CTA`.
- Botão começa desativado sem resposta e ativa ao marcar, com o texto próprio nos dois estados.
- Largura: em 375px o kicker da Q4 cabe em 1 linha, rente à margem direita (borda em 356 de 357); em 320px quebra em 2
  linhas ("through." sozinho na 2ª), sem rolagem horizontal; kicker da Q5 sempre em 2 linhas. Contraste âmbar `--accent`
  sobre `--ground`: 9,04:1.
- Posição do botão na página: em 375x812 o "Let it out" (Q5) fica fora da tela; em 320x568 o "Name it" (Q4) também
  (topo em 846). Ver `LOG_MECANISMOS_PENDENTES.md` (Mecanismo 05.1, mesmo tema do fill).

**Onde entrou:** `.reliefKicker` (CSS nova), `RELIEF_KICKER`/`RELIEF_CTA` (novas
constantes), `question()` — kicker condicional acima de `.qtitle` e texto do botão
condicional, ambos só disparando pra `key` em `RELIEF_KICKER`/`RELIEF_CTA`. Nenhuma mudança
em `Q`, `R`, `T`, no motor de pontuação, ou em qualquer copy já existente.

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

**Reteste em 2026-10-28 (375x812, cópia sem banco, código atual):**
- Aparece só em `rev5` (`tagRefine()` é chamada uma única vez, em `rev5`; não existe em `rev8` nem em outra tela).
- 4 tags, abaixo do texto borrado e acima de "Back"/"Reveal my read", com a pergunta "When does it hit hardest?" em
  `--fs-xs` na cor `--faint`. Tocar alterna `.on` (âmbar) e `aria-pressed` true/false; qualquer combinação, inclusive
  nenhuma; "Reveal my read" e "Continue" funcionam sem marcar nada.
- Depois de "Reveal my read" as tags continuam na tela, com o mesmo estado, e ainda podem ser alteradas.
- Tamanho de cada tag: 96/103/116/126px de largura por **40px de altura** (abaixo dos 44px de alvo de toque).
- A seleção **não é guardada nem enviada**: `wireTags()` só troca a classe; nada em `localStorage` (só `groundwork_progress` e
  `gw_tid`), nada em `S.a`/`p_answers`, não entra no resultado. Ao sair da tela e voltar (Continue -> Back) as tags voltam
  todas desmarcadas e o texto volta borrado (o blur é o comportamento do Mecanismo 12).

---

## Mecanismos 08/09 — Matriz de Simplicidade de Fogg (auditoria + autofoco)

**Data:** 2026-09-28

**Auditoria feita ao vivo, medindo o DOM real** (desktop e viewport mobile ~375px):

| Critério | Resultado |
|---|---|
| Uma ação por tela | ✅ Já era assim — nenhuma mudança |
| Cards `.opt` ≥ 56px de altura | ✅ Medido: 60-87px em todas as perguntas, incluindo `q4` (6 opções) e `q3` (multi, 5 opções) — nenhuma mudança |
| Sem scroll | ✅ Testado em `q3`/`q4` no viewport mobile mais apertado — nenhuma tela rola |
| Autofoco em campos de input | ❌ Gap real, corrigido — ver abaixo |

**O quê (única mudança aplicada):** `q7` (idade), `email` e `name` agora focam
automaticamente no campo assim que a tela carrega — no celular, o teclado já abre direto,
sem precisar tocar no campo primeiro. Antes, `document.activeElement` ficava em `BODY` nas
três telas.

**Testado ao vivo:** `?debug=1`, pulando direto pra `q7`, `email` e `name` — `activeElement`
confirmado como `age`/`em`/`nm` respectivamente em todas as três, cursor piscando e contorno
de foco visível no campo. Zero erro de console.

**Onde entrou:** `inp.focus()` adicionado em `V.q7()`, `V.email()`, `V.name()`, logo após o
`oninput`. Nenhuma mudança em `Q`/`R`/`T` ou em CSS (`.opt` já estava dentro do padrão).

**Reauditoria em 2026-10-28** (as 21 telas pelo menu `?debug=1`, cópia sem banco, código atual; viewports 375x812, 375x667 e 320x568;
altura do botão = base do último botão da tela na página, "fora" = abaixo da altura da janela):
- **Autofoco:** `q7`, `email` e `name` continuam com o campo focado nos 3 tamanhos.
- **Cards `.opt`:** altura mínima 60px (q1 a q4, q6, q9, q10 em 375px; 87px em q5, q8 e em q1/q6 a 320px). Tags: 40px (`.tagChip`).
- **Largura:** nenhuma tela passa da largura da janela (scrollWidth = largura) em 320px; a única leitura diferente (376) veio do painel de teste
  que mudou o próprio tamanho ao abrir o resultado.
- **Sem rolagem — não vale mais.** O botão fica **fora da tela** em: 375x812: q5 (889), reforço 2 (932), reforço 3 (1501);
  375x667: também q1 (780), q3 (731), q4 (803), reforço 1 (769), `rev5` (680), q8 (710), priming 2 (703); 320x568: quase todas
  as telas (exceto q7, email e name). Sem desfecho: antes da Mec. 06 e das tags da `rev5`/`rev8` a conta era outra.
- **Uma ação por tela:** `rev5` e `rev8` agora têm duas ações em sequência (marcar uma tag e depois revelar), por decisão do usuário
  (Mecanismo 17 obrigatório, 2026-10-28).
- **Pendente de confirmar no celular real:** `email` chega depois da tela `load` (temporizador), então o `focus()` não vem de um toque;
  iOS/Chrome do celular costumam não abrir o teclado nesse caso. Na `q7` e no `name` o foco vem logo depois de um toque no botão.

---

## Auditoria de otimização mobile (pós Mecanismos 08/09)

**Data:** 2026-09-29

Usuário pediu uma auditoria adicional de mobile porque o tráfego vai ser segmentado pra
quem está usando celular. Checando o código-fonte e medindo ao vivo em viewport estreito
(320px, tipo iPhone SE), o funil já tinha boa base: meta viewport certa (com
`viewport-fit=cover` + `env(safe-area-inset-*)` pra notch), tipos de input corretos
(`email`/`number`, abrem o teclado certo), toques generosos (`.opt` mede 60-87px), e já
existia um breakpoint `@media(max-width:600px)`. Dois problemas reais encontrados e
corrigidos:

**1. Zoom indesejado no iOS ao focar input.** Os inputs herdavam a fonte do body (14px,
via `font:inherit`) — o Safari do iPhone dá zoom automático quando o campo focado tem fonte
menor que 16px. Ficou mais urgente depois do autofoco (Mecanismos 08/09): agora o zoom
dispararia assim que a tela `q7`/`email`/`name` carregasse, sem nem precisar tocar.
**Corrigido:** fonte fixada em `16px` nesses inputs. Testado ao vivo: `getComputedStyle`
confirma `16px` no campo `age`.

**2. Selo de build vazava pra fora da tela em mobile estreito.** `.refbadge` ("Groundwork
build — Trilho 1, vocabulário atualizado" no cabeçalho) não tinha truncamento nem
escondia em telas pequenas — cortava visualmente em 320px. Usuário confirmou que é um
rótulo interno de controle de versão, não deveria aparecer pro usuário final — **passou a
ficar visível só com `?debug=1`**, junto do menu "Screens". Testado ao vivo: sem
`?debug=1` o cabeçalho fica limpo (só logo); com `?debug=1`, selo e "Screens" aparecem
juntos.

**Onde entrou:** `input[type=email],input[type=text],input[type=number]` (CSS,
`font-size:16px` adicionado), `#refbadge` (HTML, ganhou `id` + `hidden` por padrão),
bloco `if(DEBUG)` (JS, `document.getElementById("refbadge").hidden=false`). Nenhuma
mudança em `Q`/`R`/`T`.

### Reauditoria mobile em 2026-10-28 (somente medição, nada alterado no `index.html`)

Cópia sem banco, `?debug=1`, 21 telas, viewports 320x568, 375x667, 375x812, 667x375 (paisagem), 1280x800; o painel de teste às vezes muda o próprio
tamanho (ex.: ao abrir o resultado), então o resultado em 320px foi medido num `iframe` de 320px.

**Funciona bem:** peso total ~190KB sem compressão (HTML 80KB, fontes 104KB com `preload` e `font-display:swap`, logo 6KB); `viewport` sem trava de zoom
e com `viewport-fit=cover`; safe-area tratada; letra a 125% e 150% sem estourar e com o botão sempre visível; nenhuma tela passa da largura em 320-412px
(exceto o resultado em 320px, abaixo); botões principais e respostas com 56px ou mais; campos de 16px (sem zoom do iOS); barra fixa mantém o botão visível
em todas as 19 telas, inclusive em paisagem.

**Achados (ordem de importância):**
1. **O botão Voltar do celular sai do quiz.** Não há `pushState`/`popstate`: `history.length` e o endereço não mudam entre telas (medido). Quem aperta
   Voltar no meio do quiz abandona a página; o progresso fica salvo, mas só reaparece como banner de retomada.
2. **A tecla Enter/Ir do teclado não faz nada** em `q7`, e-mail e nome: os campos não estão em `<form>` e não há `keydown` (testado com Enter real no e-mail).
   Quem digita tem que tocar no botão.
3. **Campos sem atributos de celular:** e-mail sem `autocomplete="email"`, `autocapitalize="none"`, `autocorrect="off"`, `spellcheck="false"`, `enterkeyhint`;
   nome sem `autocomplete="given-name"`, `autocapitalize="words"`; idade sem `inputmode="numeric"`.
4. **Estados `:hover` sem `@media(hover:hover)`** (`.opt`, `.cta`, `.back`, `.ybtn`, `.word`, `.skip`): no toque o hover costuma "grudar" e pintar de âmbar a
   resposta que aparece no mesmo lugar da pergunta seguinte. Visto só no código; confirmar num celular real.
5. **Paisagem (667x375):** a barra fixa ocupa 76px (20% da altura) e na Q4 nenhuma resposta aparece sem rolar (sem a barra aparece 1 ou 2); cabeçalho e título já
   consomem ~280px.
6. **Alvos de toque abaixo de 44px:** "Back" 33x38 (17 telas), tags 40px de altura (`rev5`, `rev8`), "Skip this" 56x38 (priming 2), "Start over" 65x38 (resultado).
7. **Resultado em 320px estoura a largura** (scrollWidth 376): dois `<code>` do cartão provisório de checkout (`PRECIFICACAO_PRODUTO_PRINC…`,
   `ESTEIRA_DE_OFERTAS_ARQUITE…`); 360, 375, 390 e 412px limpos. Some quando o checkout real entrar.
8. **Metadados:** `<html>` sem `lang`, `<title>` dentro do `<body>`, sem `meta description` nem `og:title`/`og:description` (só `og:image`); prévia de link
   (WhatsApp) cai no `<title>` "Groundwork Funnel".
9. **Polimento:** `.shell{min-height:100vh}` (no iOS a barra do Safari faz a página sempre rolar um pouco; `100dvh` resolve); sem `touch-action:manipulation`
   (zoom por toque duplo nos botões), sem `-webkit-tap-highlight-color`, sem `text-size-adjust`.

---

## Mecanismos 23/24 — Telemetria de funil (abandono por pergunta), 100% anônima

**Data:** 2026-09-29

**Contexto:** pedido veio junto com um prompt maior propondo 4 "mecanismos" (21-24). Os
itens 21 (microcopy de reatância fabricando uma funcionalidade que não existe) e 22
(embaralhamento de perguntas pra explorar recompensa variável/compulsão) foram recusados —
ver [LOG_MECANISMOS_REJEITADOS.md](LOG_MECANISMOS_REJEITADOS.md). O item 19/20 ficou em
aberto, aguardando esclarecimento sobre se existe conteúdo real por trás de uma "checagem
recorrente". Só 23/24 (telemetria) foi levado adiante — usuário confirmou explicitamente
("Vamos resolver a telemetria 23/24").

**O quê:** cada tela do `FLOW` dispara um evento anônimo (uma vez por sessão, não duplica
se a pessoa for e voltar) pra uma tabela nova e separada da `leads` — sem e-mail, nome,
respostas ou qualquer PII. Com volume, dá pra rodar uma query tipo "quantas sessões
distintas chegaram em cada tela" e ver exatamente onde as pessoas abandonam.

**Arquitetura (Supabase, mesmo padrão comprovado do Mecanismo 18.1):**
- Tabela `public.funnel_events` (`id`, `session_id` uuid aleatório gerado no navegador,
  `screen` text, `created_at`) — RLS ligado, **sem** política de SELECT/INSERT direta pro
  `anon`.
- Função `public.log_funnel_event(p_session_id, p_screen)`, `security definer`, único
  caminho de escrita — grants diretos na tabela revogados pro `anon`/`authenticated`.
- `session_id` gerado uma vez por navegador (`crypto.randomUUID()`, guardado em
  `localStorage` como `gw_tid`) — não tem ligação com e-mail/nome, nunca cruza com a tabela
  `leads` pela API.
- Evento dispara uma vez por tela por sessão (`loggedScreens`, um `Set` em memória) —
  evita contar duplicado se a pessoa for e voltar.
- **Bloqueado quando `DEBUG` está ativo** (`?debug=1`) — testes/demos do próprio
  desenvolvedor não sujam os dados reais de abandono.

**Testado ao vivo:** servidor local, sem `?debug=1`. Confirmado via
`performance.getEntriesByType('resource')` que a chamada dispara em `s0` (carregamento) e
`q1` (depois do "Tap to start"). Confirmado no Supabase (SQL Editor) que as 2 linhas
chegaram com a mesma `session_id` anônima, telas e horários corretos. Dados de teste
apagados depois (`delete from public.funnel_events`). Zero erro de console.

**Como consultar depois:** `select screen, count(distinct session_id) from
public.funnel_events group by screen order by count(distinct session_id) desc;` dá a
contagem de sessões únicas que chegaram em cada tela — a curva de abandono do funil.

**Onde entrou:** `TID`/`loggedScreens` (novas variáveis), `logFunnelEvent()` (nova
função), chamada em `render()` logo após `window.scrollTo`. Nenhuma mudança em `Q`/`R`/`T`
ou no motor de pontuação. No banco: tabela `funnel_events` e função `log_funnel_event()`
(novas).

---

## Ajustes visuais: toast no topo e agulha do dial (2026-10-22)

**Pedido do usuário** depois de testar o Mecanismo 18 ao vivo em celular (375px).

**1. Toast no topo.** O toast (Mecanismos 01 e 18) ficava no rodapé e, em telas cheias, cobria o botão
"Got it" do `r1` e o texto da última opção da `q5`. Agora é uma faixa de 61px no topo, por cima do cabeçalho
(só logo), com texto em até 2 linhas. Medido em 375px e 1280px nos 5 toasts (25%, 50%, 75%, 100% e correlação):
nenhum cobre conteúdo do quiz, só o logo. Não era risco de toque errado: o toast já tinha `pointer-events:none`.
Alternativas descartadas: ver [LOG_OPCOES_DESCARTADAS.md](LOG_OPCOES_DESCARTADAS.md).

**2. Dial de resultado.** A régua de sintonia no topo do resultado era estática. A agulha agora começa
desafinada à esquerda, "procura", avança até chegar a 2px da marca central (sem passar), pausa ~0,5s e recua para
-40px ("quase sintonizado"; era -16px, depois -28px; o usuário pediu um recuo maior duas vezes). 3,6s com atraso de 0,3s, só CSS (`@keyframes dialSettle`). Com
`prefers-reduced-motion` a agulha fica parada no centro. Detalhe: a regra global de movimento reduzido
(`*{animation:none}`) não alcança pseudo-elementos, então foi preciso acrescentar `.rgrid::before{animation:none!important}`.

**Marcas da régua (corrigidas em seguida a pedido do usuário):** antes o padrão partia da borda esquerda e a marca
grande não caía no meio da página. Agora as marcas são ancoradas no centro: uma marca grande bem no meio da página,
grandes a cada 120px e menores a cada 24px (5 divisões entre duas grandes, 4 marcas menores no meio), tudo simétrico.
A largura da régua é arredondada pra par (`round(down,100%,2px)`) pra as marcas caírem em pixel inteiro.
Medido: centro da régua = centro da página em 375px e em 1280px; 4 menores entre cada duas grandes; passos de
120px e 24px constantes.

**Luz de sintonia (ideia do usuário, 2026-10-22):** uma luz de 8px acima da marca central, vermelha (tijolo
`--static`), âmbar do logo (`--accent`, `#F2A541`) quando a agulha chega à marca e vermelha de novo quando ela recua.
Com pulso de tamanho (1,35x) e brilho, pra não depender só da cor. Começou verde (`--ok`); o usuário pediu a cor do
logo, que combina com a agulha. Contraste de brilho âmbar x vermelho apagado = 3,97:1 (o do verde era 3,89:1).
Régua de 30px -> 40px de altura (agulha com 28px) pra a luz caber; luz a `top:-1px` (subiu 3px a pedido do usuário) e 1px à direita (centro da luz = centro da agulha na pausa, medido 0px de diferença).
Em movimento reduzido tudo fica parado no estado final (agulha a -40px, luz vermelha).

**Alinhamento luz x agulha (correção, mesmo dia):** a 1ª versão (3,2s) acendia a luz com a agulha ainda a 13,6px e
se aproximando, a agulha só chegava ao ponto mais perto 0,4s depois, não parava e, quando a luz estava cheia, já
estava recuando (a 25px quando a luz apagava). Agora (3,6s): a agulha chega ao CENTRO (sobre a marca central; já foi
a 2px, a 1px, a 0 e agora 1px ALÉM do centro, a pedido do usuário), PAUSA ali por ~0,5s e só então recua pra -40px; a luz acende no
instante em que a agulha chega, segue acesa durante a pausa e começa a apagar quando o recuo começa. Medido a cada
50ms: nenhum instante com luz âmbar e agulha a mais de 10px; luz 100% âmbar durante toda a pausa; âmbar por ~0,75s.

**Somente CSS:** o SHA-256 do `<script>` continua `9c3bdbdf4d66e0eb13f9c6c33970185cc6bf5d5be2773da6ee09f9cd1b9c1a6f`
(copy e motor de pontuação intactos).

**Onde entrou:** `.hintToast`/`.hintToast.show`, `.rgrid::before`, `@keyframes dialSettle` e o bloco
`@media (prefers-reduced-motion:reduce)`.

## Toast do topo com borda âmbar (2026-10-23)

**Pedido:** o usuário achou o toast da faixa do topo "meio apagado" (fundo e texto iguais ao resto do quiz, só um fio
cinza embaixo) e sugeriu uma borda em linha na cor âmbar. Foram mostradas 5 variações (0 atual, 1 borda âmbar, 2 borda +
barra lateral + ícone de sinal, 3 fundo âmbar suave, 4 faixa âmbar cheia); o usuário escolheu a **1**.

**Aplicado:** `.hintToast` com `border-bottom:2px solid var(--accent)` (era `1px solid var(--border)`). Fundo, texto,
altura (61px), posição e tempos inalterados. Vale para todos os toasts (correlação do Mecanismo 01 e badges de 25/50/75/100%
do Mecanismo 18), porque todos usam `#hintToast`.

**Somente CSS:** SHA-256 do `<script>` continua `175b789b2dbe05e08d6b886e5a182ae5529f4fc0505808a5b563a7f5516f00f7`
(copy e motor de pontuação intactos). Verificado em 375px na tela `r1`: borda 2px `rgb(242,165,65)`, faixa de 61px.

## Pergunta de tag na `rev8`: `q8_realness` (2026-10-28)

**Pedido:** a `rev8` borrava o texto sem nenhuma ação antes do "Reveal my read" (a `rev5` tem as tags do Mecanismo 17). Copy
trazida do Coworking pelo usuário e colada como prompt de implementação.

**Copy (do usuário, verbatim):** "Picture the change you just picked." (linha 1, `--muted`, pequena) / "How real does it feel right
now?" (linha 2, Newsreader, `--fs-lg`) / tags "Not yet" · "A little" · "Quite" · "Fully" / rótulo "Optional" (pequeno, acima da
linha 1, porque a Q5 permite pular; o prompt mandava acrescentar nesse caso). Nenhum texto existente foi alterado
(só 3 linhas de lógica removidas: o `p_answers`, e o `col.innerHTML`/`wireGate` do `render1` da `rev8`).

**Comportamento:**
- Mesma tag (`.tagChip`) do Mecanismo 17, com o mesmo desfoque de 0,5s ao tocar em "Reveal my read", mesmo botão
  ("Reveal my read" -> "Continue") e "Tuning in" de 0,9s antes (e movimento reduzido sem ele).
- **Opcional**, seleção **única**: tocar em outra tag troca; tocar na marcada desmarca (campo vira ausente).
- Aparece só quando a `rev8` aparece (regra de `skipScreen("rev8")` intacta); no caso de pular, vai direto à Q9, sem tags.
- Ao abrir a tela ela sempre começa sem marcação, como a `rev5` (dado e tela andam juntos): `delete S.a.q8_realness` no início
  de `rev8()`. Menu debug (`?debug=1`): a tela continua alcançável e mostra as tags.
- Acessibilidade: `role="group"` com `aria-labelledby` na linha 2, `aria-pressed` em cada tag, teclado Tab/Enter/Espaço com o
  anel âmbar global (2px, `button:focus-visible`), medido com teclas reais.

**Dado:** valores `not_yet`, `a_little`, `quite`, `fully` em `S.a.q8_realness`, que segue no `p_answers` do lead (`answers` jsonb);
só vale se a `rev8` aparece para a pessoa (`answersForLead()` tira o campo quando `skipScreen("rev8")`). **Não entra em pontuação,
ramificação nem resultado** (`tally()` só lê as chaves de `Q`; contagens usam `QKEYS`). Telemetria de funil **não** recebe a
resposta (é só tela, anônima, e não cruza com leads).

**Diferenças em relação ao texto do pedido (decididas na implementação):**
1. Não existe `funnel-content.json` neste projeto: os textos ficam no `index.html`.
2. As tags da Q5 **não são salvas nem enviadas** (só mudam de classe) e são de seleção múltipla; para a `rev8` foi preciso
   seleção única e um jeito de guardar, então o armazenamento é novo (junto das respostas), não "o mesmo da Q5".
3. O pedido falava em quebrar em duas linhas em 390px: as 4 tags cabem em uma linha (e quebram sozinhas se faltar espaço).

**Testado (cópia sem banco e banco real):**
- 390x844: antes, tag marcada e depois de revelar conferidos; 1280px: mesmo layout centrado.
- Corridas completas com as mesmas respostas: tag "Quite", tag "Fully" e nenhuma tag deram o mesmo resultado (texto e
  vilão `internal_block`/persona `relational`); `p_answers` com `q8_realness` = `quite` / `fully` / ausente.
- Tag marcada, "Back", Q8 trocada para resposta que some com a `rev8`: nenhuma das 3 chamadas ao banco levou `q8_realness`.
- Banco real (modo debug, sem telemetria): 3 chamadas `upsert_lead` com 204; a linha `claude-teste-q8real@example.com` tinha
  `answers->>'q8_realness' = 'quite'`, `completed = true`; depois apagada (0 linhas de teste restantes).

**SHA-256 do `<script>`:** passou de `175b789b…` para `9786cdac38c1f7ea1bb6115812454c50259e20df45b9aded3f1424bbe93ec79f` (a
mudança é intencional: copy nova da `rev8` e `q8_realness`; copy/pontuação existentes intactas).

### Revisão no mesmo dia: tag obrigatória para revelar, em `rev5` e `rev8` (2026-10-28)

**Pedido do usuário** (ao ver na prática): "a pessoa consegue revelar sem antes clicar nas opções, não gostei, quero que ela
clique nas opções, para gerar o ar de compromisso/ação". Vale para as **duas** telas de desfoque: `rev5` (tags "When does it hit
hardest?") e `rev8` (tags "How real does it feel right now?").

**Aplicado:** o botão "Reveal my read" (`#unlock`) nasce `disabled` (mesmo visual de botão apagado das perguntas, `.cta[disabled]`)
e `gateByTags()` o libera quando há pelo menos uma `.tagChip.on`; desmarcar tudo apaga o botão de novo. `rev5` continua de seleção
múltipla (basta 1), `rev8` de seleção única (tocar na marcada desmarca e apaga o botão). O rótulo "Optional" da `rev8` saiu (era a
variante do pedido para o caso opcional). Textos, tempos e transição do desfoque iguais.

**Efeito no dado:** `q8_realness` agora existe sempre que a `rev8` aparece e a pessoa passa dela (antes podia faltar). As tags da
`rev5` continuam sem ser guardadas (decisão anterior de deixar como está; só agora são obrigatórias).

**Testado (375x812, cópia sem banco):** botão apagado ao abrir nas duas telas, tocar nele não revela (desfoque segue 6px); acende com
1 tag; desmarcar todas apaga; "Reveal my read" libera o texto; sem o rótulo "Optional". Corrida completa: resultado igual ao de antes
(`internal_block`/`relational`), `q8_realness` = `a_little` nas 3 chamadas.

**Pontos de atenção (não alterados):** a regra obrigatória é mais atrito, então vale olhar o abandono em `rev5`/`rev8` na telemetria
de funil (23/24) depois do deploy.

**SHA-256 do `<script>`:** `c8d6143ca27b10b9653f216cc8efc3c721a962fbc22c7ffb4807d9c746226a30` (anterior da mesma data: `9786cdac…`).

## Barra de botões fixa no rodapé quando o botão não cabe (2026-10-28)

**Origem:** a reauditoria dos Mecanismos 08/09 mostrou o botão de avançar fora da tela em várias telas (375x667 e 320x568 em quase todas;
em 375x812 na Q5 e nos reforços 2 e 3). Entre as 3 opções (barra fixa, rolar até o botão, deixar), o usuário escolheu a barra fixa, depois
de ver uma demonstração (protótipo ligado por `?proto=1` só na cópia de teste) e confirmar que vale para **todos os tamanhos**.

**Aplicado (só CSS, 7 linhas):** `.col>.nav{position:sticky;bottom:0;z-index:20}` com fundo `--ground`, sombra de esmaecimento acima, margem
negativa nas laterais (24px; 18px até 600px) e `margin-top:-10px`/`padding-top:10px` para não mover o botão nas telas curtas, mais
`padding-bottom` com `env(safe-area-inset-bottom)`. Vale para todo `.nav` que é filho direto da coluna (perguntas, reforços, `rev5`/`rev8`,
portões de e-mail e nome); o `.nav` do banner de retomada não é filho direto, então não muda. No menu debug, a pílula "Screens" subiu de
`bottom:16px` para `92px` para não ficar em cima da barra.

**Efeito:** onde o botão já cabe, nada muda (Q2 563px, Q6 589px, idênticos aos de antes em 375x667). Onde não cabe, a barra gruda na base da janela
e o botão fica visível; o preenchimento do Mecanismo 05.1 passa a ser visto (amostras: 9% a 87% em 0,9s, base do botão a 655 de 667px).

**Testado (cópia sem banco, `?debug=1`, as 19 telas com botão):** 375x667, 320x568, 375x812 e 1280x800: **19 de 19 com o botão visível, nenhuma passa da
largura**. A barra grudou em 10 telas (375x667), 16 (320x568), 4 (375x812) e 3 (1280x800: Q4, reforço 2, reforço 3). Corrida completa fora do debug em
375x667: resultado igual ao de antes, `q8_realness` enviado, tags obrigatórias funcionando.

**Não testado:** teclado aberto no celular de verdade (muda a altura da janela); as telas de e-mail e nome cabem sem rolar, então a barra não age ali.

**SHA-256 do `<script>`:** inalterado, `c8d6143ca27b10b9653f216cc8efc3c721a962fbc22c7ffb4807d9c746226a30` (mudança só de CSS).

### Correção do achado 2 da auditoria mobile: Enter/Ir do teclado (2026-10-30)

**Como estava:** apertar Enter em `q7` (idade), e-mail e nome não fazia nada (os campos não estão em `<form>` e não havia `keydown`); medido com
Enter real: a tela continuava a mesma com o botão aceso.

**Aplicado:** `enterToGo(inp)` (nova função): no `keydown` com `Enter`, se `#go` existe e não está desativado, faz `go.click()`, então reaproveita o que cada
tela já faz no clique (e-mail: `flushLead()` + `next()`; nome: `syncLead()` + `next()`; idade: `next()`). Com o botão apagado (idade vazia, e-mail incompleto, nome vazio)
o Enter não faz nada. Também `enterkeyhint="next"` na idade e no e-mail e `enterkeyhint="go"` no nome (o teclado do iPhone mostra "next"/"go" em vez de "return").

**Testado (painel 390x844 com teclas reais, cópia sem banco):** e-mail incompleto + Enter fica na tela; e-mail válido + Enter vai ao nome com o cursor no campo; nome vazio + Enter
fica; nome "Ana" + Enter vai ao resultado; idade vazia + Enter fica; idade 34 + Enter vai à Q8. Corrida completa: mesmo resultado de antes (`internal_block`/`relational`),
3 chamadas ao banco, `completed=true`.

**SHA-256 do `<script>`:** `07b154c85a3e9e60ee644e7f15d6e0b9d0864072df1db3826d69a4c3889861c9` (anterior `c8d6143c…`); mudança de lógica de teclado, copy e pontuação intactas.

### Correção do achado 3 da auditoria mobile: atributos dos campos (2026-10-30)

**Como estava:** os 3 campos só tinham `type` (e `enterkeyhint` do item 2); sem `name`, `autocomplete`, `autocapitalize`, `autocorrect`, `spellcheck` nem `inputmode`. Medido
também: um preenchimento automático que só dispara `change` (sem `input`) deixava o botão apagado.

**Aplicado:**
- e-mail: `name="email" autocomplete="email" autocapitalize="none" autocorrect="off" spellcheck="false" inputmode="email"`;
- nome: `name="given-name" autocomplete="given-name" autocapitalize="words" autocorrect="off" spellcheck="false"`;
- idade: `name="age" autocomplete="off"`. **Sem `inputmode="numeric"` de propósito:** no iOS o teclado numérico não traz a tecla de avançar, e o Enter do item 2 deixaria de funcionar na idade;
- `inp.onchange=inp.oninput` nos três campos (preenchimento automático que só avisa `change` passa a acender o botão).

**Testado (painel, cópia sem banco):** atributos conferidos nos 3 campos; `change` sem `input` acende o botão nos 3; Enter continua funcionando (e-mail -> nome -> resultado);
corrida completa com o mesmo resultado de antes (`internal_block`/`relational`), 3 chamadas ao banco, `completed=true`. O efeito do preenchimento sugerido depende do iPhone
(cartão "Meus dados" em Ajustes > Contatos). **Confirmado no iPhone em 2026-10-30:** no iPhone do usuário não havia nome/e-mail salvos (nada apareceu); no iPhone da esposa, com os dados salvos, a primeira tentativa na cópia de teste também não mostrou sugestão (provavelmente cache, segundo o usuário); no site real `https://the-check.vip` aberto no Chrome do iPhone, **a sugestão apareceu e funcionou**. Site publicado conferido: hash do `<script>` igual ao local (`50e6a5db…`) e todos os recursos desta sessão presentes (Enter, atributos, `q8_realness`, tags obrigatórias, barra fixa). Página de teste `campos.html` (6 campos) montada para isolar atributos; não foi mais necessária.

**SHA-256 do `<script>`:** `50e6a5dbb02c9fd3b66abe2c8ca4049b289abc4b7be257c54f717034df347d96` (anterior `07b154c8…`); copy e pontuação intactas.

### Correção do achado 1 da auditoria mobile: botão Voltar do celular (2026-10-30)

**Como estava:** o histórico do navegador não mudava entre as telas (`history.length` igual antes e depois de avançar 3 telas). Voltar do navegador/celular
(botão do Android, gesto da borda no iPhone) saía do quiz para a página anterior; testado: da Q3 o Voltar foi para a página de antes do quiz.

**Aplicado (script, ~33 linhas):** cada tela vira uma entrada do histórico (`histPush` dentro de `go()`, com `pushState({gw:1,i,pos,e})`) e `popstate` mostra a tela da entrada.
- A tela `load` não vira entrada: Voltar do e-mail vai à Q10, não ao carregamento (que reavançava sozinho; era um defeito antigo do botão "Back").
- O botão "Back" da tela passa a usar o mesmo histórico (`histBack`, com `prev()` de reserva), e o Voltar do navegador também desliga o avanço automático (05.1), como o botão.
- Se uma tela de revelação deixou de valer (resposta mudada), o Avançar/Voltar do navegador a pula, como `next()`/`prev()` (`skipScreen`).
- Retomada pelo aviso: "Continue" cria as entradas das telas anteriores, então Voltar vai à tela anterior (não ao início).
- "Start over" abre uma nova rodada (`EPOCH`): entradas antigas não são mostradas e o Voltar sai do quiz.
- Do resultado, Voltar mostra a tela do nome (preenchida); avançar de novo mostra o resultado (nova chamada ao banco por e-mail, sem linha duplicada). Na tela de priming, que não tem botão "Back", o Voltar do navegador agora funciona.
- Primeira entrada: `replaceState` na carga. Recarregar a página no meio recomeça em `s0` (com o aviso de retomada se houver progresso).

**Testado (painel 390x844, cópia sem banco, Voltar/Avançar reais do navegador):** da Q3 o Voltar volta à Q2 com a resposta marcada (histórico 12 -> 15 ao avançar 3 telas; botão "Back" da tela
não cria entrada); Q2 <- Q1 <- s0 e de volta pelo Avançar; percurso inteiro de 20 entradas e volta do resultado por name <- email <- q10 <- r3 <- prime <- q9 <- rev8 <- q8 <- q7 <- r2 <- q6
<- rev5 <- q5 <- r1 <- q4 <- q3 <- q2 <- q1 <- s0 sem erros; resultado -> nome preenchido -> resultado de novo; "Start over" + Voltar sai do quiz; retomada: Continue em Q6 e volta por rev5 <- q5 <- r1 <- ... <- s0;
avanço automático desligado depois do Voltar; revelação velha pulada (rev5 -> Q6). Zero erros de console.

**Não testado (precisa do iPhone):** o gesto de arrastar da borda esquerda e o botão de voltar do Safari/Chrome do iOS (testados no iPhone na conversa).

**SHA-256 do `<script>`:** `c015e473296cd10cce908eeaeb64c2e36b83a31ae64deaf3ab06afc1322b2f26` (anterior `50e6a5db…`); copy e pontuação intactas.

### Correção: respostas pré-marcadas ao recomeçar pela tela inicial (2026-10-30)

**Como estava (achado do usuário no iPhone, reproduzido no painel):** com o Voltar do navegador (item 1 da auditoria mobile) dá para chegar à tela inicial; as respostas ficam guardadas de propósito
ao voltar, então "Tap to start" abria a Q1 e a Q2 com a resposta antiga marcada (Q1 `..X..`, Q2 `X..`). Antes do item 1 isso não aparecia (a tela inicial não tem botão "Back").

**Aplicado:** `resetRun()` (nova função, as mesmas atribuições que o "Start over" já fazia: `S.a`, nome, e-mail, idade, `priming`, `hintShown`, progresso salvo, `shownBadges`), chamada em "Tap to start" e no "Start over".
Voltar e **avançar** com o navegador, sem tocar em "Tap to start", mantém as respostas.

**Testado (painel):** início limpo abre a Q1 sem marcação; responder Q1 e Q2, voltar até a tela inicial e avançar com o navegador mantém a Q1 marcada; tocar em "Tap to start" abre a Q1 sem marcação (botão desativado);
"Start over" + "Tap to start" abre a Q1 sem marcação; zero erros de console.

**SHA-256 do `<script>`:** `e49da9027bd35da768da7cb778930aee994d50810292dbb67c78f49d1105d61c` (anterior `c015e473…`); copy e pontuação intactas.

### Correção do achado 4 da auditoria mobile: hover grudado no toque (2026-10-30)

**Como estava (achado do usuário no iPhone, antes de eu ter proposto a correção):** "começando do zero, apertei o Tap to start e a Q1, 'Ending the feeling that money never lasts', já está pré-selecionada;
na Q3, Q4 e Q8 também". Não era resposta marcada: era o `:hover` grudado. No iPhone o último toque deixa o `:hover` no ponto do dedo e a resposta que aparece ali ganha a borda âmbar (`.opt:hover`),
da mesma cor da borda de uma resposta marcada. Q1 (após "Tap to start"), Q3, Q4 e Q8 são as telas que abrem logo depois de um toque no botão, com uma resposta debaixo do dedo.

**Reproduzido no painel (modo celular, `hover:none`) com clique real de mouse em "Tap to start":** a Q1 abriu com a 4ª resposta com borda `rgb(242,165,65)` e as cinco com `aria-checked` falso (botão "Continue" apagado).

**Aplicado (só CSS):** as 8 regras `:hover` (`.opt`, `.back`, `.cta`, `.cta.ghost`, `.word`, `.skip`, `.ybtn`, `.jump button`) ficam dentro de `@media(hover:hover)`, então só valem em aparelho com mouse.
No computador o efeito continua (`hover:hover` e `pointer:fine` verdadeiros).

**Testado:** mesmo clique, mesma posição, na versão corrigida: a 4ª resposta continua sob o ponteiro mas as cinco bordas ficam iguais (`rgba(237,230,218,.12)`); nenhuma resposta marcada de verdade.

**SHA-256 do `<script>`:** inalterado, `e49da902…` (mudança só de CSS).

### Cabeçalho fixo e compacto, toast ajustado (2026-10-31)

**Origem:** o usuário notou que o toast ficava fixo no topo ao rolar, mas a logo "Groundwork" do cabeçalho rolava e sumia (e já tinha sugerido fixar o cabeçalho, como a barra do botão).

**Como estava:** `.topbar` comum (60px, `position:static`); tela comprida (Reforço 3) rolada 300px deixava o cabeçalho a -300px da janela. Toast fixo de 61px.

**Aplicado (só CSS):** `.topbar{position:sticky;top:0;z-index:21;padding:10px 24px}` (44px fora do debug; 50px no debug por causa da etiqueta de versão), `@media(max-height:560px){.topbar{position:static}}`
(paisagem e celulares baixos: não gruda), toast `height:45px` (era 61px; `z-index:22` por cima do cabeçalho). A barra de progresso ("Question X of 10") continua rolando com a página.

**Medido no painel:** cabeçalho colado no topo depois de rolar 300px (390x700); toast de 45px cobre o cabeçalho de 44px por inteiro; texto de todos os toasts cabe: 390px e 320px, quatro mensagens em 1 linha (17px) e a de
correlação em 2 linhas (36px, cabe nos 43px úteis); paisagem 667x375: `position:static`; 320x568: sticky, sem rolagem horizontal.

**Não confirmado no iPhone:** o usuário não conseguiu ver a demonstração no aparelho e pediu para commitar mesmo assim, desfazendo se algo estiver estranho. Para desfazer: `git revert` deste commit.

**SHA-256 do `<script>`:** inalterado, `e49da902…` (mudança só de CSS).

### Correção do achado 5 da auditoria mobile: modo paisagem (2026-10-31)

**Origem:** o usuário testou no iPhone: no retrato o cabeçalho fixo funcionou, "deitei o celular no modo paisagem e não foi".

**Como estava (844x390, iPhone deitado, Q4):** cabeçalho de 50px que rolava e sumia (`position:static` abaixo de 560px de altura), barra do botão de 76px, respostas em uma coluna: a 1ª resposta começava em 289px e a barra em 314px,
ou seja, **0 de 6 respostas visíveis sem rolar**; documento de 871px para uma janela de 390px.

**Aplicado (só CSS):** `@media (orientation:landscape) and (max-height:500px)` no fim do CSS (vence o `@media(max-width:600px)`): cabeçalho mais fino (6px de padding, logo de 20px, 33px fora do debug) e **continua fixo**; menos espaço no topo e na barra de progresso;
título `--fs-xl`; **respostas em 2 colunas** (`.opts` em grade, a última ímpar ocupa a linha inteira); `.opt` com 9px/12px de padding; barra do botão compacta (58px); toast de 36px (cobre o cabeçalho de 33px). A regra de não grudar o cabeçalho
passou a valer só para celular baixo em **retrato** (`max-height:560px` e `orientation:portrait`).

**Medido (cópia sem banco, `?debug=1`):** 844x390: Q1 5/5, Q2 3/3, Q3 5/5, Q4 6/6, Q6 3/3, Q8 4/4, Q9 3/3, Q10 4/4 respostas visíveis sem rolar (documento 390 de 390); Q5 4/5 (+44px, textos mais longos); menor resposta 46px.
As 19 telas com botão: botão visível e nenhuma passa da largura em 844x390, 667x375, 932x430 e 568x320; telas que ainda rolam: leitura longa (priming, reforços), Q5 e as revelações; em 667x375 e 568x320 algumas perguntas rolam de +8 a +119px.
Toast em paisagem: 36px cobre o cabeçalho de 33px, mensagem mais longa em 1 linha. Retrato 390x844 inalterado (cabeçalho 44px, respostas em uma coluna, 60px).

**SHA-256 do `<script>`:** inalterado, `e49da902…` (mudança só de CSS).

### Correção do achado 6 da auditoria mobile: alvos de toque de 44px (2026-10-31)

**Como estava (390x844, medido nas 21 telas e no aviso de retomada):** "Back" 33x38 (16 telas), tags de `rev5` e `rev8` 40px de altura (larguras 65 a 126px), "Skip this" 56x38 (priming 2), "Start over" 65x38 (resultado), "Clear it and restart" 123x38 (aviso de retomada). Respostas (60px ou mais) e botões principais (54px) já passavam.

**Aplicado (só CSS, 3 regras):** `.back` e `.skip` com `min-height:44px`, `padding:0 12px` e `margin:0 -12px` (o padding lateral é compensado pela margem negativa, então o texto fica onde estava); `.tagChip` com `min-height:44px` (a tag fica 4px mais alta).

**Medido depois (390x844):** nenhum elemento tocável abaixo de 44px em nenhuma tela: "Back" 57x44, "Skip this" 80x44, "Start over" 89x44, "Clear it and restart" 147x44, tags 44px de altura (continuam em 2 linhas). O texto do "Back" e do "Skip this" continua começando em x=18px (igual a antes);
barra do botão 76px e botão "Continue" 54px (iguais). 844x390 (paisagem): Q1, Q2, Q3, Q4, Q6, Q8, Q9 e Q10 inteiras sem rolar (documento 390 de 390), Q5 +37px, barra 56px, 19 de 19 telas com o botão visível.

**SHA-256 do `<script>`:** inalterado, `e49da902…` (mudança só de CSS).

### Auditoria e correção das respostas em paisagem (2026-10-31)

**Origem:** o usuário achou as respostas "meio bagunçadas" no modo paisagem (versão do commit 38f8369).

**Achados (844x390, medidos e vistos na tela):**
1. **A última linha de respostas encostava na barra do botão** (folga 0) e o esmaecimento da barra (`box-shadow` de 14px) apagava a borda de baixo das respostas, que pareciam cortadas.
2. **A resposta ímpar ocupava a linha inteira** (640px contra 317px das outras): Q1, Q2, Q3, Q5, Q6, Q9, quebrava a regularidade da grade.
3. **A coluna de conteúdo limitada a 640px** numa tela de 844px fazia respostas curtas quebrarem em 2 linhas sem necessidade (linhas de 46 e de 73px misturadas).
4. **Q5:** a última resposta ficava quase toda escondida embaixo da barra (só uma tira aparecia).
5. Achado extra da varredura: o "Continue" da paisagem ficou com 42px de altura (os 8px de padding do modo compacto), abaixo dos 44px do item 6.

**Aplicado (só CSS, dentro do `@media (orientation:landscape) and (max-height:500px)`):** `.col:has(.opts){max-width:800px}` (perguntas usam a largura da tela deitada); a resposta ímpar volta a ocupar uma coluna só (regra do `grid-column:1/-1` removida);
`.opts` com `margin-bottom:10px` e `.col>.nav{margin-top:0}` (10px de folga até a barra); filete `box-shadow:0 -1px 0 var(--border)` no lugar do esmaecimento; `.stage{padding-bottom:0}`; `.cta{min-height:44px}`.

**Medido depois:** 844x390: respostas de mesma largura (395px), folga de 10px, nenhuma sobreposição; Q1, Q2, Q3, Q4, Q6, Q8, Q9 e Q10 sem rolar (documento 390 de 390); só a Q5 rola (+65px, textos longos). 932x430: igual, só a Q5 rola.
667x375: colunas de 307px, Q1 (+35px) e Q5 (+80px) rolam. 19 de 19 telas com botão visível, nenhuma passa da largura e nenhum tocável abaixo de 44px em 932x430, 844x390, 667x375 e 568x320. Retrato 390x844 inalterado (respostas em 1 coluna, 60px, barra 76px, cabeçalho 44px).

**Limites conhecidos:** Q5 (5 respostas de 2 linhas cada) não cabe sem rolar em nenhuma paisagem de celular; em 667x375 e 568x320 algumas perguntas rolam um pouco.

**SHA-256 do `<script>`:** inalterado, `e49da902…` (mudança só de CSS).

### Cabeçalho cortado em paisagem: margem do notch e cabeçalho mais baixo (2026-10-31)

**Origem:** o usuário viu, no iPhone deitado, o cabeçalho com a logo "Groundwork" um pouco cortado e pediu para descê-lo um pouco.

**Causas:** (1) a página usa `viewport-fit=cover` (conteúdo até embaixo do notch/ilha), mas a margem de segurança só tratava topo e base (`:root{padding-top/bottom:env(...)}`), **não as laterais**: com o iPhone deitado o notch cobre uns 47-59px de um lado e a logo,
a 24px da borda, ficava embaixo dele (e as respostas e o botão "Back" também); (2) a logo ficava a 6px do topo na paisagem. Não reproduzível no painel (sem notch); conferido por simulação.

**Aplicado (só CSS):** `:root` ganha `padding-left/right:env(safe-area-inset-left/right,0px)`; em paisagem o cabeçalho passa a `padding:10px 24px 8px` (39px; a logo a 10px do topo, antes 6px), `.stage` com 4px no topo e `.track` com margem de baixo 8px
(compensam os 6px a mais; perguntas continuam cabendo), toast de 40px (cobre o cabeçalho de 39px).

**Medido:** 844x390: logo a 10px do topo, 9px abaixo; Q1, Q2, Q3, Q4, Q6, Q8, Q9 e Q10 sem rolar (documento 390 de 390), Q5 +65px como antes. Notch simulado com 47px de cada lado (padding inline no `:root`): logo, respostas e "Back" passam de x=24 para x=71,
respostas entre 71 e 773px, sem rolagem lateral. 844x390, 667x375 e 568x320: cabeçalho fixo de 39px, 19 de 19 botões visíveis, nenhuma tela passa da largura, nenhum tocável abaixo de 44px. Retrato 390x844: cabeçalho 44px, 19 de 19 botões, inalterado.

**Não confirmado no iPhone** (o efeito do notch só existe no aparelho; a margem vale `0` onde não há notch).

**SHA-256 do `<script>`:** inalterado, `e49da902…` (mudança só de CSS).


### Cabeçalho coerente + toast de correlação mais longo (2026-11-01)

**Origem:** o usuário refez as passadas pelos toasts no celular e viu: (1) o toast "Something's coming through…" sumia antes de dar para ler; (2) o canto superior esquerdo mostrava o nome da técnica ("Priming", "Reinforcement"); (3) o canto superior direito alternava entre "Your experience / What would help / Getting started" e "Your result" no meio do quiz.

**Causas (conferidas na versão publicada, com registro de tempo):** (1) o toast durava 2,6s (medido 2602ms) e aparece 0,9s depois de uma tela de reforço com texto longo; (3) `head()` só lia a seção das telas de pergunta; r1, rev5, r2, rev8, prime, r3 e a Q7 (que não tem seção) caíam no texto padrão "Your result".

**Aplicado (muda o `<script>`):**
- Toast de correlação: 2,6s → 4,5s. Os 4 toasts de progresso continuam em 2,6s.
- Canto direito: telas que não são pergunta herdam a seção da vizinha (`SEC_OF_SCREEN`): r1 → Your experience; rev5 e r2 → What would help; Q7, rev8, prime, r3 → Getting started. Só carregamento, e-mail, nome e resultado dizem "Your result".
- Canto esquerdo: reforços, reveals e a tela de preparo passam a mostrar "N of 10 answered" (`progressLabel()`), sem nomear a técnica. "Question N of 10" e "Almost there" ficam como estavam.

**Medido (cópia local, 375x812, passada 1 inteira):** r1 "4 of 10 answered | Your experience"; Q5/Q6 "What would help"; r2 "6 of 10 answered | What would help"; Q7 a Q10, prime e r3 "Getting started"; toast de correlação visível 4,5s (6643ms a 11145ms).

**Não confirmado no iPhone.** Desfazer: `git revert` do commit.

**SHA-256 do `<script>`:** mudou de `e49da902…` para `55772513…` (rótulos do cabeçalho e duração de um toast; texto de copy, pontuação e ramificação intactos).

### Mais ar entre cabeçalho, barra de progresso e textos, em paisagem (2026-11-01)

**Origem:** o usuário notou que, logo abaixo do cabeçalho (logo + "Groundwork"), o "Question N of 10", a barra de progresso e os textos antes das respostas (frase em âmbar da Q4/Q5, título, ajuda) ficaram colados e poluídos. Era efeito do modo paisagem compacto, que apertou esses espaços para as respostas caberem sem rolar.

**Aplicado (só CSS), em paisagem com altura de 380 a 500px:** espaço do cabeçalho até "Question N" 4→10px, "Question N" até a barra 4→7px, barra até o título 8→14px, frase âmbar até o título 2→4px, título até a ajuda/respostas 4→6px (cerca de 19px a mais no total).

**Medido (844x390, com a etiqueta de depuração, que deixa o cabeçalho 9px mais alto que no uso real):** Q1, Q2, Q3, Q4, Q6, Q7, Q8 e Q9 sem rolar (0px); Q5 continua rolando, como antes. Em 667x375 (iPhone SE/mini) o espaço maior empurrava as respostas (Q1 de 43 para 60px de rolagem, Q3 de 12 para 29, Q4 de 14 para 33), então nessa altura ficou como estava (43/0/12/14, idêntico ao anterior). Retrato não mudou.

**Opção descartada:** aplicar o espaço maior em todas as alturas de paisagem (faz rolar mais nas telas baixas).

**Não confirmado no iPhone.** Desfazer: `git revert` do commit.

**SHA-256 do `<script>`:** inalterado, `55772513…` (só CSS).

### Auditoria mobile, item 9 (acabamento) + teste em tamanhos Android (2026-11-01)

**Origem:** o usuário perguntou se os ajustes valem para Android; combinado testar os tamanhos Android no painel e fechar o item 9 da auditoria.

**Aplicado (só CSS):**
- `.shell{min-height:100dvh}` com `100vh` de reserva: acompanha a barra de endereço do celular que encolhe e cresce (no iPhone o `100vh` conta a tela com a barra escondida).
- Botões com `touch-action:manipulation` (sem atraso nem zoom de toque duplo) e `-webkit-tap-highlight-color:transparent` (sem o clarão cinza do toque).
- `text-size-adjust:100%` em `html`: celular deitado não aumenta o texto por conta própria.

**Testado (painel Chromium, sem banco, passada inteira Q1 a e-mail, sem usar a etiqueta de depuração):**
- 360x740 e 412x915 em pé: nenhuma tela passa da largura, nenhum botão ou campo abaixo de 44px, botão "Continue" sempre dentro da tela; 412x915 sem rolagem em quase todas as perguntas.
- 800x360 deitado (Android, tela cheia): Q2 a Q4 e Q6 a Q10 sem rolar; Q1 rola 50px e Q5 95px, com a barra do botão fixa.
- 800x300 deitado (Android, com a barra do Chrome visível): sem estouro de largura, tocáveis ≥ 44px, botão sempre visível; Q1 rola 110px, Q3 52, Q4 54, Q8 31, Q10 5 (altura limitada; o conteúdo continua alcançável rolando).

**Limites:** o painel não simula a barra de endereço que muda de tamanho, o teclado do Android encolhendo a tela, nem o preenchimento automático do Google; isso só se vê num Android de verdade (telas de idade, e-mail e nome).

**Não confirmado em aparelho.** Desfazer: `git revert` do commit.

**SHA-256 do `<script>`:** inalterado, `55772513…` (só CSS).

### Auditoria mobile, item 8: metadados da página (2026-11-01)

**Origem:** o item 8 da auditoria apontou idioma não declarado, `<title>` dentro do `<body>`, falta de descrição e de título para compartilhamento.

**Aplicado:** `<html lang="en">` (a página é em inglês; ajuda leitor de tela, correção ortográfica do teclado e a detecção de idioma do navegador); `<title>` movido para dentro do `<head>` (texto igual, "Groundwork Funnel"); `<meta charset="utf-8">` (antes `utf8`, que funciona mas não é o nome padrão); tags de compartilhamento que não dependem de copy: `og:type=website`, `og:site_name=Groundwork`, `og:url=https://the-check.vip/`. A imagem de compartilhamento (`og:image`, 1200x630) já existia e responde 200 no site.

**Verificado:** estrutura lida por um analisador de HTML (lang `en`, título dentro do `head`); imagem de compartilhamento responde `200 image/png`.

**Pendente (decisão do usuário, é texto novo):** título final da página, `meta description`, `og:title`, `og:description` e `twitter:title/description`. O título atual, "Groundwork Funnel", é nome interno (aparece na aba e no compartilhamento) e por isso `og:title`/`og:description` foram deixados de fora até haver texto aprovado.

**Observação:** sem `lang`, o Chrome para quem tem o navegador em português pode oferecer ou aplicar tradução automática da página, o que altera a copy que a pessoa lê. Com `lang="en"` a detecção fica correta, mas a tradução ainda pode ser oferecida; `<meta name="google" content="notranslate">` desliga isso (não aplicado, decisão do usuário).

**SHA-256 do `<script>`:** inalterado, `55772513…` (só o `<head>`).

### Espaço sob o cabeçalho em paisagem: corte de altura baixado de 380 para 320px (2026-11-01)

**Origem:** o usuário testou no iPhone deitado, depois do push do `b190bc1`, e disse que o espaço entre cabeçalho, "Question N of 10", barra de progresso e textos ainda estava muito próximo.

**Causa:** o espaço maior só valia para paisagem com altura de 380px ou mais. O iPhone deitado, com a barra do Safari/Chrome visível, tem altura útil em torno de 340px, então ele continuou na regra apertada. O erro foi meu: medi em 844x390 (tela cheia) e esqueci que a altura real de uso é menor.

**Aplicado (só CSS):** o mesmo espaço maior (cabeçalho→"Question" 10px, "Question"→barra 7, barra→título 14, frase âmbar→título 4, título→respostas 6) passa a valer de 320 a 500px de altura.

**Medido em 844x340 (rolagem além da tela, com a barra do botão fixa):** antes (regra apertada) Q1 17px, Q3 12, Q4 14; agora Q1 34, Q3 29, Q4 33, Q8 8; Q2, Q6, Q9, Q10 sem rolar; Q5 já rolava (134). Ou seja, ~17-19px a mais de rolagem nas perguntas de 5 respostas e nas de 6 (a terceira fileira de respostas aparece cortada até rolar).

**Opção ainda aberta (decisão do usuário):** ganhar o espaço de volta tirando a linha "Question N of 10 / seção" em paisagem (menos poluição, mas some a numeração), ou deixar como está e aceitar a rolagem de ~30px.

**Não confirmado no iPhone.** Desfazer: `git revert` do commit.

**SHA-256 do `<script>`:** inalterado, `55772513…` (só CSS).

### Título, descrição e textos de compartilhamento aprovados (2026-11-01)

**Origem:** o Coworking devolveu o pacote de textos aprovado pelo usuário (prompt `PROMPT_METADADOS_TITULO_DESCRICAO.md`).

**Aplicado (só o `<head>` estático; nenhum script, layout ou imagem):**
- `<title>`: `Get a read on what may be in the way | Groundwork` (49 caracteres; antes "Groundwork Funnel").
- `meta description`: `A short read on what may be standing between you and what you want. Ten questions, then one result with a name.` (111).
- `og:title` e `twitter:title`: `What may be in the way? Get a read.` (35).
- `og:description` e `twitter:description`: `Ten short questions. One read, with a name.` (43).
- `og:site_name` = `Groundwork`; `og:image:alt` = `Groundwork`; `<link rel="canonical" href="https://the-check.vip/">`; `og:url` igual; `og:type` = `website`; `<html lang="en">`. `og:image`, tamanho e `twitter:card` ficaram como estavam.

**Desvio do pedido original:** o projeto não tem `funnel-content.json` nem etapa de build (é um `index.html` único), então não houve bloco `seo` num JSON nem geração do cabeçalho. A fonte única é o próprio `<head>` do `index.html`, que é o que o servidor entrega no primeiro pedido (sem depender de JavaScript).

**Verificado:** nenhum script altera `document.title`; o título da aba ficou o aprovado ao carregar e depois de avançar da tela inicial até a Q3 (cópia local). Nenhum dos textos contém clear, fix, solve, cure, heal, diagnose, therapy, lock, noise, pattern, free, funnel nem "!". A palavra "Funnel" saiu do título; sobrou só em nomes internos do código (`logFunnelEvent` e a função de banco `log_funnel_event`), que não aparecem para o público e não foram alterados.

**SHA-256 do `<script>`:** inalterado, `55772513…`.

### Tradução automática do navegador desligada (2026-11-01)

**Origem:** o usuário aprovou desligar a oferta de tradução automática, que alterava a copy lida por quem usa o navegador em português.

**Aplicado (só o `<head>`):** `<html lang="en" translate="no">` (padrão HTML, respeitado por Chrome e Safari) e `<meta name="google" content="notranslate">` (reforço para o Chrome).

**Efeito esperado:** o navegador deixa de oferecer ou aplicar a tradução sozinho. Quem quiser traduzir para ler ainda pode usar uma ferramenta externa; não há como o quiz distinguir um leitor que precisaria da tradução. Atenção na revisão da copy: o usuário, ao ler em português, deve conferir sempre o texto em inglês original.

**Não confirmado em aparelho.** Desfazer: `git revert` do commit. **SHA-256 do `<script>`:** inalterado, `55772513…`.


## Oferta entre os "Sound right?" e o cartão de checkout (2026-11-02)

**O quê:** seção nova com o texto do usuário (ponte, A "What's inside", botão 1, B, C, D, E, botão 2, F, botão 3, P.S.), no tom e nos
componentes da identidade C. **Aparece só depois do terceiro "Sound right?" tocado** (opção B). Antes disso não existe nada no DOM.
Entra logo antes do cartão "Checkout — not built here", que não foi alterado.

**Como:**
- Texto no objeto `OFFER` do script (mesmas chaves previstas para `results._shared.offer`, mais `enabled`, `forbidden`, `proof_slot`).
  Tokens `{{Name}}`, `{{display_name}}` (= nome do padrão), `{{MECHANISM}}`, `{{TRACK_NAME}}`, `{{PRICE}}` (= `T.PRICE`, saída idêntica a "CAD$57.99").
- `offerHTML(vk)` monta a seção, `bindOffer(vk)` a revela e liga os eventos; uma única linha nova no fim de `renderResult` (`bindOffer(vk);`).
  O gatilho dos 3 toques é um `addEventListener` à parte: o contador da barra 0/3 não foi tocado.
- CSS novo só com classes `of-*`; sem animação; sem rolagem horizontal (testado em 320px).
- Botões: 3 cópias do mesmo botão (posições 1, 2, 3), todas para o checkout **da variante da pessoa**. **Link provisório:** campo vazio por
  variante (`OFFER.checkout`); vazio = o botão rola até o cartão "Checkout — not built here"; preenchido = abre o link.
- Eventos (função `log_funnel_event` existente, 1 vez por sessão e nome): `offer_view_<v>` (quando o topo da oferta aparece na tela),
  `offer_cta_<1|2|3>_<v>` e `offer_scroll_<B|D|E>_<v>`; `<v>` = `cutoff`, `overload` ou `origin`.
- `?debug=1`: 3 entradas novas no menu ("Offer · Cutoff/Overload/Origin"); preenchem respostas, vão ao resultado, tocam os 3 botões e rolam até a oferta.
  No debug nenhum evento é enviado.

**Decisões do usuário nesta rodada:** oferta só após os 3 toques (B; A fica nos pendentes); garantia na versão 1, texto dele (versão 2 em stand-by);
sem links de rodapé nem qualquer saída do quiz (bloco G do pedido, refund/privacy/terms/support, não foi feito).

**Diferenças em relação ao pedido (decididas na implementação):**
1. Não existe `funnel-content.json` neste projeto (já registrado): o texto fica no `index.html`, em `OFFER`.
2. Não existem as telas `close_3yes` e `checkout`: o resultado é uma tela só; a oferta é uma seção dentro dela.
3. Apóstrofos e aspas do texto viraram os tipográficos (’ “ ”), como no resto da página. Palavras idênticas.
4. Uma mudança em código existente: `keepalive:true` na chamada de `logFunnelEvent`, para o evento do botão não se perder se a página mudar logo depois do clique.
5. Botão fixo no mobile: **não feito** ("na dúvida, não faça"; o topo já é fixo).
6. Botão "Not today. Email me my read.": existe, `email_link.enabled:false` (o projeto não envia e-mail).
7. Bloco "A community section and a feed inside the app": só a chave `community.enabled:false`; não renderiza. A página gwork.vip diz que Community e Feed estão incluídos.
8. `proof_slot` vazio: não renderiza; nada de depoimento.

**Rede de segurança (cópia de teste sem banco, as 21 telas × 3 variantes, respostas fixas):** antes e depois, **0 telas diferentes**, o HTML do
resultado com a oferta removida é **idêntico** ao de antes, e as chamadas de rede são as mesmas (21 eventos de tela + 1 envio do lead por corrida,
mesmas cargas depois de normalizar os UUIDs). Só muda o que vem depois dos 3 toques. Palavras proibidas: nenhuma nas 3 variantes; sem `{{` nem `undefined`.
**Testado:** nada antes do 3º toque, aparece no 3º; oferta imediatamente antes do cartão; 3 botões; botão com campo vazio rola até o cartão; eventos com o nome
certo; 320px sem rolagem horizontal; as 3 entradas do debug; capturas 390 e 1280 nas 3 variantes.
**Não testado:** envio real dos eventos novos ao Supabase (ver pendentes); botão com link real (não existe ainda); aparelho real.

**Script SHA-256:** `216a6ce466e9fe309f69f0457bba08aab20dac5ad67e1fb7141944cbd7e99cde` (antes `55772513…`). Q, R, T, pontuação e as 21 telas não foram alteradas.

## Aviso de 100%: "diagnosis" sai (2026-11-03)

**O quê.** O quarto aviso de progresso (aos 100% das respostas, logo antes da tela do e-mail) passou de
"Signal read — diagnosis complete." para **"Signal coming through — 100% read."** (34 caracteres). Texto aprovado no chat de copy.
Os avisos de 25, 50 e 75% ficaram como estavam.

**Como.** Uma linha em `index.html`, no array `BADGES` (`{pct:100, key:"signal_read", toast:…}`). `git diff`: 1 inserção, 1 remoção.
Gatilhos, duração (2,6 s), posição, estilo e ordem das telas não foram tocados.

**Diferença em relação ao pedido.** O pedido falava em trocar o texto no `funnel-content.json`; esse arquivo não existe neste projeto
(o texto vive no script de `index.html`, como todo o resto). Mudei no lugar onde o texto realmente está.

**Busca por "diagnos" no projeto (nada além do aviso foi alterado):**
- `index.html:509`: citação de uma pessoa real nos dados do quiz ("some have gotten some grim diagnosis"). É fala de terceiros, não copy do funil; não mexi.
- `index.html:540`: a própria lista de palavras proibidas da oferta (`OFFER.forbidden`). Precisa conter a palavra.
- `index.html:793`: o aviso de 100% (trocado).
- Logs e arquivos `PROMPT_*.md`: citam a palavra só como proibida ou como o texto antigo.

**Rede de segurança (cópia local com `?debug=1`, passada completa do quiz, antes e depois):** os 4 avisos aparecem na mesma ordem e nos mesmos
momentos (diferença de até 120 ms, ruído da minha automação). A única diferença é o texto do quarto. Altura do aviso: 45 px, igual aos outros três.

**Largura 320 px.** O texto novo fica em uma linha só e cabe dentro da tela (245 px de texto; os outros três têm entre 151 e 210 px).
Não usei a reserva "Signal picked up — 100% read." (29 caracteres), porque não foi necessária.

**Hash do script (SHA-256 do maior `<script>`):** `b5813a825faf1b501b597d8ab849dec5d37ba16eda0ac76af452eac7973a4640`
(anterior: `216a6ce466e9fe309f69f0457bba08aab20dac5ad67e1fb7141944cbd7e99cde`).

## Garantia da oferta: texto novo com o suporte dentro do app (2026-11-03)

**O quê.** Só o texto do bloco E (garantia) mudou:
- Antes: "Run the first days. If you decide Groundwork isn’t for you, write to support within 14 days of your order and you’ll be refunded."
- Agora: "Run the first days. If it isn’t for you, you have 14 days from your order to ask for a refund, and support is inside the app."

O título ("14 days. If it isn’t for you, you get your money back."), as microcopys dos botões, o P.S. e os outros blocos não foram tocados.

**Como.** Uma linha em `index.html`, no objeto `OFFER.guarantee.text`. `git diff`: 1 inserção, 1 remoção. Apóstrofo tipográfico (’), como no resto da página.

**Diferença em relação ao pedido.** O pedido falava em `funnel-content.json` (`results._shared.offer`); esse arquivo não existe neste projeto, o texto vive no script de `index.html`.

**Regras conferidas.** O texto novo não tem link, e-mail, nome de página nem "contact", e não acrescenta horário, tempo de resposta, canal nem prazo de reembolso. Nenhuma palavra da lista proibida.
Não existe regra, componente nem teste que compare o texto da garantia com a página de reembolso; mesmo assim, há uma diferença de conteúdo entre as duas (ver LOG_MECANISMOS_PENDENTES.md).

**Rede de segurança (cópia local com `?debug=1`, 3 variantes, antes e depois):** o HTML da seção de oferta, com a frase trocada, é idêntico nas três (Cutoff, Overload, Origin).
A única diferença é a frase da garantia. Capturas conferidas a 320 px nas três variantes e em desktop (Cutoff).

**Hash do script (SHA-256 do maior `<script>`):** `523ebea508ebdb28c3db22841095ac5384178e5dfa280a3ba4a8dce5bbb1234e` (anterior: `b5813a825faf1b501b597d8ab849dec5d37ba16eda0ac76af452eac7973a4640`).

## Oferta, bloco A "What's inside": "video" sai, entra "briefing"; total desligado (2026-11-03)

**O quê (igual nas 3 variantes):**
- **Bloco A:** o título e o subtítulo ficaram iguais. Logo depois do subtítulo entraram dois parágrafos novos (entrega no app, os dois briefings de início).
  As três operações e a lista "Also inside" foram reescritas com "briefing" no lugar de "video", 5 minutos para a operação 1, cerca de 3 minutos para a 2,
  e "Six guided audios carry the 42 sessions" na 3. Os áudios bônus passaram a "companion audios".
- **Linha de total:** saiu da tela. Fica guardada como `OFFER.inside.also.total = {enabled:false, text:"Total: 15 briefings, 8 audios."}`. Só o usuário liga,
  depois de confirmar que as 15 páginas e os 8 áudios estarão no app no dia do primeiro comprador.
- **Bloco C:** duas respostas trocadas ("There’s a briefing for exactly that day…" e "About five minutes, once. About three more, once. Then ninety seconds, twice a day.").
- **P.S.:** "The first one takes about three minutes." passou a "…about five minutes.".

**Como.** Texto no objeto `OFFER` do script. Duas mudanças pequenas em `offerHTML()`, necessárias para o pedido: os parágrafos novos (`inside.intro`)
são renderizados depois do subtítulo, e a linha de total só aparece se `total.enabled` for `true`. Aspas e apóstrofos tipográficos (’), como no resto da página
(o texto do pedido veio com apóstrofos retos).

**Diferença em relação ao pedido.** O pedido falava em `funnel-content.json` (`results._shared.offer`); esse arquivo não existe neste projeto.

**Busca por "video", "watch" e "PDF" no objeto `OFFER`:** nada encontrado. Nenhuma palavra proibida (incluindo "interactive") nos textos novos.

**Rede de segurança (cópia local com `?debug=1`, 3 variantes, antes e depois):** os blocos B, D, E e F, os três botões com as microcopys, a ponte,
o título e o subtítulo do bloco A são idênticos. As únicas diferenças são as pedidas: o miolo do bloco A, a linha de total, as duas respostas do bloco C e a frase do P.S.

**Hash do script (SHA-256 do maior `<script>`):** `9cd7091ab9fce3ad27cef8ef18632e1401f6d211dae621504e07204a86124193` (anterior: `523ebea508ebdb28c3db22841095ac5384178e5dfa280a3ba4a8dce5bbb1234e`).


## Resultado e oferta: cinco trechos trocados (2026-11-03)

**O que mudou (pedido do dono, texto exato do prompt):**
- **R1, resultado, `mech`, só Origin (internal_block):** "An inherited belief, repeated almost word for word —" → "An inherited line, repeated almost word for word —".
- **R2, resultado, `layer`, 3 variantes:** "It got put there by repetition, before you were seven or eight." → "It got put there by repetition, long before you could argue with it."
- **O1, oferta, resposta de “I’ve tried things before.”:** "This isn’t one more thing to think about. It’s a sentence you say twice a day and an X on a calendar. The calendar measures whether you did it. It never asks how you felt."
  → "Most of what you’ve tried asks you to say something new over the noise. This starts by naming the noise and handing it back. Only then is there anything to repeat, and the calendar counts whether you did it, never how you felt."
- **O2, oferta, "3 · Reinstall it":** a frase "One sentence, yours." saiu.
- **O3, oferta, "1 · Name it":** "One sheet: a sentence, a name, a decade. You do it once, in about five minutes, with the briefing open next to you." → "One sheet, done once, in about five minutes, with the briefing open next to you."

**Rede de segurança (cópia local com `?debug=1`, 3 variantes, resultado e oferta, texto completo da tela):** mesmo número de linhas antes e depois
(Cutoff 179, Overload 179, Origin 173). Mudaram 4 linhas em Cutoff e Overload e 5 em Origin. Desfazendo só os cinco trechos no texto de depois, ele fica
idêntico ao de antes nas 3 variantes. Nenhuma palavra proibida nos textos novos.

**Hash do script (SHA-256 do maior `<script>`):** `01ae8ed3750cc2a0d498e4659fa861716aedd6e39168bd60ecdfc8b6345749d5` (anterior: `3499cabf5f1863b9968187e27780a188133f022101c794cff61dfb3ba588f04c`).

## Oferta: bloco B novo e duas dúvidas (2026-11-04)

**O que mudou (pedido do dono, texto exato do prompt, igual nas 3 variantes):**
- **Bloco B (`OFFER.small`):** "It’s small on purpose." e os dois parágrafos saíram. Entrou "You don’t need more. You need a direction." com 9 parágrafos, incluindo duas falas da pesquisa em itálico.
- **Resposta de “I’ve tried things before.”:** passou a "Maybe it held for a few weeks, then faded. That’s what a fresh coat of paint does on a wall with mold in it…".
- **Resposta de “Is this medical or mental-health care?”:** a resposta atual ficou inteira e ganhou no fim "If you already are, keep going. This is something you can do on your own, between one conversation and the next."

**Como.** Texto no objeto `OFFER`: `small.text`, `small.lead`, `small.quotes` e `small.after`. Uma mudança pequena em `offerHTML()`, necessária para o visual pedido: as duas falas saem logo abaixo do parágrafo que as apresenta, com 6px de distância.
O estilo `.quote` da página não serve (é um cartão com estrelas), então as falas usam só itálico com `--muted`, sem classe nova. O evento `offer_scroll_B` continua igual.

**Rede de segurança (cópia local com `?debug=1`, 3 variantes, texto completo da tela):** saíram 5 linhas e entraram 12, só nesses três pontos, e o restante continua igual e na mesma ordem. Nenhuma palavra proibida nos textos novos.

**Hash do script (SHA-256 do maior `<script>`):** `fa528209a6e30baea2e73834b0f6a524017d5950f5d585d8bb9bc59fa97d0af4` (anterior: `01ae8ed3750cc2a0d498e4659fa861716aedd6e39168bd60ecdfc8b6345749d5`).

## Oferta: blocos B, D, E, F, P.S. e dúvida “I’ve tried things before.” (2026-11-06)

**O que mudou (pedido do dono, texto exato do prompt, igual nas 3 variantes):**
- **Conferência:** "1 · Name it" e "3 · Reinstall it" já estavam com as trocas do prompt anterior. Nada mudou ali.
- **Bloco B (`OFFER.small`):** título e parágrafos 1 a 9 já estavam iguais ao pedido. Entraram os parágrafos 10 e 11 ("Reading about it and doing it…" e "If what you want is more to read…").
- **Resposta de “I’ve tried things before.”:** entrou "It was never about trying harder." e saiu ", never how you felt" do fim.
- **Resposta de “Is this medical or mental-health care?”:** já estava igual ao pedido. Nada mudou.
- **Bloco D (`OFFER.price`):** a linha "That works out to about CAD$1.38…" virou duas: "That’s about CAD$1.38 per guided session." e "Now hold it next to what the noise has already cost you. That’s what The Cost Audit is for."
- **Bloco E (`OFFER.guarantee`):** título "14 days. Your money back if it’s not a fit."; no texto, "If it isn’t for you" virou "If you decide to stop".
- **Bloco F (`OFFER.leave`):** passou a 7 parágrafos. Os três de antes ficaram iguais e entraram quatro novos.
- **P.S.:** o fim passou a "And if you decide to stop in the first 14 days, the guarantee covers it."

**Como.** Só texto no objeto `OFFER`. O código que monta a oferta não mudou.

**Rede de segurança (cópia local com `?debug=1`, 3 variantes, texto completo da tela):** saíram 5 linhas e entraram 12, as mesmas nas 3 variantes, e o restante continua igual e na mesma ordem. Nenhuma palavra proibida nos textos novos.

**Hash do script (SHA-256 do maior `<script>`):** `91eeabf56c313c715f8b1cb4b6a4fc77428d0f3f98656ce4c8c0846125c27ead` (anterior: `fa528209a6e30baea2e73834b0f6a524017d5950f5d585d8bb9bc59fa97d0af4`).

## Oferta: texto final, segunda fala e lista de dúvidas (2026-11-30)

**Conferência.** Os itens 0 (Name it, Reinstall it), 3 (preço), 4 (garantia), 5 ("Two ways") e 6 (P.S.) já estavam iguais ao texto final. Também já estavam o título e os parágrafos 1–3 e 5–11 do bloco B, além das respostas de “I’ve tried things before.”, “What if I miss a day?”, “Do I have to believe in this?”, “How much time does it take?” e “Is this medical or mental-health care?”.

**O que mudou (igual nas 3 variantes):**
- **Bloco B, segunda fala:** “Do not get so absorbed in consuming content that you actually forget to practice it.” saiu, e entrou “I’ve mostly been studying all of this on my own without any real roadmap.”. Continua em itálico, com `--muted`.
- **Dúvidas:** entrou “What if I’m doing it wrong?” como 2ª dúvida. A antiga “What if I do it and feel nothing?” virou “What if I do it and nothing changes?”, com a resposta nova. As outras dúvidas ficaram iguais e a lista ficou com 7 itens, no formato visual de antes.

**Exceção à lista de palavras proibidas:** "studying" contém "study", mas está dentro de uma fala real, citada palavra por palavra. A pessoa descreve o caminho de "estudar sozinha sem roteiro", que é o que o bloco critica. Decisão do dono (2026-11-30): a lista vale para o texto que nós escrevemos, não para falas reais citadas.

**Rede de segurança (cópia local com `?debug=1`, 3 variantes, texto completo da tela):** saíram 3 linhas e entraram 5, só nesses pontos, e o restante continua igual e na mesma ordem. A fala antiga não aparece mais em lugar nenhum. A única palavra proibida encontrada é "studying", dentro da fala.

**Hash do script (SHA-256 do maior `<script>`):** `89a0534ac1d5b6f76b4f3820aed88342ba714c14144cb5953fdfd259e86fc0fa` (anterior: `91eeabf56c313c715f8b1cb4b6a4fc77428d0f3f98656ce4c8c0846125c27ead`).

## Oferta: bloco de preço (2026-11-30, mais tarde)

**O que mudou (igual nas 3 variantes):** em `OFFER.price.text`, as linhas abaixo do título passaram a ser quatro: "No subscription. No renewal." (igual), a linha do CAD$1.38 comparada a streaming, a linha nova do "streaming scroll" e "Now hold it next to what the {{MECHANISM}} has already cost you. The Cost Audit measures it.". O título "One payment. {{PRICE}}." não mudou.

**Como.** Só texto no objeto `OFFER`. O token `{{MECHANISM}}` já era substituído pela função `fill` de `offerHTML` (vira "Blocked Signal"), então nenhum código mudou.

**Rede de segurança (cópia local com `?debug=1`, 3 variantes, texto completo da tela):** saíram 2 linhas e entraram 3, todas no bloco de preço, e o restante continua igual e na mesma ordem. "That works out to…" e "That’s what The Cost Audit is for." não aparecem mais. Nenhuma palavra proibida nos textos novos.

**Hash do script (SHA-256 do maior `<script>`):** `9c1f567faacf6f5f46936c7ead475a62c93105888c858ff1208e55e5fb2bf2b1` (anterior: `89a0534ac1d5b6f76b4f3820aed88342ba714c14144cb5953fdfd259e86fc0fa`).

## Oferta: linha de comparação no bloco de preço (2026-11-30, mais tarde)

**O que mudou (igual nas 3 variantes):** entrou como primeira linha de `OFFER.price.text`: "Programs in this space run from a few hundred dollars online to thousands for a week-long retreat, before flights and a hotel.". As outras quatro linhas já estavam iguais ao pedido. Título, garantia e botões não mudaram. Sem nomes, preço riscado ou "valor original".

**Rede de segurança (cópia local com `?debug=1`, 3 variantes, texto completo da tela):** nenhuma linha saiu e entrou 1, no bloco de preço. O restante continua igual e na mesma ordem. Mesmo estilo das outras linhas (17px, mesma cor). Nenhuma palavra proibida.

**Hash do script (SHA-256 do maior `<script>`):** `b13c3b0452893654b3c4b831b21eed35373cccb8515045302be5fd263105ad9c` (anterior: `9c1f567faacf6f5f46936c7ead475a62c93105888c858ff1208e55e5fb2bf2b1`).

## Oferta: bloco de preço, terceira versão (2026-11-30, mais tarde)

**O que mudou (igual nas 3 variantes):** `OFFER.price.text` passou a 6 linhas. Entrou "Why so much less? …" como 2ª linha; na linha do streaming saiu "there’s no excess. You" ("Here, you always know what’s next."); a última passou a "The Cost Audit, inside Groundwork, walks you through the math.". As linhas 1, 3 e 4 já estavam iguais. Título, garantia e botões não mudaram.

**Rede de segurança (cópia local com `?debug=1`, 3 variantes, texto completo da tela):** saíram 2 linhas e entraram 3, todas no bloco de preço, e o restante continua igual e na mesma ordem. Nenhuma das 4 frases proibidas sobra no bloco. Mesmo estilo (17px, mesma cor). Nenhuma palavra proibida.

**Hash do script (SHA-256 do maior `<script>`):** `1ef5b0c37838c2316c24f42b0db5e1b882f91031c2875a4d0f4d97fa0d8aa080` (anterior: `b13c3b0452893654b3c4b831b21eed35373cccb8515045302be5fd263105ad9c`).

## Oferta: fim do "What's inside" e garantia (2026-11-30)

**O que mudou (igual nas 3 variantes):**
- **Bloco A:** chave nova `OFFER.inside.outro` (lista de parágrafos), lida por `paras(I.outro)` em `offerHTML`, logo depois de "Also inside" e antes do primeiro botão. Mesmo estilo dos parágrafos de abertura do bloco (17px, cor do texto).
- **Garantia:** "Run the first days." virou "If you don’t use it, I don’t want the money."; o resto da frase e o título não mudaram.

**Código:** uma linha em `offerHTML` para ler `I.outro`. Nada de texto escrito direto no código.

**Rede de segurança (cópia local com `?debug=1`, 3 variantes, texto completo da tela):** saiu 1 linha e entraram 2, só nesses dois pontos; o restante continua igual e na mesma ordem. O parágrafo novo fica entre "Two companion audios…" e o botão "Start my … Track". Nenhuma palavra proibida.

**Hash do script (SHA-256 do maior `<script>`):** `78e74076c589c9c0e52af8f542e99d3f3809dc048875dfaff2bb5c3469eab488` (anterior: `1ef5b0c37838c2316c24f42b0db5e1b882f91031c2875a4d0f4d97fa0d8aa080`).

## Oferta: segundo parágrafo da garantia e resposta de tempo (2026-12-01)

**O que mudou (igual nas 3 variantes):**
- **Garantia:** `OFFER.guarantee.text` passou de string a lista de parágrafos e é renderizada com `paras()`. O parágrafo 1 (14 dias) não mudou; entrou o parágrafo 2 (reembolso até 45 dias depois de fazer os 21 dias, mostrando os 21 X). Mesmo estilo (17px, cor do texto). Título e microcopys ("One payment · 14-day guarantee", "14-day guarantee · One payment · No subscription") não mudaram.
- **Dúvida “How much time does it take?”:** a resposta ganhou "No 4 a.m. alarm, nothing to rearrange. It fits into the day you already have.".

**Código:** uma troca em `offerHTML`, de `'<p>'+e(O.guarantee.text)+'</p>'` para `paras(O.guarantee.text)`. Nada de texto escrito direto no código.

**Rede de segurança (cópia local com `?debug=1`, 3 variantes, texto completo da tela):** saiu 1 linha e entraram 2, só nesses dois pontos; o restante continua igual e na mesma ordem. Nenhuma palavra proibida.

**Em aberto:** gwork.vip/refund.html fala só de 14 dias; a garantia agora também promete reembolso até 45 dias para quem fizer os 21 dias.

**Hash do script (SHA-256 do maior `<script>`):** `24f1fd358f24b0716b0883308a507a1252b04ef055bb35dbda4cd865ea359d00` (anterior: `78e74076c589c9c0e52af8f542e99d3f3809dc048875dfaff2bb5c3469eab488`).
