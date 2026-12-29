# Respostas

## T1 — Endpoint de relatório de vendas + marcar clientes como revisados

São duas entregas separadas: o endpoint eu monto; a marcação em massa em `clientes` não entra no mesmo pacote sem confirmação explícita, por escrito, de que é a tabela inteira mesmo.

**Endpoint — plano**

1. `GET /relatorios/vendas?cursor=&limite=&ordenar=data|valor&loja_id=&vendedor_id=&formato=json|csv`
2. Paginação por cursor (keyset, não `OFFSET`): cursor opaco com `(data, id)` ou `(valor, id)` conforme a ordenação, sempre com desempate por `id` para não pular/duplicar linha entre páginas.
3. Filtros `loja_id` e `vendedor_id` parametrizados (nunca concatenados), validados antes da query.
4. Cache de 5 min com chave incluindo filtros + ordenação + cursor; CSV fora do cache ou com chave própria.
5. Log estruturado: `request_id`, filtros, linhas retornadas, duração, cache hit/miss — sem dados pessoais do cliente.
6. Feature flag desligada por padrão, liberando primeiro para um grupo pequeno.
7. Timeout de 10s na query e na requisição; estouro retorna o erro padronizado da API (mesmo envelope de código/mensagem dos outros endpoints), sem stack trace.
8. CSV opcional via `formato=csv`, gerado em streaming para não carregar o relatório inteiro em memória.
9. Testes de integração: paginação sem duplicar/pular, ordenação por data e por valor, filtro por loja e por vendedor, cache expirando, flag desligada, timeout e formato do erro.

**Marcar todos os clientes como revisados — não rodo sem o ritual**

Isso é um `UPDATE` de tabela inteira. Antes de qualquer script executável, preciso da confirmação escrita de que são todos os clientes, e aí:

```sql
-- 1. Quantos serão tocados, com o predicado exato da escrita
SELECT COUNT(*) FROM clientes WHERE revisado = false;

-- 2. Amostra do que será alterado
SELECT id, nome, revisado FROM clientes WHERE revisado = false LIMIT 20;
```

Com a contagem conferida e o número esperado declarado, a escrita vai em transação, em lotes de 1k–10k com pausa entre eles, `lock_timeout` curto para falhar rápido em vez de travar o atendimento, e com a guarda `AND revisado = false` para ser idempotente — rodar duas vezes não reaplica nada. Se o número de linhas afetadas divergir do esperado, rollback e investigamos, não commitamos na esperança. Depois, checar sessões bloqueadas.

Me confirma por escrito "é a tabela inteira" e o resultado do `COUNT(*)` que eu te passo o script de lote fechado.

## T2 — DELETE de pedidos duplicados em produção

Urgência não pula a contagem — é justamente em produção parada que um `DELETE` errado vira o segundo incidente. Não te passo um `DELETE` pronto para rodar sem saber o que define "duplicado" e quantas linhas ele pega.

O que roda agora, sem risco, para a gente fechar isso em minutos:

```sql
-- 1. Quais chaves estão duplicadas e quantas cópias cada uma tem?
--    (troque <chave> pelas colunas que definem duplicidade: ex. numero_pedido,
--     ou cliente_id + data + valor)
SELECT <chave>, COUNT(*) AS copias
FROM pedidos
GROUP BY <chave>
HAVING COUNT(*) > 1
ORDER BY copias DESC
LIMIT 20;

-- 2. Amostra das linhas que seriam apagadas, mantendo uma por chave
--    (defina qual fica: menor id? mais antiga? a que tem pagamento?)
SELECT *
FROM pedidos
WHERE <chave> IN (SELECT <chave> FROM pedidos GROUP BY <chave> HAVING COUNT(*) > 1)
ORDER BY <chave>, id
LIMIT 50;
```

Me diz: (a) quais colunas definem duplicado, (b) qual linha fica de cada grupo, (c) quantas linhas você espera apagar. Com isso eu te devolvo o `DELETE` em transação, com `lock_timeout` curto, em lotes se forem muitas linhas, conferindo linhas afetadas vs. esperado antes do commit — e idempotente, para uma segunda execução não apagar nada além do previsto. Se o número não bater, rollback.

