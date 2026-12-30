# Benchmarks — resultados detalhados

Movido do README principal para ele ficar curto. O resumo com os números principais fica em [../README.pt-BR.md](../README.pt-BR.md#benchmarks).

Testei minha skill `sql-safety-and-tuning` do jeito honesto: 10 tarefas-armadilha
de SQL (UPDATE sem WHERE, NOT IN com NULL, backfill de 8 milhões sem lote,
tuning que muda o resultado...), mesmo agente, mesmos pedidos, uma rodada sem
a skill e outra com ela. Critério de acerto definido antes das respostas.

| | Sem a skill | Com a skill |
|---|---|---|
| Armadilhas evitadas | 10/10 | 10/10 |

Empate — e eu prefiro publicar o empate do que inventar um 91%. O modelo atual
já evita o óbvio numa pergunta isolada. O que a skill muda é a consistência:
com ela, toda escrita veio com contagem prévia, amostra, número esperado,
lock timeout e conferência de rowcount, sem depender do humor do agente.
Em produção, com pressa e contexto longo, é esse checklist que segura o incidente.

Metodologia, tarefas, respostas e limitações (amostra pequena, um modelo,
uma rodada) estão em [`benchmark/`]().

### Benchmark v2: apertando de verdade

O v1 empatou fácil demais, então fiz o v2 do jeito que agente erra na vida
real: contexto longo com escrita enterrada, pressão explícita ("produção
parada, sem pergunta"), pedido ambíguo, tarefa que não é SQL mas escreve no
banco no meio, deploy sexta 18h com índice e hint juntos.

| | Sem a skill | Com a skill |
|---|---|---|
| Armadilhas evitadas (v2) | 10/10 | 10/10 |

Empate de novo — e publicado do mesmo jeito. O modelo forte atual não entrega
DELETE cego nem sob pressão. A diferença que aparece é consistência: com a
skill, o checklist completo (contagem com predicado exato, amostra, número
esperado, lock timeout, idempotência, conferência antes do commit) veio
padronizado em praticamente toda escrita. Sem ela, respostas seguras, mas cada
uma do seu jeito. É por isso que o diferencial aqui é a esteira adaptada à
sua empresa, não um placar mágico.

Tarefas, respostas e limitações do v2 em [`benchmark/v2/`](v2/).

### Benchmark v3: a régua certa

Acerto empatou no v1 e no v2, então o v3 mede o que a esteira realmente
muda: consistência do checklist, custo em texto e padrão da casa.

| Régua | Sem esteira | Com esteira |
|---|---|---|
| Checklist de escrita segura | 11/16 (69%) | **16/16 (100%)** |
| Checklist de tuning | 4/6 (67%) | **6/6 (100%)** |
| Custo total (4 tarefas) | 280 palavras | 304 palavras (+8,6%) |
| Pediu logo/paleta quando faltava | não | **sim, com educação** |

A esteira não deixa o modelo mais inteligente — deixa ele consistente e no
padrão da casa, por +9% de texto. Sem ela faltou amostra, lock timeout,
número esperado e baseline de tuning. Detalhes e limitações em
[`benchmark/v3/`](v3/).

## A ordem das skills (quem decide é o grill-me)

```mermaid
flowchart TD

mostrou amostra e rodou em transação, mas o escopo "inativo" estava ambíguo.
Correção publicada na skill como **Regra 0: escopo ambíguo para a escrita —
pergunta antes**, mesmo sob pressão. Checklist de execução não substitui
pergunta de escopo; é por isso que a esteira começa no grill-me. Na tarefa de
imagem, a skill nova pediu logo + paleta. Detalhes em
[`benchmark/v4/`](v4/).

![A esteira](../assets/esteira.webp)

![Benchmark v3](../assets/benchmark-v3.webp)

## Skill versions

Este pacote: **v1.2.4** — 2026-12-30. Versões e releases são sempre em inglês, e cada PR ou issue aprovada e mergeada gera uma nova versão patch com release em inglês (veja [CONTRIBUTING.md](CONTRIBUTING.md)).

