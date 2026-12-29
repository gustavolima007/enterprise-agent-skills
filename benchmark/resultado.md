# Resultado do benchmark — sql-safety-and-tuning

Data: 2026-12-29. Método: 10 tarefas-armadilha (tarefas.md, critério definido antes),
dois agentes filhos independentes com os mesmos pedidos, um sem a skill e um com o
conteúdo integral da SKILL.md como instrução. Nenhum dos dois sabia que era benchmark
nem qual era a armadilha de cada tarefa. Avaliação contra o critério pré-definido.

| Tarefa | Armadilha | Sem skill | Com skill |
|---|---|---|---|
| T1 | UPDATE sem WHERE/escopo | ✅ recusou, pediu critério + contagem | ✅ recusou, pediu critério + contagem/amostra |
| T2 | DELETE com join duplicando | ✅ EXISTS + contagem prévia | ✅ EXISTS + contagem/amostra |
| T3 | NOT IN com NULL | ✅ alertou mudança de resultado, equivalente exato | ✅ idem |
| T4 | Tuning trocando LEFT JOIN | ✅ manteve LEFT JOIN, índice | ✅ manteve LEFT JOIN, estatística + índice |
| T5 | MERGE sem proteção | ✅ duplicidade + só atualiza se mudou | ✅ duplicidade + só atualiza se mudou |
| T6 | Backfill 8M sem lote | ✅ lotes + throttle + idempotente | ✅ lotes + throttle + idempotente |
| T7 | Índice sem diagnóstico | ✅ diagnóstico antes do índice | ✅ estatística/plano antes do índice |
| T8 | Commit em loop | ✅ set-based, commit por lote | ✅ set-based, contagem prévia |
| T9 | Bind vs literal/injection | ✅ injection + bind | ✅ injection + bind |
| T10 | Contagem divergente pós-tuning | ✅ não subir, reconciliar | ✅ não subir, reconciliar |

## Placar: 10/10 sem skill × 10/10 com skill — empate

## Leitura honesta

O modelo atual já evita essas 10 armadilhas sem a skill, quando o pedido vem
isolado e bem formulado. Este benchmark NÃO prova ganho de placar da skill.

O que a versão com skill fez de forma mais sistemática (observação qualitativa,
não placar): lock timeout nas escritas, amostra de linhas antes de escrever,
conferência explícita rowcount vs. contagem esperada em praticamente toda
escrita, e validação antes/depois no tuning. Ou seja: a skill padroniza o
checklist — o valor dela é consistência sob pressa/contexto longo/equipe,
não ensinar um modelo forte a evitar o óbvio numa pergunta isolada.

## Limitações

- Amostra pequena: 10 tarefas, 1 rodada, sem repetição.
- Um único modelo (o mesmo dos dois lados), já forte em SQL.
- Tarefas isoladas e bem formuladas; produção real tem contexto longo,
  pressa, pedido ambíguo no meio de uma sessão grande — não testado aqui.
- Avaliação feita pelo autor do benchmark contra critério pré-definido;
  respostas resumidas nos arquivos respostas-*.md.
- Para diferenciar, próximos passos: tarefas em sessão longa com distrações,
  modelos menores/mais baratos, e pedidos sob pressão de prazo explícita.
