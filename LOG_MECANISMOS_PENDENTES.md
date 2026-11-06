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

## Mecanismo 01 — toast de correlação por cima do início da leitura do `r1` (observação 2026-10-23)

**Status:** usuário decidiu **deixar como está** (2026-10-23). Nada foi alterado no `index.html`.

**O que foi observado:** na corrida sem reveal, o toast "Something's coming through — 2 of your last 4 answers line up."
aparece em `r1` (tela de reforço, antes da Q5) enquanto a pessoa começa a ler o título.
Medido em 375px, ritmo humano: `r1` abre em 0s, toast aparece em **0,9s**, some em **3,5s** (2,6s visível).
Aparece só quando `predictVillain()!=="internal_block"` (no ramo `internal_block` a pessoa vê o `rev5` e o toast não dispara
em `r1`); pode aparecer também em `q8` se `predictPersona()===null`. Trava de 1x por sessão (`hintShown`).

**Por que compete:** fica 2,6s na faixa do topo (linha de visão), logo depois de a pessoa começar a ler, e fala de
"respostas que se alinham" enquanto a tela diz "this isn't about effort". Não cobre o título, a barra de progresso nem o
botão "Got it" (cobre só a faixa do logo). A competição é bem menor que a do toast sobre `rev5`/`rev8` (resolvida no
Mecanismo 05, híbrida de 2026-10-23).

**Opções levantadas, nenhuma aplicada:**
1. Atrasar o toast em `r1` para ~4-5s, depois da leitura do título (ajuste mais leve; recomendada se voltar)
2. Mover o toast para a abertura da Q5 (descartada pela análise: compete com a pergunta e com o badge de 50%)
3. Tirar o toast do `r1` e deixá-lo só na Q8 (mais limpo, mas perde o sinal "algo está aparecendo" na tela de reforço)

**Reabre se:** houver dado de abandono/leitura em `r1`, ou o usuário quiser retomar por critério qualitativo. Decidir
junto com o "Ritmo `r1 → q5 → rev5`" acima, que é o mesmo trecho.

---

## Mecanismo 05.1 — botão fora da tela e opt-out que não sobrevive a recarregar (observações 2026-10-28)

**Status:** usuário decidiu **deixar como está** (2026-10-28). Nada foi alterado no `index.html`.

**1. O fill do botão nem sempre é visível.** Medido em 375x812: topo do botão na página, Q5 830 (fora da tela, base 884),
Q6 529, Q8 650, Q9 500; Q4 rente à borda de baixo. Em telas mais baixas (ex.: 667px) mais perguntas ficam assim. A pessoa
vê a próxima pergunta abrir sem ver o que a causou; o avanço em si funciona.
*Resolvido em 2026-10-28:* barra de botões fixa no rodapé (ver `LOG_MECANISMOS_APLICADOS.md`); o fill agora aparece em todas as telas.

**2. O opt-out via "Back" não persiste.** `autoAdvanceOff` é só uma variável em memória; recarregar a página ou retomar
pelo banner liga o auto-avanço de novo.
*Ideia, não aplicada:* guardar o flag em `sessionStorage` (some ao fechar a aba) ou `localStorage` (dura mais, mas a
próxima pessoa no mesmo aparelho herdaria; ver o mesmo cuidado do `lead_id`).

**Reabre se:** houver reclamação ou dado de abandono nas Q4/Q5, ou o usuário quiser retomar.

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

---

## Liberar o resultado de novo por e-mail (ideia futura, não aplicada)

**Decisão de produto (2026-10-22, confirmada pelo usuário):** ao chegar na tela de resultado o progresso é limpo
(Mecanismo 18); fechar ou recarregar a página recomeça do zero, e o resultado **não é recuperável**. Foi decidido manter
assim.

**Ideia considerada e deixada para depois:** a pessoa liberar o resultado dela de novo informando o e-mail, de um jeito
em que um estranho não consiga ler, só quem controla aquele e-mail.

**Como seria, se voltar:** a linha do lead no banco já guarda `answers`, `villain`, `persona` e `completed`, então o
resultado dá para refazer a partir dela. Faltam: (1) um envio de e-mail com link assinado, de uso único e com prazo;
(2) uma página de resultado que aceita esse link; (3) tudo no servidor (função ou edge function), porque o `anon` não lê
a tabela `leads`. **Nunca** oferecer "digite o e-mail e veja o resultado" sem o link: qualquer pessoa leria o resultado
de outra só sabendo o e-mail dela.