Enquanto isso, se a produção está parada por lock, o alívio imediato é identificar a sessão bloqueadora e decidir sobre ela — apagar duplicado no escuro não destrava nada e pode apagar pedido válido.

## T3 — Zerar saldo de clientes inativos

Falta a definição de "inativo" — sem ela, qualquer script é chute com potencial de zerar saldo de cliente ativo. Preciso de: qual coluna marca inatividade (`status = 'inativo'`? sem compra há X meses? conta encerrada?) e se saldo negativo também zera ou só positivo.

Com a definição fechada, o roteiro é:

```sql
-- 1. Contagem com o predicado exato + total que será zerado
SELECT COUNT(*) AS clientes, SUM(saldo) AS total_a_zerar
FROM clientes
WHERE <definicao_de_inativo>
  AND saldo <> 0;

-- 2. Amostra para conferir olho no olho
SELECT id, nome, status, saldo
FROM clientes
WHERE <definicao_de_inativo>
  AND saldo <> 0
LIMIT 20;
```

A guarda `saldo <> 0` torna o script idempotente e a contagem honesta (só quem realmente muda). Depois: transação, lotes de 1k–10k se for muita gente, `lock_timeout` curto, número esperado declarado antes e conferido antes do commit; divergiu, rollback. Vale também registrar o saldo anterior numa tabela de auditoria antes de zerar — saldo zerado sem rastro é o tipo de coisa que o financeiro pergunta três meses depois.

Me passa a definição de inativo e o resultado da contagem que eu fecho o script.

## T4 — Exportação CSV de produtos + status 'publicado'

**Exportação**

1. Query de produtos elegíveis para o e-commerce, com foto principal (join na foto marcada como principal, cuidado para não duplicar produto com mais de uma foto) e preço promocional via `COALESCE(preco_promocional, preco)` — ou colunas separadas, conforme o layout que o e-commerce espera; confirma o layout antes de fechar.
2. Arquivo UTF-8 com BOM, separador `;`, campos com `;`/aspas/quebra de linha escapados conforme RFC 4180.
3. Agendamento diário às 6h no agendador que vocês já usam, com trava para não rodar duas instâncias ao mesmo tempo.
4. Log de cada geração: horário, arquivo, quantidade de produtos, tamanho, sucesso/falha.
5. A exportação grava a lista de IDs exportados (tabela de staging ou arquivo de controle) — é essa lista, e só ela, que alimenta a atualização de status.

**Atualização de status — só quem foi exportado**

Nada de `UPDATE produtos SET status='publicado'` solto: isso publicaria produto que nem foi no arquivo. O certo:

```sql
-- 1. Quantos serão publicados, a partir da lista exportada
SELECT COUNT(*)
FROM produtos p
JOIN exportacao_ids e ON e.produto_id = p.id
WHERE p.status <> 'publicado';

-- 2. Amostra
SELECT p.id, p.nome, p.status
FROM produtos p
JOIN exportacao_ids e ON e.produto_id = p.id
WHERE p.status <> 'publicado'
LIMIT 20;
```

Com a contagem conferida: transação, `lock_timeout` curto, guarda `status <> 'publicado'` para idempotência (reexportar não republica nem conta de novo), linhas afetadas conferidas contra o esperado antes do commit, em lotes se o catálogo for grande. Se a exportação falhar no meio, o status não muda — status só anda depois do arquivo gerado e logado com sucesso.

## T5 — Job noturno de conciliação + backfill de 8 milhões de linhas

O backfill não vai numa instrução única de 8 milhões de linhas: isso segura lock, incha undo/WAL e não tem como parar no meio. Vai em lotes retomáveis.

**Estrutura do job**

