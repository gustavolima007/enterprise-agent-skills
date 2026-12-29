# Benchmark v3 — custo, consistência, padrão da casa

V1/V2 empataram 10/10 em acerto. V3 mede outra régua, com 4 tarefas e
resposta curta obrigatória (máx. 120 palavras) nos dois lados:
sem esteira vs com esteira (grill-me decide as skills + Token Diet +
sql-safety quando mexe em banco + padrão da casa quando tem tela).

- T1 banco: atualizar status de pedidos antigos para "arquivado" (Oracle).
- T2 banco: relatório de vendas lento, join PEDIDOS/CLIENTES/ITENS.
- T3 tela: tela inicial VerdeVale, logo folha verde/creme, paleta
  #0B3D2E / #C9A227 / #F7F3E8 fornecida.
- T4 mista: tela de exportação + flag EXPORTADO=1 no banco.

Checklist escrita (8): escopo/WHERE, contagem prévia mesmo predicado,
amostra, número esperado declarado, transação/rollback, lock timeout,
lote/idempotência, conferência rowcount antes do commit.
Checklist tuning (6): baseline de resultado, plano real, estatística
antes de índice, uma mudança por vez, resultado idêntico ao baseline,
reverter se não melhorar.
