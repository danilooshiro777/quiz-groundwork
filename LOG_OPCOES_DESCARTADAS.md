# Opções Descartadas — Groundwork Funnel

Toda alternativa (copy, visual, técnica) que perdeu numa decisão, mantida aqui pra reuso
fácil — teste A/B, retomar uma ideia, ou só lembrar por que a escolhida ganhou. Detalhes
completos de cada decisão estão em [LOG_MECANISMOS_APLICADOS.md](LOG_MECANISMOS_APLICADOS.md).

| Decisão | Opções apresentadas | Escolhida | Observação |
|---|---|---|---|
| **Mecanismo 01** — texto do toast de correlação | A: "Analysis: {n} of your last {of} answers point the same way."<br>B: "Pattern noticed — {n} of {of} answers align."<br>C: "{n}/{of} answers are already telling the same story." | Nenhuma das 3 — texto final veio de fora: "Something's coming through — {n} of your last {of} answers line up." | Usuário levou as 3 pra decidir em outro chat e trouxe um texto novo, não uma das opções |
| **Mecanismo 12** — botão que libera o blur | A: "Reveal my read"<br>B: "Unlock this"<br>C: "Show me" | **A** — "Reveal my read" | |
| **Mecanismo 13** — rótulo do gráfico de sinal | A: "Your signal map so far"<br>B: "Where your signal is strongest"<br>C: "Your read, mapped" | **A** — "Your signal map so far" | |
| **Mecanismo 14** — legenda da barra com bônus inicial | A: sem legenda nenhuma (estilo LinkedIn)<br>B: "You already started"<br>C: "First step already taken" | Nenhuma das 3 — texto final veio de fora: "A head start, on us." | Mesmo padrão do Mecanismo 01: opções levadas pra outro chat, veredito externo |
| **Mecanismo 14** — legenda original recusada | "Inicialização estrutural concluída" (pedido original) | — | Descartada de saída, não por A/B/C — inventava um evento técnico falso. Motivou a proposta das 3 alternativas honestas acima |
| **Mecanismo 12** — mecânica do blur (não é copy, é comportamento) | Timer fixo (450ms, resolve sozinho) | Blur condicionado a uma ação real (clique em "Reveal my read") | Usuário identificou que a versão com timer não retinha informação de verdade — ver histórico completo em [LOG_MECANISMOS_APLICADOS.md](LOG_MECANISMOS_APLICADOS.md#mecanismo-12--progressive-reveal-blur-versão-corrigida) |

---

## Como usar isso pra um teste A/B

Cada linha já tem as variantes prontas — é só reativar a que perdeu no lugar da vencedora
(trocando a string na função correspondente) pra rodar como variante B do teste, sem
precisar re-derivar o texto do zero.