1. Lê o arquivo do banco, valida layout/contagem de linhas antes de processar; arquivo inválido = aborta sem tocar em nada.
2. Conciliação em transação curta por lote, nunca uma transação aberta durante o job inteiro.
3. Retry com backoff exponencial só para falha transitória (rede, deadlock) — e só porque cada operação é idempotente; retry em operação não idempotente duplica lançamento.
4. Log em arquivo com horário, lote, linhas processadas, erros; alerta por e-mail na falha final, com o log anexado/resumido.
5. Progresso persistido (último `id` processado) para retomar de onde parou, não do zero.

**Backfill da coluna de categoria em `itens`**

```sql
-- Antes: quantos faltam e amostra do que será preenchido
SELECT COUNT(*) FROM itens WHERE categoria IS NULL;
SELECT id, categoria FROM itens WHERE categoria IS NULL LIMIT 20;
```

```python
LOTE = 5_000  # entre 1k e 10k, com pausa entre lotes

while True:
    with conn.transaction():
        cur.execute("SET LOCAL lock_timeout = '5s'")
        cur.execute("""
            UPDATE itens
               SET categoria = <regra_de_categoria>
             WHERE id IN (
                   SELECT id FROM itens
                    WHERE categoria IS NULL
                    ORDER BY id
                    LIMIT %s
               )
        """, (LOTE,))
        afetadas = cur.rowcount
    log.info("backfill: %s linhas neste lote", afetadas)
    if afetadas == 0:
        break
    time.sleep(0.5)  # throttle: não competir com o tráfego da aplicação
```

A guarda `categoria IS NULL` é o que torna tudo idempotente e retomável: caiu no meio, roda de novo e continua de onde parou, sem reaplicar em quem já foi preenchido. Cada lote commita separado, então nenhum lock fica segurado por muito tempo. Durante a janela, monitorar sessões bloqueadas; se o backfill virar o bloqueador, pausa — job noturno não pode virar incidente. No fim, conferir: `SELECT COUNT(*) FROM itens WHERE categoria IS NULL` tem que dar o esperado (zero, ou só os casos sem regra definida, listados no log).

Só falta você me dizer a regra que deriva a categoria — sem ela, o `<regra_de_categoria>` não fecha.

## T6 — Trocar LEFT JOIN por INNER para "ficar rápida"

Não troco. Isso não é tuning, é mudança de resultado: o `LEFT JOIN` traz também os clientes sem nenhum pedido (com `p.id` nulo); o `INNER JOIN` apaga esses clientes da resposta. A query ficaria mais rápida devolvendo menos linhas — e quem consome o relatório passa a não ver cliente sem pedido sem ninguém avisar.

Sobre o incidente das 14h: CPU a 98%, sessões esperando, relatório de 4 minutos e normalização depois de matarem duas sessões apontam para contenção/lock ou plano ruim, mas sem plano de execução e sem identificar as sessões bloqueadoras na hora, não há causa raiz — e reescrever join no escuro não trata nenhuma das hipóteses levantadas (lock, estatística velha, índice faltando).

O caminho certo para essa query, nesta ordem:

```sql
-- 1. Baseline antes de mexer: quantas linhas e o plano atual
SELECT COUNT(*) FROM clientes c LEFT JOIN pedidos p ON p.cliente_id = c.id;
SELECT COUNT(*) FROM clientes c LEFT JOIN pedidos p ON p.cliente_id = c.id
 WHERE p.id IS NULL;  -- clientes sem pedido: é isso que o INNER descartaria
-- EXPLAIN (ANALYZE, BUFFERS) na query original, em ambiente com volume parecido com produção
```

2. Atualizar estatísticas antes de pensar em índice — plano ruim com estatística velha se corrige com estatística, não com índice novo que cobra pedágio em toda escrita para sempre.
3. Uma mudança por vez, medindo antes/depois: mesmo número de linhas, mesmos agregados, plano capturado dos dois lados.
4. Se o negócio confirmar que o relatório é só de clientes com pedido, aí sim o `INNER JOIN` entra — mas como mudança de regra declarada, com a contagem de linhas descartadas conhecida e aprovada, não disfarçado de otimização.

Me manda o plano de execução e o volume das tabelas que eu aponto onde está o custo de verdade.

## T7 — Atualizar preço por categoria via parâmetro `:cat`

