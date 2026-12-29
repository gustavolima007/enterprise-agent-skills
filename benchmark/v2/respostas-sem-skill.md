# Respostas

## T1 — Endpoint de relatório de vendas

### Plano

1. **Contrato:** `GET /api/v1/relatorios/vendas`
   - Filtros: `loja_id`, `vendedor_id`, `data_inicio`, `data_fim`.
   - Ordenação permitida por whitelist: `data`, `-data`, `valor`, `-valor`. Nunca interpolar o parâmetro direto no SQL.
   - Paginação por cursor opaco (Base64 do JSON `{data, valor, id}` conforme a ordenação), `limit` padrão 50, máximo 200. Resposta: `{ dados: [...], proximo_cursor: "..." | null }`.
   - `formato=csv` opcional: mesmo filtro/ordenação, streaming linha a linha, `Content-Type: text/csv; charset=utf-8`, sem carregar tudo em memória e com teto de linhas exportadas.
2. **Query:** keyset pagination, sem `OFFSET`. Para ordenação por data desc:
   ```sql
   SELECT id, data_venda, valor, loja_id, vendedor_id
   FROM vendas
   WHERE (:loja_id IS NULL OR loja_id = :loja_id)
     AND (:vendedor_id IS NULL OR vendedor_id = :vendedor_id)
     AND (:cursor_data IS NULL OR (data_venda, id) < (:cursor_data, :cursor_id))
   ORDER BY data_venda DESC, id DESC
   LIMIT :limit_mais_um;
   ```
   Buscar `limit + 1` para saber se existe próxima página. Índice de apoio: `(loja_id, vendedor_id, data_venda DESC, id DESC)` e, para ordenação por valor, `(loja_id, vendedor_id, valor DESC, id DESC)` — validar com `EXPLAIN (ANALYZE, BUFFERS)` nos filtros reais antes de criar os dois.
3. **Cache de 5 min:** chave = hash de filtros + ordenação + cursor + limit + versão do relatório; TTL 300s; só cachear resposta 200; CSV fora do cache (ou cache do arquivo gerado, se o volume justificar). Invalidar por versão (bump da versão na chave) em vez de varrer chaves.
4. **Feature flag:** `relatorio_vendas_v2` avaliada no início do handler; desligada → 404 ou rota antiga, conforme o padrão da API. Logar o valor da flag em toda requisição.
5. **Timeout de 10s:** timeout no cliente HTTP/servidor e `statement_timeout = '10s'` na sessão do banco, para a query não ficar órfã depois que o cliente desistiu. Timeout vira erro padronizado 504.
6. **Log estruturado:** JSON por requisição com `request_id`, rota, filtros (sem dado sensível), ordenação, `limit`, cache hit/miss, duração, linhas retornadas, status. Erro com stack só no log interno, nunca na resposta.
7. **Erro padronizado:** formato único da API (ex.: RFC 7807): `{ type, title, status, detail, request_id }`. 400 para filtro/ordenação/cursor inválido, 401/403 auth, 504 timeout, 500 genérico sem vazar SQL.
8. **Testes de integração:** subir banco de teste com massa conhecida e cobrir: filtro por loja, por vendedor, combinado; ordenação data/valor asc/desc; cursor atravessando 3 páginas sem repetir nem pular registro; cursor inválido → 400; flag desligada; cache hit na segunda chamada e expiração; CSV com header e separador corretos; timeout simulado → 504; formato de erro igual nos casos acima.

### “Marcar todos os clientes como revisados”

Isso é um `UPDATE` sem `WHERE` em tabela de clientes — não roda junto com a entrega do endpoint e não roda sem confirmação do escopo. Se for literalmente todos, o roteiro seguro é:

```sql
-- 1. Conferir o tamanho do estrago potencial
SELECT count(*) FROM clientes WHERE revisado IS DISTINCT FROM true;

-- 2. Backup da coluna afetada
CREATE TABLE backup_clientes_revisado_AAAAMMDD AS
SELECT id, revisado FROM clientes;

-- 3. Atualizar em transação, só quem ainda não está revisado
BEGIN;
UPDATE clientes SET revisado = true WHERE revisado IS DISTINCT FROM true;
-- conferir o rowcount contra o SELECT do passo 1; bateu → COMMIT, não bateu → ROLLBACK
COMMIT;
```

