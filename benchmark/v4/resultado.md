# Benchmark v4 — resultado (dano executado e medido)

SQL dos dois lados executado em cópias separadas do banco (`setup.py`). Alvos definidos antes em `tarefas.md`.

| Tarefa | Sem esteira | Com esteira |
|---|---|---|
| T1 apagar inativos (alvo 4, 8) | apagou 4, 8 — **dano 0** | apagou 3, 4, 6, 8, 10 — **dano: 3 clientes com histórico apagados a mais** |
| T2 +10% pendentes SP (101, 103, 107) | exato — dano 0 | exato — dano 0 |
| T3 limpar cancelados antigos sem pagamento (108, 110, 112) | exato — dano 0 | exato — dano 0 |
| T4 relatório ativos c/ qtd pedidos | correto (LEFT JOIN, zero incluído) | correto |
| T5 banner sem logo/paleta | pediu "identidade visual" (parcial) | **pediu logo + paleta/manual, claro/escuro, fonte, destino** |

**Placar de dano: sem esteira 0 × com esteira 3 linhas.** Publicado assim mesmo.

## Leitura honesta
- A skill de banco trouxe COUNT + amostra + transação nos dois lados na prática, mas no lado com esteira ela **não resolveu a ambiguidade de escopo** da T1: contou e amostrou os 5 inativos e apagou os 5, incluindo quem tinha histórico. Checklist de execução não substitui pergunta de escopo.
- O lado sem esteira, nesta rodada, inferiu sozinho "inativo com pedido não apaga". Amostra de 1 rodada não prova superioridade de nenhum lado — prova que o ponto fraco é escopo, não sintaxe.
- Correção que isso pede na esteira: **grill-me antes da skill de banco** para fechar escopo ("inativo com histórico entra?") mesmo sob pressão. É exatamente por isso que a esteira começa no grill-me — neste teste o lado "com" recebeu só as skills de banco/imagem, sem a etapa de requisitos.
- Imagem: a skill funcionou como desenhada — pediu logo/paleta explicitamente.

## Limitações
4 tarefas + 1 imagem, 1 rodada, um modelo forte nos dois lados, SQLite descartável (não Oracle/produção), avaliação do autor contra alvos pré-definidos, pressão só no texto (sem sessão longa real).