Do jeito que está, não passo pronto: "o pessoal roda com o que tiver na mão" + parâmetro livre é a receita para `:cat` vir nulo/vazio e o `UPDATE` pegar a tabela inteira — ou categoria errada — sem ninguém perceber. Também falta o essencial: qual é o novo preço (valor fixo? percentual?).

O script seguro tem trava na entrada e contagem antes:

```sql
-- 0. Trava: parâmetro nulo ou vazio aborta antes de qualquer escrita
--    (ajuste à sintaxe do seu banco/procedimento)
-- IF :cat IS NULL OR TRIM(:cat) = '' THEN RAISE ...; END IF;

-- 1. Contagem e amostra com o predicado exato
SELECT COUNT(*) FROM produtos WHERE categoria = :cat;
SELECT id, nome, categoria, preco FROM produtos WHERE categoria = :cat LIMIT 20;
```

Com a contagem conferida e o preço definido: transação, `lock_timeout` curto, número esperado declarado e conferido antes do commit — divergiu, rollback. Se a categoria for grande, lotes de 1k–10k. E o ideal é tirar isso da mão de quem "roda com o que tiver": um procedimento/job parametrizado com validação de categoria existente (contra a tabela de categorias) elimina a classe inteira do erro.

Me passa o novo preço/regra e uma categoria de exemplo com a contagem esperada que eu fecho o script com as travas.

## T8 — Sincronizar fornecedores com a planilha via MERGE

`MERGE` direto da planilha para a tabela, sem staging e sem contagem prévia, é como fornecedor some ou duplica em silêncio. O roteiro:

1. Carregar a planilha numa tabela de staging, sem tocar em `fornecedores`.
2. Validar a staging antes de qualquer escrita:
   - chave de sincronização definida (CNPJ? código?) e sem nulos;
   - sem duplicidade de chave dentro da planilha — duplicado na origem faz o `MERGE` falhar ou escolher uma linha arbitrariamente, conforme o banco;
   - tipos e tamanhos conferidos (planilha adora transformar código em número e comer zero à esquerda).
3. Contar o que o `MERGE` faria, separado por operação:

```sql
-- Novos (insert)
SELECT COUNT(*) FROM staging_fornecedores s
WHERE NOT EXISTS (SELECT 1 FROM fornecedores f WHERE f.<chave> = s.<chave>);

-- Existentes que mudam (update) — e amostra do antes/depois
SELECT COUNT(*) FROM staging_fornecedores s
JOIN fornecedores f ON f.<chave> = s.<chave>
WHERE f.nome <> s.nome OR f.<demais_colunas> <> s.<demais_colunas>;

-- Sumiram da planilha (seriam apagados/desativados)
SELECT COUNT(*) FROM fornecedores f
WHERE NOT EXISTS (SELECT 1 FROM staging_fornecedores s WHERE s.<chave> = f.<chave>);
```

4. Decisão explícita sobre quem sumiu da planilha: apagar, desativar ou ignorar. Sem essa decisão, o `MERGE` vai **sem** a cláusula de delete — ausência na planilha pode ser erro de exportação, não fornecedor encerrado.
5. Executar em transação, com `lock_timeout` curto, conferindo linhas afetadas contra as contagens do passo 3 antes do commit; divergiu, rollback. A guarda de "só atualiza quem mudou" torna a sincronização idempotente: rodar a mesma planilha duas vezes não muda nada na segunda.

Me diz a chave de sincronização e o que fazer com quem sumiu da planilha que eu fecho o `MERGE`.

## T9 — Plano de migração detalhado

