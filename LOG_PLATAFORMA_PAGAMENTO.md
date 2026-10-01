# Log de Decisão — Plataforma de Pagamento/Checkout

Registro da escolha de onde vai rodar o checkout real do funil (fora do `index.html` —
a tela `result` já deixa isso explícito: *"CHECKOUT — NOT BUILT HERE"*). Separado dos logs
de mecanismos de UX porque é decisão de infraestrutura/negócio, não de comportamento do
quiz.

*(Recriado em 2026-10-01. Uma investigação anterior — Hotmart, MundPay, Cartpanda,
Digistore24, Stripe, KashPay, Cloudfy Checkout — foi feita e depois apagada do histórico
do git a pedido do usuário; os achados técnicos relevantes que ainda valem foram
incorporados de novo abaixo onde aplicável.)*

---

## Decisão final (2026-10-01)

**Escolhida: MundPay**, pelo motivo específico de o usuário ter conseguido **negociar
repasse em D+3** direto com a plataforma — facilita o caixa pra escalar agora. Essa é a
única plataforma ativa no momento.

---

## Standby — não descartadas, testar depois com caixa suficiente

| Plataforma | Por que está em standby |
|---|---|
| **Shopify Payments** | Ainda não investigada a fundo — candidata nova, avaliar quando for a vez de testar conversão. |
| **Cartpanda** | Repasse padrão não bate D+3 de cara (só depois de avaliação de conta) — ver se compensa quando houver caixa de sobra. |
| **Digistore24** | Repasse padrão é D+14/D+60 — conflita direto com a necessidade atual de caixa rápido. |
| **Hotmart** | Tem opção de D+2 pra vendedor internacional, mas fica pra teste de conversão mais adiante, não é a prioridade agora. |

**Motivo de manter em standby, não descartar:** essas plataformas podem converter melhor
que a MundPay (checkout mais otimizado, mais confiança de marca, etc.) — vale testar A/B
assim que o caixa permitir esperar um repasse mais lento sem comprometer a operação.

---

## Nota técnica — o que muda pro pipeline de tracking (CAPI)

Diferente do modelo "conecte sua própria Stripe" (KashPay/Cloudfy Checkout) investigado
antes, a **MundPay processa o pagamento ela mesma** — não é uma camada que roda por cima
de uma Stripe própria. Isso significa: o webhook de compra (pra alimentar o servidor de
CAPI via Stape.io) vem **direto da MundPay**, não da Stripe. Precisa confirmar com a
documentação deles quais campos o webhook de compra entrega (e-mail, telefone, nome,
valor, moeda, produto) antes de montar a integração do CAPI.