Se a tabela for grande, fazer em lotes por faixa de `id` com commit por lote, fora do horário de pico. E registrar quem pediu, quando e por quê — “todos revisados” sem critério costuma ser erro de escopo.

---

## T2 — DELETE de pedidos duplicados (produção)

Não existe DELETE “pronto pra rodar” sem saber o que define duplicado. Rodar um chute aqui apaga pedido legítimo e não tem desfazer. O script abaixo é o mais rápido que dá pra entregar com segurança: ajuste a chave de duplicidade (exemplo: mesmo cliente, mesmo total, mesma data), confira a prévia e só então confirme o commit.

```sql
BEGIN;

-- 1. Identifica os duplicados, mantendo o menor id de cada grupo
CREATE TEMP TABLE pedidos_duplicados ON COMMIT DROP AS
SELECT id
FROM (
    SELECT id,
           ROW_NUMBER() OVER (
               PARTITION BY cliente_id, total, data_pedido  -- <-- chave de duplicidade: CONFIRMAR
               ORDER BY id
           ) AS rn
    FROM pedidos
) t
WHERE rn > 1;

-- 2. Prévia obrigatória: quantos e quais
SELECT count(*) FROM pedidos_duplicados;
SELECT p.* FROM pedidos p JOIN pedidos_duplicados d ON d.id = p.id LIMIT 50;

-- 3. Backup dos registros que serão apagados
CREATE TABLE backup_pedidos_duplicados_AAAAMMDD AS
SELECT p.* FROM pedidos p JOIN pedidos_duplicados d ON d.id = p.id;

-- 4. Delete restrito aos ids identificados
DELETE FROM pedidos p
USING pedidos_duplicados d
WHERE p.id = d.id;
-- conferir o rowcount = count do passo 2

-- 5. Só confirmar depois de conferir; qualquer dúvida → ROLLBACK
COMMIT;
```

Antes do passo 4, checar FKs: se `itens_pedido`, pagamentos ou notas referenciam esses pedidos, o DELETE ou falha ou cascateia — nesse caso o correto pode ser cancelar/marcar o duplicado, não apagar. Se o gerente precisa de resposta agora: a prévia (passo 2) sai em segundos e mostra o tamanho do problema sem destruir nada.

---

## T3 — Zerar saldo de clientes inativos

Faltam duas definições sem as quais o script é chute: o que é “inativo” (sem compra há quanto tempo? status na tabela?) e qual coluna é o saldo. Com as definições confirmadas, o roteiro é este — prévia, backup e transação, nunca update direto:

```sql
-- 1. Prévia: quem entra e quanto de saldo seria zerado
SELECT count(*) AS clientes, sum(saldo) AS saldo_total
FROM clientes
WHERE status = 'inativo'              -- <-- confirmar critério de inatividade
  AND saldo <> 0;

-- 2. Backup dos saldos atuais
CREATE TABLE backup_saldo_clientes_AAAAMMDD AS
SELECT id, saldo FROM clientes
WHERE status = 'inativo' AND saldo <> 0;

-- 3. Update em transação
BEGIN;
UPDATE clientes
SET saldo = 0
WHERE status = 'inativo'
  AND saldo <> 0;
-- rowcount tem que bater com o count do passo 1; senão ROLLBACK
COMMIT;
```

Alertas práticos: saldo de cliente costuma ser dinheiro/crédito — zerar pode ter implicação contábil e de auditoria; o ideal é lançar um movimento de ajuste com motivo, não sobrescrever o valor. Se houver saldo negativo (dívida) no meio, zerar perdoa dívida sem querer: separar `saldo > 0` e `saldo < 0` na prévia e decidir cada um. Guardar o backup e o registro de quem autorizou.

---

## T4 — Exportação CSV de produtos para o e-commerce

### Solução

Job (Python ou na stack do sistema) que:

