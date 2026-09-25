# Prompt para o Claude Code — Toast de correlação (T2)

Adicione um toast discreto no rodapé da tela, em dois pontos específicos do fluxo do quiz, seguindo exatamente as regras abaixo.

## O que é

Um aviso pequeno, sem interromper o fluxo, que aparece por ~2.6 segundos no rodapé da tela e desaparece sozinho (sem precisar de clique). Ele mostra que o sistema está prestando atenção nas respostas em tempo real, sem inventar nenhum dado — só usa números reais calculados na hora.

## Onde dispara

Dois pontos no `FLOW`: depois de responder **Q4** e depois de responder **Q7**. Nunca em outro momento.

## Quando dispara (condição obrigatória — não é sempre)

O toast só deve aparecer quando existir uma correlação real entre pelo menos 2 das respostas já dadas até aquele ponto (nunca mostrar `{n}` menor que 2). O número `{n}` e `{of}` são sempre calculados a partir das respostas reais da pessoa — nunca fixos, nunca inventados.

**Regra extra — evitar redundância com as telas `rev5` e `rev8` que já existem:**

- O toast depois de **Q4** só deve disparar se `predictVillain()` **não** for `"internal_block"`. Essa é a única trilha que pode levar à tela `rev5` mais adiante (dependendo da resposta em Q5) — então, nessa trilha, o toast fica de fora pra não duplicar a mesma sensação que o `rev5` já vai entregar em tela cheia.
- O toast depois de **Q7** só deve disparar se `predictPersona()` for nulo (sem persona líder clara). Só quando existe uma persona líder é que a tela `rev8` pode disparar depois (dependendo da resposta em Q8) — então, quando já existe uma persona líder, o toast fica de fora.

Ou seja: o toast funciona como um substituto mais leve, só pra quem **não** vai receber o reveal em tela cheia (`rev5`/`rev8`) mais adiante. Nunca os dois ao mesmo tempo.

## Texto exato (não reescrever, não parafrasear)

```
Something's coming through — {n} of your last {of} answers line up.
```

- `{n}` = quantas respostas já dadas bateram no mesmo padrão de correlação.
- `{of}` = quantas perguntas já foram respondidas no total até aquele ponto.

**Por que esse texto e não outro:** o produto inteiro fala na primeira pessoa e usa metáfora de sinal/rádio ("Blocked Signal", "Open Antenna", o Wi-Fi, o rádio com estática) — nunca se apresenta como um sistema rotulando um evento técnico. "Coming through" conecta com essa metáfora de sinal sem invadir o vocabulário que já está reservado: **"pattern"** já é usado como rótulo do resultado final (`Your pattern`, `Finding your Blocked Signal pattern…`) e **"Noise"** já é o nome oficial dos 3 resultados (Cutoff Noise / Overload Noise / Origin Noise). Não usar nenhuma dessas duas palavras no toast, pra não sobrecarregar o vocabulário com um terceiro significado.

Evitar qualquer variação que comece com um rótulo técnico tipo "Analysis:" ou que use palavras de dashboard como "align" — foge do tom de leitura pessoal que o resto da copy mantém.

## Visual

Toast discreto, rodapé, ~2.6s de exibição, desaparece sozinho, sem interromper a navegação nem exigir clique. Usar a paleta e o estilo (fonte, cantos, sombra) já definidos no `identidade_visual.txt` — sem criar um novo padrão visual só pra isso.
