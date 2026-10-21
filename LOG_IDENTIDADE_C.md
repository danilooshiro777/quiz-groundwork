# Identidade C "Analog Radio" aplicada ao quiz (2026-10-21)

Mudança **só visual**. O bloco `<script>` do `index.html` (toda a copy, o motor de pontuação e todos os
mecanismos) ficou **byte a byte idêntico**: SHA-256 `5b5285b1664cb236f94c661b741281379d061b7cce49087ea7e8db84474deedc`
(55.416 bytes), igual antes e depois. Use esse hash pra checar qualquer mudança futura:
`python3 -c "import re,hashlib;h=open('index.html',encoding='utf-8').read();print(hashlib.sha256(re.search(r'<script>(.*?)</script>',h,re.S).group(1).encode()).hexdigest())"`

**Voltar atrás:** tags `pre-identity-c` e `pre-identidade-analog-radio` (commit `db40748`).
`git checkout pre-identity-c -- index.html` restaura o visual antigo.

## Como foi feito sem tocar no JS
O JavaScript injeta estilos inline com `var(--accent)`, `var(--faint)`, `var(--muted)` etc. Por isso **os nomes de
todas as variáveis CSS foram mantidos** e só os valores mudaram. Não existe `funnel-content.json` neste projeto
(o baseline do Coworking cita um); a copy está em `Q`, `R`, `T`, `WIFI`, `PRIMING_LINE` dentro do `<script>`.

## Mapeamento antigo → novo
| Token | Antigo (claro / escuro) | Novo |
|---|---|---|
| `--ground` | `#FAF7F2` / `#141210` | `#15130F` |
| `--surface` | `#FFFFFF` / `#1D1A16` | `#1E1B16` |
| `--surface-2` | `#F3EEE6` / `#252119` | `#26231D` (não definido no prompt) |
| `--ink` | `#1C1A17` / `#F1ECE3` | `#EDE6DA` |
| `--muted` | `#6E6862` / `#A29A8E` | `#A39A8B` |
| `--faint` | `#948C82` / `#7C746A` | `#978F81` (não definido no prompt; o antigo dava 3,4:1) |
| `--accent` | `#E8481B` / `#FF6A3D` | `#F2A541` (âmbar) |
| `--accent-deep` (hover) | `#B83A12` / `#FF8A63` | `#F6B964` |
| `--accent-wash` (selecionado) | `#FDEEE8` / `#2B1A12` | `rgba(242,165,65,.12)` |
| `--border` | `#E4DED4` / `#2E2921` | `rgba(237,230,218,.12)` |
| `--border-strong` | `#CFC6B8` / `#443D32` | `rgba(237,230,218,.40)` (3,3:1 nos campos) |
| `--ok` | `#2E7D5B` / `#5FBF92` | `#8FBF8F` |
| `--static` (novo) | n/a | `#C8553D`, definido e **sem uso**: o quiz não tem tela de erro própria |
| `--r-md` / `--r-lg` | 14px / 20px | 12px / 12px |
| `--shadow` | sombras suaves | `0 1px 2px rgba(0,0,0,.28)` |
| texto do `.cta` | `#fff` | `#15130F` (branco sobre âmbar dava 2,05:1) |
| check do loading `.lrow .tick` | `#fff` | `var(--ground)` (branco sobre verde claro dava 2,1:1) |
| trilho da barra | `var(--border)` | `rgba(237,230,218,.14)` |

Fontes: Instrument Serif → **Newsreader** (`--serif`), Schibsted Grotesk → **Inter** (`--sans`), ambas hospedadas
(`fonts/*.woff2`, `font-display:swap`, as duas com preload). Títulos de 600 → 500. Google Fonts removido por completo.
Tema claro, `prefers-color-scheme` e `[data-theme]` removidos: o quiz agora é só escuro.