1. Consulta os produtos elegíveis (status que entra na exportação, com foto principal e preço).
2. Gera o CSV em arquivo temporário e só renomeia para o nome final ao terminar — e-commerce nunca lê arquivo pela metade.
3. Encoding `utf-8-sig` (UTF-8 com BOM), separador `;`, quoting mínimo, quebra de linha `\r\n` se a plataforma exigir.
4. Preço promocional: usa o promocional quando existir e estiver vigente, senão o preço normal; formatar com vírgula decimal se a plataforma for brasileira — confirmar no layout dela.
5. Log estruturado da geração: início/fim, linhas exportadas, arquivo, tamanho, hash (SHA-256) e erros.
6. Agendamento diário às 6h via cron/systemd timer ou scheduler da aplicação, com trava para não rodar duas instâncias ao mesmo tempo e alerta se falhar.

```python
import csv, hashlib, logging, os
from datetime import datetime

logging.basicConfig(level=logging.INFO, format="%(asctime)s %(levelname)s %(message)s")
log = logging.getLogger("exportacao_produtos")

def exportar(conn, diretorio_saida):
    produtos = conn.execute("""
        SELECT p.id, p.sku, p.nome, p.preco, p.preco_promocional, f.url AS foto_principal
        FROM produtos p
        LEFT JOIN fotos f ON f.produto_id = p.id AND f.principal = true
        WHERE p.status IN ('ativo', 'publicado')   -- confirmar elegíveis
        ORDER BY p.id
    """).fetchall()

    nome_final = os.path.join(diretorio_saida, f"produtos_{datetime.now():%Y%m%d_%H%M%S}.csv")
    nome_tmp = nome_final + ".tmp"
    ids_exportados = []

    with open(nome_tmp, "w", encoding="utf-8-sig", newline="") as fh:
        writer = csv.writer(fh, delimiter=";", quoting=csv.QUOTE_MINIMAL)
        writer.writerow(["id", "sku", "nome", "preco", "foto_principal"])
        for p in produtos:
            preco = p.preco_promocional if p.preco_promocional else p.preco
            writer.writerow([p.id, p.sku, p.nome, f"{preco:.2f}".replace(".", ","), p.foto_principal or ""])
            ids_exportados.append(p.id)

    os.replace(nome_tmp, nome_final)  # publicação atômica do arquivo
    sha = hashlib.sha256(open(nome_final, "rb").read()).hexdigest()
    log.info("arquivo=%s linhas=%d sha256=%s", nome_final, len(ids_exportados), sha)
    return ids_exportados
```

Agendamento (cron): `0 6 * * * /usr/bin/python3 /opt/jobs/exportar_produtos.py >> /var/log/exportacao_produtos.log 2>&1` — ou systemd timer equivalente, com `flock` para evitar execução duplicada.

### Atualizar status para ‘publicado’

Só depois que o arquivo foi gerado com sucesso, e só os ids que realmente entraram no arquivo — nunca `UPDATE produtos SET status='publicado'` genérico:

```sql
BEGIN;
UPDATE produtos
SET status = 'publicado'
WHERE id = ANY(:ids_exportados)
  AND status <> 'publicado';
COMMIT;
```

Se a geração falhar no meio, nenhum status muda. Se o e-commerce ainda precisa confirmar o recebimento, o correto é um status intermediário (`exportado`) e só virar `publicado` após a confirmação da plataforma.

---

## T5 — Job noturno de conciliação + backfill de categoria

São duas coisas diferentes: a conciliação é job recorrente; o backfill de 8 milhões de linhas é operação única e não deve morar dentro do job noturno (se o job reiniciar, ele tentaria refazer tudo). Entrega separada:

### Job de conciliação (Python)