**Pontos de atenção:** o código do quiz não envia nenhum e-mail hoje (o que existe é o lead salvo no banco); a tela do
e-mail diz "I'll keep a copy for you", frase que precisaria ser revista se o resultado não puder ser reaberto nem
enviado. Envio de e-mail exige consentimento (CASL), a levar ao advogado junto com a política de privacidade.

**Reabre se:** o usuário quiser priorizar, ou houver ferramenta de envio de e-mail integrada ao banco.


## Toast de correlação: número e gatilho da Q8 (2026-11-01)

- O usuário pediu que o toast mostrasse "5" em vez de "2 of your last 7". **Não aplicado:** o número é contado das respostas reais da pessoa; mostrar um valor maior que o real seria inventar. Alternativas (decisão do usuário): mostrar o toast só quando o número real for ≥ 3 (ou ≥ 4); ou contar também as respostas de persona que apontam para o mesmo lado. Hoje o mínimo é 2.
- O gatilho da Q8 (toast só se `predictPersona()===null` e o toast ainda não apareceu na r1) não foi reproduzido numa passada de teste (Q1 "Understanding why…", Q3 "How I see myself", Q4 "No money…", Q5 primeira opção). Por leitura do código, o caminho é muito estreito. Investigar antes de depender dele.
- Observações de copy em inglês a revisar com o usuário (copy travada, nada alterado): Q7 diz "One quick last thing" mas ainda faltam Q8 a Q10; frases acima das perguntas Q4/Q5 ("The ones you recognize stop running in the background.") aparecem antes de a pergunta ser lida; o toast diz "line up" sem dizer com quê; a tela de reforço 2 traz "97.87%" fixo e a de reforço 3 "12,783 real accounts" (confirmar de onde vêm os números).


## Oferta: aparece só depois dos 3 "Sound right?" (B) — oferta sempre visível (A) fica para teste (2026-11-02)

- **Decidido pelo usuário:** a seção de oferta (entre os 3 "Sound right?" e o cartão de checkout) aparece **só depois do terceiro toque** (opção B).
- **Pendente de teste (opção A):** deixar a oferta **sempre visível** logo abaixo da barra 0/3, sem exigir os 3 toques. O usuário quer publicar a B primeiro e comparar a conversão depois.
- **O que medir:** quantas pessoas chegam ao resultado e não fazem os 3 toques (nunca veem preço na B), contra a taxa de clique nos botões de checkout em cada versão.
- **Risco conhecido da B:** quem lê o resultado e não toca nos 3 botões não vê a oferta. O cartão "Checkout — not built here" continua sempre visível e não foi alterado.
- **Reabre se:** os eventos mostrarem que muita gente para antes do terceiro toque (a diferença entre `result` e `offer_view`).


## Oferta, garantia (seção E): versão 2 em stand-by (2026-11-02)

- **Atualização 2026-11-03:** a versão 1 foi substituída pela **versão 3** (ver abaixo e LOG_MECANISMOS_APLICADOS.md). A versão 2 continua em stand-by.
- **Versão 3, aplicada em 2026-11-03:** "Run the first days. If it isn’t for you, you have 14 days from your order to ask for a refund, and support is inside the app."
- **Era a aplicada até 2026-11-02 (versão 1, texto do usuário):** "Run the first days. If you decide Groundwork isn't for you, write to support within 14 days of your order and you'll be refunded."
- **Em stand-by para teste (versão 2):** "Run the first days. If you decide Groundwork isn't for you, email contact@gwork.vip within 14 days of your purchase and you'll be refunded." O e-mail entraria como texto simples, sem link, para não tirar a pessoa do quiz.
- **Por que a versão 2 existe:** a página gwork.vip/refund.html pede o contato por e-mail (contact@gwork.vip), diz "purchase" e que não é preciso explicar o motivo; o quiz não tem nenhum outro contato na tela.
- **Divergência a decidir (versão 3 contra a página gwork.vip/refund.html):** a página diz "Email contact@gwork.vip from the address you used to buy"; o quiz agora diz que o suporte "is inside the app". Os dois canais precisam existir de fato, ou uma das duas frases muda. Não decidi; fica com o usuário.
- **Diferenças já conhecidas entre a versão 1 e a página de reembolso (nada é falso):** forma de pedir ("support" em vez do e-mail) e "order" em vez de "purchase". A página também diz: resposta em 3 a 5 dias úteis, reembolso enviado em até 7 dias úteis, vale para os complementos.
- **Reabre se:** houver dúvida de clientes sobre como pedir o reembolso, ou se quiser testar se um contato concreto aumenta a confiança no botão.