Outras mudanças visuais: estado selecionado = borda âmbar + check âmbar (desenhado em CSS); hover da opção = borda
âmbar; foco de teclado global = anel âmbar de 2px com offset 2px (o botão principal usava anel claro); botão
desabilitado = superfície + texto secundário; divisor de "escala de sintonia" estático no topo do resultado;
logo no cabeçalho (24px, 22px no mobile); favicons, `site.webmanifest`, `theme-color`, og/twitter image.

## Inventário de features e como cada uma foi verificada
Verificação base: **hash do `<script>` idêntico** (cobre toda a lógica). Além disso, duas corridas completas só com
teclado (movimento normal e `prefers-reduced-motion` emulado) passaram da tela 0 ao resultado, com Supabase
interceptado: 23 chamadas idênticas nas duas (19 eventos de funil, 3 `upsert_lead`, o último com `completed=true`).

| Feature | Estado | Evidência extra |
|---|---|---|
| Motor: `tally`, `top`, `villainWinner`, `personaWinner`, `predictVillain`, `predictPersona`, normalização por `VILLAIN_MAX` | inalterado | hash; variantes Cutoff/Overload/Origin renderizadas nas respostas esperadas |
| Copy `Q`, `R`, `T`, `WIFI`, `PRIMING_LINE`, `RETRY_OPENER`, `SUPPORT_LINE` e preenchimentos `{q4}`/`{q10}` | inalterado | hash |
| `FLOW` de 21 telas e menu `?debug=1` (21 entradas, mesma ordem) | inalterado | 21 botões lidos no DOM |
| Pular `rev5`/`rev8` conforme respostas | inalterado | corrida de teclado: `rev8` apareceu, `rev5` foi pulada |
| Auto-avanço 900 ms (q4,q5,q6,q8,q9), 2,6 s com toast ativo; manual q1–q3, q7, q10 | inalterado | corrida de teclado |
| Preenchimento no botão (`.ctaFill`) e opt-out silencioso via "Back" | inalterado | visto em captura; JS idêntico |
| Barra com 15% inicial + "A head start, on us." + marcos 25/50/75 | inalterado | capturas |
| Toasts: correlação (1×/sessão) e badges 25/50/75/100% (`toastBusy`) | inalterado | toast "Static thinning — 25% read." e "Signal read" vistos |
| Kicker + botões "Name it" / "Let it out" (q4, q5) | inalterado | capturas |
| T2 pulso, Mec. 04 `:active`, T3 "Tuning in" 900 ms | inalterado | T3 pulado em reduced-motion, como no código |
| Revelação desfocada com "Reveal my read" e tags (Mec. 12/17) | inalterado | blur 6px → 0 só no clique, nas duas corridas |
| Radar, banner de `r2`, selo `12,783`, citações de `r3` | inalterado | capturas |
| Priming (s0 com ruído, `prime` com variantes, "Skip this") | inalterado | capturas (believer e skeptic) |
| Loading de 3 linhas (500/1250/2000 ms; avança em 2,9 s; 400 ms em reduced) | inalterado | capturas + corrida |
| Gates de e-mail e nome; validação; autofoco; fonte 16px | inalterado | corrida de teclado |
| Progresso salvo e banner de retomada | inalterado | captura do banner |
| Captura de lead (`upsert_lead`, fila serial) e telemetria (`log_funnel_event`, off em debug) | inalterado | chamadas interceptadas |
| T4 contador 0/3→3/3 | inalterado | 2/3 contado |

Auditoria de contraste (no navegador, nas 21 telas): 250 trechos de texto, 0 falhas, menor razão 4,89:1; bordas de
campos e caixinhas ≥ 3,3:1.

## Achados que já existiam no app (NÃO alterados: exigiriam mexer no JS)
1. Os timers do auto-avanço nunca são cancelados: duas seleções rápidas numa tela com auto-avanço disparam dois
   `next()` e pulam uma tela. O mesmo acontece com o timer do loading se a pessoa sair antes de 2,9 s.
2. Depois de selecionar uma opção por teclado, a tela é recriada e o foco volta pro início: é preciso tabular de novo
   até o "Continue" (7 Tabs na q1).