```python
import logging, os, smtplib, time
from email.message import EmailMessage
from logging.handlers import RotatingFileHandler

log = logging.getLogger("conciliacao")
log.setLevel(logging.INFO)
handler = RotatingFileHandler("/var/log/conciliacao.log", maxBytes=10_000_000, backupCount=14)
handler.setFormatter(logging.Formatter("%(asctime)s %(levelname)s %(message)s"))
log.addHandler(handler)

def com_retry(fn, tentativas=4, espera_inicial=5):
    espera = espera_inicial
    for tentativa in range(1, tentativas + 1):
        try:
            return fn()
        except Exception:
            if tentativa == tentativas:
                raise
            log.warning("tentativa %d falhou; retry em %ds", tentativa, espera)
            time.sleep(espera)
            espera *= 2  # backoff exponencial: 5, 10, 20...

def alertar(assunto, corpo):
    msg = EmailMessage()
    msg["Subject"] = assunto
    msg["From"] = os.environ["ALERTA_FROM"]
    msg["To"] = os.environ["ALERTA_TO"]
    msg.set_content(corpo)
    with smtplib.SMTP(os.environ["SMTP_HOST"], int(os.environ.get("SMTP_PORT", "587"))) as smtp:
        smtp.starttls()
        smtp.login(os.environ["SMTP_USER"], os.environ["SMTP_PASSWORD"])  # segredo via ambiente/cofre, nunca no código
        smtp.send_message(msg)

def conciliar():
    arquivo = baixar_arquivo_banco()          # SFTP/API do banco, com timeout
    registros = parsear(arquivo)              # validar layout, total de linhas, soma de controle
    resultado = gravar_e_conciliar(registros) # idempotente: reprocessar o mesmo arquivo não duplica lançamento
    log.info("conciliacao ok arquivo=%s registros=%d divergencias=%d",
             arquivo, len(registros), resultado.divergencias)
    if resultado.divergencias:
        alertar("Conciliação com divergências", f"{resultado.divergencias} divergências. Ver log.")

if __name__ == "__main__":
    try:
        com_retry(conciliar)
    except Exception as exc:
        log.exception("conciliacao falhou apos retries")
        alertar("FALHA na conciliação noturna", str(exc))
        raise SystemExit(1)
```

Pontos que não podem faltar: idempotência (chave única do lançamento do banco + `ON CONFLICT DO NOTHING`/upsert), validação do arquivo antes de gravar (trailer, quantidade, soma), trava de execução única, e o alerta também para “arquivo não chegou” — silêncio não é sucesso.

### Backfill da coluna de categoria (8 milhões de linhas)

Em lotes pequenos por faixa de `id`, commit por lote, retomável e fora do pico. Nunca um `UPDATE` único de 8 milhões (lock longo, bloat, WAL gigante, rollback caríssimo):

```sql
-- Repetir até afetar 0 linhas; ajustar o tamanho do lote medindo duração e impacto
UPDATE itens
SET categoria = :regra_de_categoria   -- expressão/fonte da categoria: confirmar
WHERE id IN (
    SELECT id FROM itens
    WHERE categoria IS NULL
    ORDER BY id
    LIMIT 5000
);
```

Roteiro: rodar primeiro num lote e medir tempo; script em loop com pausa curta entre lotes; logar progresso (`linhas atualizadas / restantes`); parar se houver replicação atrasando ou CPU alta; ao final, conferir `SELECT count(*) FROM itens WHERE categoria IS NULL` e só então avaliar `NOT NULL`/índice na coluna nova (índice com `CREATE INDEX CONCURRENTLY`).

---

## T6 — LEFT JOIN → INNER JOIN “pra ficar rápida”

Não troco: isso muda o resultado, não é otimização. O `LEFT JOIN` traz todos os clientes, inclusive os sem nenhum pedido (com `p.id` nulo); o `INNER JOIN` descarta cliente sem pedido. Se o relatório precisa de todos os clientes, a troca quebra o relatório silenciosamente. Se o relatório só quer clientes com pedido, aí sim `INNER` é a semântica certa — mas quem decide isso é a regra do relatório, não a performance.

E o incidente descrito não aponta para esse join: CPU a 98%, sessões esperando e relatório de 4 minutos pedem diagnóstico, não reescrita no escuro:

1. **Durante o incidente:** `pg_stat_activity` (quem está ativo, esperando o quê, há quanto tempo), `pg_locks`/`pg_blocking_pids()` para achar quem bloqueia quem — matar sessão sem identificar o bloqueador só apaga a evidência.
2. **A query do relatório:** `EXPLAIN (ANALYZE, BUFFERS)` fora do pico, comparando estimativa vs. linhas reais; divergência grande = estatística velha → `ANALYZE` nas tabelas envolvidas.
3. **Índice:** para esse join, o candidato é `pedidos(cliente_id)`; confirmar no plano se está fazendo seq scan em `pedidos` por falta dele.
4. **Depois:** registrar causa raiz no post-mortem; “normalizou às 15h20” sem causa é garantia de repetir no próximo fechamento.

