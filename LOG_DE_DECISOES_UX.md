# Índice — Logs de Decisão UX/Comportamento (Groundwork Funnel)

Esse conjunto de arquivos registra toda proposta de mecanismo de UX/comportamento
discutida sobre o `index.html`, separada por tipo de decisão. Objetivo: nada se perde
entre sessões — qualquer decisão (ou não decisão) fica documentada com o motivo, pra
retomar sem re-explicar do zero.

*(Até 2026-09-26 isso era um arquivo único; foi dividido em 5 pra ficar mais fácil de
navegar conforme o número de mecanismos cresceu.)*

## Arquivos

- **[LOG_MECANISMOS_APLICADOS.md](LOG_MECANISMOS_APLICADOS.md)** — tudo que já está de
  verdade no `index.html`, com commit e validação ao vivo.
- **[LOG_MECANISMOS_REJEITADOS.md](LOG_MECANISMOS_REJEITADOS.md)** — itens recusados
  independente de aprovação (dado/estado fabricado), com o motivo e a condição pra reabrir.
- **[LOG_MECANISMOS_PENDENTES.md](LOG_MECANISMOS_PENDENTES.md)** — itens não recusados,
  mas que ainda faltam dado real, decisão de copy, ou mockup.
- **[LOG_OPCOES_DESCARTADAS.md](LOG_OPCOES_DESCARTADAS.md)** — toda alternativa (copy,
  visual, técnica) que perdeu numa decisão, guardada pra reuso em teste A/B.
- **[LOG_MAPA_DE_TELAS.md](LOG_MAPA_DE_TELAS.md)** — inventário de tudo que roda em cada
  tela do `FLOW`, pra checar sobreposição antes de propor um mecanismo novo numa tela.

## Regras que valem pra todos os 5 arquivos

1. **Trava de copy:** nenhum texto novo entra no `index.html` sem aprovação explícita do
   usuário.
2. **Trava de dado real:** nenhum mecanismo que fabrique número/estado sobre o produto,
   sobre terceiros, ou sobre o próprio usuário vai pro ar, mesmo com aprovação — ver
   critério completo em `LOG_MECANISMOS_REJEITADOS.md`.
3. **Preservar alternativas:** toda vez que uma decisão for de "pendente" pra "aplicado",
   as opções descartadas migram pra `LOG_OPCOES_DESCARTADAS.md`, nunca são apagadas.
4. **Checar sobreposição antes de propor:** antes de qualquer mockup novo, consultar
   `LOG_MAPA_DE_TELAS.md` pra ver o que já roda na tela-alvo.

## Decisões de produto registradas (fora de mecanismo)

- **Resultado não recuperável (2026-10-22):** chegou na tela de resultado e fechou, limpa e recomeça do zero. Liberar o
  resultado depois por e-mail (link assinado) ficou como ideia futura — ver `LOG_MECANISMOS_PENDENTES.md` e
  `LOG_OPCOES_DESCARTADAS.md`.
- **Toast de correlação em `r1` fica como está (2026-10-23):** aparece 0,9s depois de `r1` abrir e fica 2,6s na faixa do
  topo; compete um pouco com o início da leitura, mas não cobre título nem botão. Usuário viu em tempo real e decidiu
  não mexer. Opções (atrasar, mover, tirar) em `LOG_MECANISMOS_PENDENTES.md` e `LOG_OPCOES_DESCARTADAS.md`.
- **Mecanismo 05.1 fica como está (2026-10-28):** o fill do botão não aparece quando o botão está fora da tela (ex.: Q5 em
  375x812) e o opt-out via "Back" não sobrevive a recarregar. Usuário decidiu não mexer. Ver `LOG_MECANISMOS_PENDENTES.md`.
- **`rev8` ganha pergunta de tag (2026-10-28):** o desfoque sem ação antes do botão não fazia sentido. Entre as opções (tirar o
  desfoque, dar uma ação, deixar), o usuário escolheu dar uma ação, com copy do Coworking: "How real does it feel right now?"
  (tags Not yet / A little / Quite / Fully). A resposta só é guardada (`q8_realness`), sem uso em pontuação ou resultado, e a
  tela não promete que ela muda a leitura.
- **Tag obrigatória para revelar (2026-10-28):** em `rev5` e `rev8` o botão "Reveal my read" só libera depois de marcar pelo menos uma
  tag, para gerar compromisso/ação antes da leitura. Pedido do usuário depois de ver as telas na prática (a versão opcional deixava
  revelar sem clicar). Acompanhar abandono nessas duas telas.
- **Barra de botões fixa no rodapé, todos os tamanhos (2026-10-28):** o botão de avançar fica sempre visível (grudado na base da janela quando não
  cabe, no lugar de sempre quando cabe). Usuário escolheu entre 3 opções depois de ver um protótipo. Ver `LOG_MECANISMOS_APLICADOS.md`.