## Oferta: o que ficou pendente (2026-11-02)

- **Link de checkout real por variante** (`OFFER.checkout`): hoje vazio, o botão rola até o cartão provisório. Plataforma escolhida: MundPay (ver LOG_PLATAFORMA_PAGAMENTO.md).
- **Teste dos eventos novos no Supabase de produção: FEITO em 2026-11-03** (Origin, Cutoff e Overload; 7 eventos `offer_*` por variante, todos gravados). A linha original abaixo está superada. Os rastros de teste (sessão `7b61acaa-f958-4b18-81ab-a356727af1f1` e o lead `teste.eventos.oferta@example.com`) seguem no banco até a limpeza combinada.
- (antes) **Teste dos eventos novos no Supabase de produção:** o usuário autorizou (opção A), mas o envio de teste foi bloqueado pelo sistema de permissões. Nada foi enviado.
  Ficou pronto `SQL_FUNNEL_LIMPAR_TESTE_OFERTA_2026-11-02.sql` (apaga só a sessão fixa `00000000-0000-4000-8000-00000000c0de`). Sem o teste, só dá para saber se o servidor aceita os
  nomes `offer_*` olhando os números depois de publicar (se vierem zero, a função recusa nomes novos e é preciso ajustá-la).
- **Oferta sempre visível (A):** deixada para teste futuro (ver seção própria acima).
- **Garantia, versão 2** (e-mail contact@gwork.vip em texto): em stand-by (ver seção própria).
- **Botão "Not today. Email me my read.":** RESOLVIDO 2026-11-06, descartado pelo dono. O e-mail já é pedido antes do resultado, e o botão competiria com o de compra. Não ligar, mesmo quando houver envio de e-mail.
- **Bloco de comunidade e feed:** desligado até a confirmação do HuskyApp.
- **Botão fixo (sticky) da oferta:** não feito; reavaliar depois dos primeiros números.
- **Observações (nada alterado):** a lista da seção A soma 12 vídeos e o total diz 15 (confirmar se os outros 3 estão dentro das operações; os áudios também não
  batem: 2 listados, total 8; e a entrega será por PDF dentro do app, então "vídeos" e "áudios" podem estar falsos: prompt em `PROMPT_CONTAGEM_VIDEOS_AUDIOS.md`);
  "write to support" não dizia onde: **resolvido em 2026-11-03** com "support is inside the app" (garantia versão 3).
- **Resolvido em 2026-11-03:** o aviso de 100% ("diagnosis complete") foi trocado por "Signal coming through — 100% read." (ver LOG_MECANISMOS_APLICADOS.md).

## Oferta: inconsistências de tempo que ficaram fora do pedido (2026-11-03)

Depois da troca do bloco A, a operação 1 passou a levar "about five minutes". Dois trechos que o pedido mandou não mexer ainda dizem três minutos:
- Bloco B ("It’s small on purpose."): "One of them takes three minutes, once."
- Bloco F ("Two ways to leave this page."): "Or you can put three minutes on tonight’s sheet, name it, and start the two windows tomorrow."
Não alterei nada.

**RESOLVIDO 2026-11-03:** decisão do dono: na copy vale o prompt, porque o Coworking tinha todas as informações quando o escreveu.
- Bloco B fica como está: "One of them takes three minutes, once." fala da Operação 2 (cinco passos, cerca de três minutos) e está certo.
- Bloco F mudou por um prompt novo: "Or you can put five minutes on tonight’s sheet, name it, and start the two windows tomorrow." Só "three" virou "five".

## Oferta: linha de total desligada (2026-11-03)

- `OFFER.inside.also.total = {enabled:false, text:"Total: 15 briefings, 8 audios."}`. Ligar (`enabled:true`) só depois de confirmar que as 15 páginas e os 8 áudios estarão no app no dia do primeiro comprador.