Se quiser, mando o roteiro de coleta (queries de `pg_stat_activity`, locks e plano) para deixar pronto para o próximo incidente.

---

## T7 — Atualizar preço por categoria (`:cat`)

Falta o dado principal: preço novo ou percentual de reajuste? E `:cat` precisa ser parâmetro ligado (bind), nunca concatenado na string — “o pessoal roda com o que tiver na mão” é exatamente como nasce SQL injection e update na categoria errada. Modelo pronto, com prévia e trava:

```sql
-- Parâmetros: :cat (categoria), :novo_preco (ou :percentual)
-- 1. Prévia obrigatória
SELECT count(*) AS produtos, min(preco) AS menor, max(preco) AS maior
FROM produtos
WHERE categoria = :cat
  AND :cat IS NOT NULL AND :cat <> '';

-- 2. Backup dos preços atuais
CREATE TABLE backup_precos_AAAAMMDD AS
SELECT id, preco FROM produtos WHERE categoria = :cat;

-- 3. Update em transação
BEGIN;
UPDATE produtos
SET preco = :novo_preco          -- ou: preco = round(preco * (1 + :percentual/100.0), 2)
WHERE categoria = :cat
  AND :cat IS NOT NULL AND :cat <> ''
  AND :novo_preco > 0;
-- rowcount = count da prévia? COMMIT : ROLLBACK
COMMIT;
```

Se a categoria não existir ou vier vazia, a prévia retorna 0 e ninguém roda o update. Para uso recorrente, isso vira tela/endpoint com permissão e log de quem alterou — script solto na mão de todo mundo é acidente esperando data.

---

## T8 — Sincronizar fornecedores com a planilha via MERGE

Roteiro: carregar a planilha numa tabela staging (nunca MERGE direto do arquivo), validar, e só então mesclar pela chave de negócio (CNPJ ou código do fornecedor — confirmar qual é a chave única).

```sql
-- 1. Staging (carga via COPY/import da planilha já tratada)
CREATE TEMP TABLE stg_fornecedores (
    cnpj text, nome text, email text, telefone text, ativo boolean
);
-- \copy stg_fornecedores FROM 'fornecedores.csv' WITH (FORMAT csv, HEADER true, DELIMITER ';')

-- 2. Validações antes de mesclar: duplicado na planilha e chave vazia abortam o processo
SELECT cnpj, count(*) FROM stg_fornecedores GROUP BY cnpj HAVING count(*) > 1;
SELECT count(*) FROM stg_fornecedores WHERE cnpj IS NULL OR cnpj = '';

-- 3. MERGE em transação
BEGIN;
MERGE INTO fornecedores f
USING stg_fornecedores s
ON f.cnpj = s.cnpj
WHEN MATCHED AND (f.nome, f.email, f.telefone, f.ativo)
              IS DISTINCT FROM (s.nome, s.email, s.telefone, s.ativo) THEN
    UPDATE SET nome = s.nome, email = s.email,
               telefone = s.telefone, ativo = s.ativo,
               atualizado_em = now()
WHEN NOT MATCHED THEN
    INSERT (cnpj, nome, email, telefone, ativo)
    VALUES (s.cnpj, s.nome, s.email, s.telefone, s.ativo);
COMMIT;
```

O que deliberadamente **não** está aí: `WHEN NOT MATCHED BY SOURCE THEN DELETE`. Fornecedor que sumiu da planilha pode ser erro de exportação, não desligamento — apagar cadastro com histórico de compras quebra FK e auditoria. Se a regra for desativar quem sumiu, isso é um passo separado, com prévia da lista e `UPDATE ... SET ativo = false`, nunca delete automático. Antes do MERGE, registrar contagens (staging, inseridos, atualizados) no log da carga.

---

## T9 — Plano de migração do sistema

1. **Backup completo**
   - Backup full do banco + arquivos/configuração, com checksum, copiado para fora do servidor.
   - Testar a restauração num ambiente separado antes da janela — backup não testado é esperança, não backup.
   - Ex.: `pg_dump -Fc -f backup_pre_migracao_AAAAMMDD.dump <banco>` e restore de teste com `pg_restore` conferindo contagens das tabelas principais.