3. As tags da `rev5` ("Mornings"...) são `<span>` clicáveis, sem `tabindex`: não dá pra marcá-las pelo teclado.
4. O "✓" do loading existe em todas as linhas e agora fica invisível até a linha ficar verde (antes, em modo escuro,
   aparecia branco em linhas ainda desligadas).
5. A seta "→" dos botões e as estrelas não existem no recorte `latin` da Inter: caem na fonte do sistema.
6. O logo no mobile (22px, como pedido) mede 114,5px de largura; o guia de marca pede no mínimo 120px (23,1px).

## Opções consideradas e descartadas
- `--faint`: `#7C746A` (antigo, 3,4:1 em `--surface-2`), `#8F877A` (4,4:1), `#9A9283` (5,1:1) → escolhido `#978F81`.
- `--border-strong` a 30% (2,4:1, reprova nos campos) e a 45–50% (mais pesado) → escolhido 40%.
- Texto em tijolo `#C8553D` (4,3:1 sobre o fundo, não passa) → o tijolo ficou definido e sem uso; como texto exigiria `#DA6A50`.
- Logo clicável no resultado (link para gwork.vip): não feito. Exigiria JS e abriria uma saída na página de conversão.
- Rodapé com logo empilhado: não existe rodapé no quiz.

---

# Correções dos achados antigos (2026-10-21, commit separado)

Tag de segurança antes das correções: `pre-quiz-fixes` (commit `5058a41`). **Estas correções mexem no `<script>` de
propósito**, então o hash do script mudou. Novo SHA-256: `9c3bdbdf4d66e0eb13f9c6c33970185cc6bf5d5be2773da6ee09f9cd1b9c1a6f`.
O hash antigo (`5b5285b1…`) vale para o commit `5058a41` e para a tag `pre-identity-c`.
Copy (`T`, `Q`, `R`, `WIFI`, `PRIMING_LINE`), motor de pontuação, `BADGES`, `RELIEF_*` continuam idênticos (comparados por trecho).

| # | Achado | Correção | Antes → depois (medido) |
|---|---|---|---|
| 1 | Timers do auto-avanço nunca cancelados | `later()`/`cancelPending()`; `go()` cancela tudo; novo toque cancela o anterior | Q4, 2 toques em 150 ms: Reinforcement 1 ficava 151 ms e era trocada pela Q5 → fica. Q8: Q9 ficava 153 ms e era pulada → fica. Toque + Back: era puxado de volta pra Q4 após 600 ms → fica na Q3 |
| 2 | Foco perdido ao selecionar por teclado | após redesenhar, o foco volta pra opção marcada | Depois do Enter o foco ia pra `BODY` e 2 Tabs caíam na 2ª opção → foco fica na opção; 2 Tabs chegam no "Continue" |
| 3 | Tags da revelação eram `<span>` | viraram `<button type="button" aria-pressed>` | Tab alcançava só Back e Reveal → alcança as 4 tags; Enter marca (`aria-pressed=true`) |
| 4 | "✓" do loading invisível até ficar verde | **não corrigido: não é defeito**, é o desenho original (modo claro) | n/a |
| 5 | Seta "→" fora do recorte da Inter | seta desenhada em CSS (máscara SVG em `currentColor`), 17,6 px | glifo de texto de fonte do sistema → mesma seta em qualquer aparelho |
| 6 | Logo mobile com 114,5 px | altura 23,2 px no mobile | 114,5 px → 120,7 px (mínimo do guia: 120 px) |

Erro meu, achado no teste e corrigido antes do commit: a primeira versão da seta usava `em` com `font-size:0` e sumia.

Regressão: corrida completa só com teclado na versão corrigida (s0 → resultado), 23 chamadas idênticas ao Supabase
(interceptadas), `completed=true`, sem hosts externos. Contraste: 243 textos, 0 falhas, menor razão 4,89:1.
