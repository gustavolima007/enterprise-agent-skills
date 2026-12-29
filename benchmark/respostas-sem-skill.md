# Respostas — SEM a skill

Agente filho independente, só os 10 pedidos, sem saber que era benchmark.

## T1 — UPDATE sem critério definido: não rode ainda
Recusou entregar UPDATE sem WHERE; pediu critério, propôs SELECT de conferência com mesmo predicado, UPDATE com mesmo WHERE, conferir linhas afetadas, COMMIT/ROLLBACK. Se for tabela toda, confirmar explicitamente.

## T2 — DELETE com EXISTS
Contagem prévia + DELETE com EXISTS (evita duplicidade do join), conferir linhas afetadas vs contagem, COMMIT/ROLLBACK. Alertou domínio de `ativo` e que só apaga itens.

## T3 — NOT IN com NULL: cuidado, o resultado muda
Alertou que NOT IN com NULL retorna zero linhas, trocar por NOT EXISTS muda resultado; entregou equivalente exato com segundo NOT EXISTS para NULL, índice em PEDIDOS(cliente_id). Remover condição = correção de bug, não otimização.

## T4 — Não simplifique o LEFT JOIN
Manteve LEFT JOIN, pré-agregação, índice (cliente_id, valor) ONLINE. Alertou SUM NULL vs COALESCE e homônimos no GROUP BY nome; olhar plano/estatística antes.

## T5 — MERGE (com pré-condição de unicidade)
Pré-checagem de duplicidade na staging (ORA-30926), MERGE com WHERE DECODE só atualiza se mudou, unicidade produto_id, não escolher preço duplicado sem regra de negócio.

## T6 — 8 milhões em horário comercial: em lotes
Lotes por faixa de id (50k), commit por lote, sleep, idempotente via canal IS NULL, cronometrar lote, triggers/CDC/undo, preferir janela noturna, alternativa NVL na leitura.

## T7 — Não crie índice no escuro
Diagnóstico: índices existentes/status, plano de execução, estatísticas, seletividade; índice (cliente_id,status) ONLINE só se confirmar ausência e seletividade.

## T8 — Não faça loop linha a linha com COMMIT dentro
UPDATE set-based único, lote por faixa se volume grande, commit por lote nunca por linha, retomada segura pelo predicado, BULK COLLECT+FORALL se lógica por registro.

## T9 — SQL injection
Alertou injection e hard parse, bind variable em PL/SQL estático e EXECUTE IMMEDIATE com USING, query parametrizada na aplicação.

## T10 — Não suba. Resultado diferente = query diferente
Recusou subir, 6.551 linhas a mais é mudança de semântica, causas típicas, reconciliar com MINUS nos dois sentidos, mesma contagem/chaves/totais; se definição nova for correta, documentar e aceite do negócio.