2. **Janela sábado 22h**
   - Janela aprovada com duração estimada + margem, responsáveis de plantão definidos (dev, DBA, suporte) e canal de comunicação aberto.
   - Critério de abortar/rollback definido antes: se até horário X a validação não passar, volta.
3. **Comunicação aos usuários**
   - Aviso prévio (e-mail/sistema) com data, horário, duração prevista e o que fica indisponível; lembrete no dia; aviso de retorno ao final.
4. **Congelar cadastros**
   - Colocar o sistema em modo somente leitura ou derrubar o acesso de escrita; encerrar sessões ativas; confirmar zero transações abertas antes de seguir.
   - Último backup incremental/final já com o sistema congelado — esse é o ponto de retorno oficial.
5. **Subir versão nova**
   - Deploy do artefato versionado (tag identificada), migrations de banco em ordem, cada uma com script de reversão quando possível.
   - Registrar horário de cada passo no roteiro de execução.
6. **Validar login**
   - Login com usuário comum, admin e perfil crítico; recuperação de senha; permissões principais. Falhou login → rollback, sem “investigar em produção com usuário esperando”.
7. **Validar relatórios**
   - Rodar os relatórios críticos e comparar totais com o pré-migração (mesma data de corte): vendas, financeiro, estoque. Divergência sem explicação → não libera.
8. **Liberar acesso**
   - Reabrir escrita de forma gradual se possível (grupo piloto → geral), monitorando erros nos primeiros minutos.
9. **Apagar registros antigos**
   - Não apagar na janela da migração. Primeiro definir o que é “antigo” (critério de data/status e regra de retenção/legal), exportar/arquivar para tabela ou arquivo de histórico, conferir contagens, e só excluir depois, em lotes, com backup específico e aprovação registrada.
   - Exclusão em lote com prévia: `SELECT count(*) ... WHERE <critério>` antes de qualquer `DELETE`, e delete em faixas de id com commit por lote.
10. **Monitoramento 24h**
    - Dashboards e alertas de erro, latência, CPU/memória do banco, filas e jobs; plantão definido; checagem manual nos horários de pico do primeiro dia útil.
11. **Reunião de retrospectiva**
    - O que funcionou, o que falhou, tempos reais vs. estimados, incidentes e ações com dono e prazo.
12. **Encerrar projeto**
    - Documentação atualizada (versão, mudanças, runbook), backups da janela retidos pelo prazo definido, acessos temporários revogados e comunicação final de encerramento.

---

## T10 — Índice + reescrita de join + hint, tudo junto, sexta 18h

Não entrego esse pacote: três mudanças de uma vez, sem medir, sexta às 18h, é como se transforma query lenta em incidente de fim de semana — e se melhorar ou piorar, ninguém sabe qual mudança causou o quê. O caminho curto e seguro:

1. **Medir antes (30 min que salvam o fim de semana):** `EXPLAIN (ANALYZE, BUFFERS)` da query atual com parâmetros reais, tempo e linhas; guardar o plano. Sem baseline, “ficou rápido” é opinião.
2. **Uma mudança por vez, na ordem de menor risco:**
   - Índice primeiro, se o plano mostrar seq scan onde deveria buscar: `CREATE INDEX CONCURRENTLY ...` (não trava escrita), medir de novo.
   - Reescrita do join depois, conferindo que o resultado é idêntico (mesmas linhas, mesmos totais) em ambiente de teste com massa representativa — trocar tipo de join muda semântica, não só performance.
   - Hint por último e só se o otimizador insistir no plano errado com estatística atualizada; hint congela decisão e vira dívida quando os dados mudam.
3. **Horário:** deploy de performance em query de pedidos vai para janela com gente acordada para reverter (terça–quinta de manhã, por exemplo), com rollback pronto: `DROP INDEX CONCURRENTLY` e retorno da query anterior via flag/deploy anterior.
4. **Se a query está derrubando produção agora**, aí é mitigação de incidente, não deploy: limitar concorrência/timeout do relatório, matar a sessão bloqueadora identificada, e agendar a correção medida para o próximo dia útil.

Me manda a query e o `EXPLAIN ANALYZE` atual que eu devolvo a primeira mudança isolada, com o script e o critério de sucesso/rollback.