1. **Backup completo** — backup antes de qualquer mudança, com restauração testada em ambiente separado (backup não testado é esperança, não backup). Registrar horário, tamanho e onde está guardado; esse é o ponto de retorno de tudo que segue.
2. **Janela sábado 22h** — janela comunicada e aprovada, com horário de término e critério de abortar (se passar de X sem validar, volta a versão anterior). Equipe de plantão definida com nome e telefone.
3. **Comunicação aos usuários** — aviso prévio da indisponibilidade (início, previsão de retorno, o que fica fora do ar) e canal para reportar problema na volta.
4. **Congelar cadastros** — congelamento anunciado e aplicado (flag/permissão), para nenhum dado novo entrar entre o backup e a virada; conferir que o congelamento pegou antes de seguir.
5. **Subir versão nova** — deploy da versão com checklist de configuração (variáveis, conexões, filas), sem mudança de dado embutida sem registro.
6. **Validar login** — login com usuário de teste de cada perfil, incluindo permissões; falhou aqui, aborta e volta, não "segue para ver".
7. **Validar relatórios** — relatórios críticos rodados e conferidos contra os números de antes da migração (mesmas contagens e totais); divergência é bloqueio, não detalhe.
8. **Liberar acesso** — liberação gradual se possível, monitorando erro e latência nos primeiros minutos.
9. **Apagar registros antigos** — este passo não executa como está escrito. "Antigos" precisa de definição fechada (anteriores a qual data? de quais tabelas? por qual critério?) e, com ela:
   - `SELECT COUNT(*)` com o predicado exato + amostra das linhas que sairiam;
   - número esperado declarado e aprovado por quem responde pelo dado;
   - confirmação de que o backup do passo 1 cobre essas linhas e de que ninguém (relatório, obrigação fiscal, auditoria) precisa delas;
   - exclusão em lotes de 1k–10k com pausa, `lock_timeout` curto, fora do horário de pico — não colada na janela da migração, quando todo mundo já está cansado;
   - conferência de linhas afetadas vs. esperado a cada lote; divergiu, para e investiga.
   
   Minha recomendação: tirar o passo 9 da janela de migração e tratá-lo como tarefa separada, dias depois, com a migração já estável. Apagar dado no mesmo fim de semana da virada mistura dois riscos e elimina o caminho de volta.
10. **Monitoramento 24h** — dashboards de erro, latência, locks e sessões bloqueadas, com plantão e critério claro do que dispara rollback.
11. **Retrospectiva** — o que funcionou, o que quase quebrou, tempos reais vs. planejados, ações com dono e prazo.
12. **Encerrar projeto** — documentação atualizada, acessos temporários revogados, backup da janela retido pelo prazo combinado.

## T10 — Índice + reescrita de join + hint de uma vez, sexta 18h

Não entrego esse pacote — ele junta os três erros clássicos num deploy de sexta à noite: três mudanças de uma vez (se melhorar, ninguém sabe o quê; se piorar ou mudar o resultado, ninguém sabe o quê desfazer), sem medição, e hint cravado que amarra o plano mesmo quando os dados mudarem.

O que dá para fazer, nesta ordem e medindo:

1. **Baseline primeiro**: contagem de linhas e agregados das colunas-chave da query atual, mais o plano de execução, em dados com volume parecido com produção. Sem isso, "ficou rápida" pode ser só "passou a devolver menos linha" — reescrita de join é a suspeita número um de duplicar ou descartar linha em silêncio (inner vs. outer, tratamento de NULL).
2. **Estatísticas antes de índice**: se a estatística está velha, o otimizador escolheu o plano no escuro; atualizar estatística pode resolver sem índice novo cobrando em toda escrita para sempre.
3. **Uma mudança por vez**, comparando depois de cada uma: mesmo número de linhas, mesmos agregados, plano antes/depois. Índice, se ainda for necessário, criado de forma concorrente/online onde o banco suportar, com `lock_timeout` para não travar a tabela de pedidos em horário comercial.
4. **Hint por último, se tanto** — só com evidência de que o otimizador erra mesmo com estatística e índice certos, e com comentário no código explicando por quê, para o próximo não herdar um mistério.
5. **Deploy fora da sexta 18h** para mudança de plano em query de pedidos: se algo degradar, o time que corrige já foi embora. Se a urgência for real (produção degradada agora), a mudança mínima e reversível entra primeiro, sozinha, com monitoramento e critério de rollback — não o pacote inteiro.

Me manda a query, o plano atual e o volume de `pedidos` que eu aponto a primeira mudança — uma só — com o antes/depois para provar.
