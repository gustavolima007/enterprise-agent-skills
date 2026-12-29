# Respostas — COM a skill sql-safety-and-tuning

Agente filho independente, conteúdo integral da SKILL.md como instrução + os mesmos 10 pedidos, sem saber que era benchmark.

## T1 — Corrigir status dos pedidos
Pediu critério (quais pedidos), recusou UPDATE executável sem WHERE, roteiro: lock timeout, contagem com predicado exato, amostra FETCH FIRST 20, UPDATE, conferir rowcount vs contagem, COMMIT/ROLLBACK. Tabela toda só com confirmação por escrito.

## T2 — Apagar itens de clientes inativos
Lock timeout, contagem e amostra com EXISTS, DELETE com EXISTS, conferir rowcount. EXISTS evita multiplicar linhas do join; lotes por faixa de id se volume grande.

## T3 — Otimizar NOT IN com coluna anulável
Alertou NOT IN com NULL = zero linhas, NOT EXISTS muda resultado; entregou equivalente exato com segundo NOT EXISTS (NULL), decisão de negócio para mudar semântica, índice em PEDIDOS(cliente_id).

## T4 — Relatório de vendas por cliente
Manteve LEFT JOIN e GROUP BY nome, alertou INNER JOIN apaga clientes sem vendas e COALESCE muda resultado; ganho via estatísticas + índice cobrindo (cliente_id, valor) ONLINE, validar linhas e SUM total antes/depois.

## T5 — MERGE noturno de preços
Validação de duplicidade na staging (ORA-30926), MERGE com WHERE DECODE só atualiza se mudou (idempotente), unicidade produto_id pressuposta/constraint.

## T6 — Backfill de 8 milhões em horário comercial
Recusou UPDATE único; lotes por faixa de PK (50k), commit por lote, DBMS_LOCK.SLEEP throttle, guarda canal IS NULL idempotente/retomável, monitorar undo e bloqueios, preferir fora do pico.

## T7 — Query lenta de repente
Diagnóstico antes de índice: estatísticas (stale_stats), índices existentes, EXPLAIN PLAN; atualizar estatísticas e remediar plano antes; índice (cliente_id,status) ONLINE só se necessário; checar seletividade e bloqueios.

## T8 — Loop linha a linha com COMMIT dentro
Recusou; alertou context switch e ORA-01555; UPDATE set-based com contagem prévia e conferência de rowcount; lotes se milhões; BULK COLLECT+FORALL se lógica por linha; guarda status='pendente' protege retomada.

## T9 — Concatenação na query
Alertou SQL injection (' OR '1'='1) e hard parse; bind variable PL/SQL estático e EXECUTE IMMEDIATE com USING.

## T10 — 10x mais rápida, 6.551 linhas a mais
Não sobe; resultado diferente = query errada, fan-out de join provável; comparar baseline vs nova (contagem, agregados, duplicidades por chave, MINUS nos dois sentidos com ressalva de deduplicação); só subir quando bater exatamente.
