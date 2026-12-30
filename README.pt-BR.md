![Enterprise Agent Skills](assets/banner.webp)

# Enterprise Agent Skills

[![Listed in Awesome Agent Skills](https://sagargupta.online/awesome-skills/badge.svg)](https://github.com/Sagargupta16/awesome-skills) [![Listed in Awesome AI Plugins](https://img.shields.io/badge/Listed_in-Awesome_AI_Plugins-blue?style=flat-square)](https://github.com/hashgraph-online/awesome-ai-plugins) [![HOL Registry](https://img.shields.io/endpoint?url=https%3A%2F%2Fhol.org%2Fapi%2Fregistry%2Fbadges%2Fplugin%3Fslug%3Dgustavolima007%252Fenterprise-agent-skills%26metric%3Dtrust)](https://hol.org/registry/plugins/gustavolima007%2Fenterprise-agent-skills)

[English](README.md) | **Português**

**Agente sem regra em banco de produção é incidente esperando acontecer.**

Sou DBA, trabalho com banco Oracle e PostgreSQL e com agentes de IA em equipe no dia a dia. O **Enterprise Agent Skills** é um **pacote**: várias skills trabalhando juntas numa esteira de desenvolvimento, cada uma entrando no seu momento — não é uma skill solta nem uma lista de links.

O pacote junta skills que eu criei com skills de outros autores que eu uso e recomendo, com crédito:

| Skill | Papel na esteira | Autor |
|---|---|---|
| grill-me | Abre a demanda, fecha o requisito e decide quais skills entram | Matt Pocock |
| Ponytail | Solução mais simples, sem overengineering | Dietrich Gebert |
| Impeccable + Taste | Design e direção de arte quando tem tela | Paul Bakaus / Leonxlnx |
| [imagegen (Firzus)](https://github.com/Firzus/agent-skills) | Imagem no padrão da marca: pede logo/paleta, confere cada letra | Firzus |
| sql-safety-and-tuning | Escrita segura e tuning sem mudar o resultado | **gustavolima007** |
| code-review-and-quality | Revisão e teste antes do merge | Addy Osmani |
| Token Diet | Economia de tokens ligada o tempo todo | [Vijay Dixon (VDADev2022)](https://github.com/VDADev2022/token-diet) |

Duas skills do pacote são do gustavolima007 — a `enterprise-agent-skills` (a guarda-chuva) e a `sql-safety-and-tuning`; a de imagem é do Firzus — escritas a partir do que vejo em produção. As outras são dos autores creditados; aqui fica minha anotação de como elas entram no fluxo de uma equipe enterprise.

## O diferencial: a esteira, não a skill solta

Skill genérica qualquer um baixa. O que segura uma equipe enterprise usando
agente em produção é a **esteira**: cada skill entra no seu momento do
desenvolvimento, em sequência, e nenhuma etapa é pulada por pressa.

```mermaid
flowchart LR
    A[Demanda] --> B[grill-me<br/>amarrar requisitos]
    B --> C[Issue fechada<br/>critério de aceite]
    C --> D[ponytail<br/>solução simples, sem overengineering]
    D --> E{Tem tela?}
    E -->|sim| F[Impeccable / Taste<br/>design e usabilidade]
    E -->|não, pula| G{Mexe em banco?}
    F --> G
    G -->|sim| H[sql-safety-and-tuning<br/>contar linhas, amostra, esperado]
    G -->|não, pula| I[code-review-and-quality<br/>revisão e teste]
    H --> I
    I --> J[Humano revisa o diff]
    J -->|aprovado| K[Merge]
    J -->|diff maior que a issue| C
```

Nem toda demanda passa por tudo: sem tela, pula o design; sem banco, pula a
skill de SQL. O que nunca pula é o começo (requisito amarrado antes de codar)
e o fim (revisão, teste e merge humano).

A regra que amarra tudo: **tarefa pequena, limite claro, revisão humana**. O agente escreve, eu reviso o diff, e o merge é sempre decisão de uma pessoa. Fila overnight sem revisão vira bagunça — aprendi do jeito difícil.

## Adapte para a sua empresa

A esteira acima é o esqueleto. O valor de verdade aparece quando você troca as
regras genéricas pelas **regras da sua casa**: suas tabelas críticas, seus
padrões de nome, sua janela de deploy, quem aprova o quê. Skill é texto —
adaptar é editar o texto, não comprar ferramenta.

Exemplo real do tipo de regra que entra na minha cópia da skill de SQL:

```markdown
## Regras da casa
- Tabela PEDIDOS é intocável em horário comercial (08h–18h). Escrita nela
  só com janela aprovada e DBA de plantão ciente.
- Toda escrita em produção declara o número esperado de linhas na issue
  antes de rodar. Divergiu, rollback e investigação — sem commit na esperança.
- Nome de script segue AAAAMMDD_motivo.sql e fica versionado no repo do time.
```

Faça o mesmo com as outras: o grill-me aprende as perguntas que sua empresa
sempre faz, o code-review aprende o padrão do seu time, o design aprende a
identidade da sua marca. É esse processo adaptado — não a skill baixada — que
outra empresa não copia com um `npx`.


## Minhas skills dentro do pacote

### [sql-safety-and-tuning](skills/sql-safety-and-tuning/SKILL.md) — criada por mim

Escrita segura em banco e tuning sem mudar o resultado. Sem `WHERE` não roda; antes de escrever, contar as linhas com o mesmo predicado, olhar uma amostra e declarar quantas linhas espera afetar. Tuning que muda o resultado não é tuning, é bug com performance.

Nasceu do meu trabalho como DBA: a maioria dos incidentes de banco não é exótica, é um `UPDATE` sem `WHERE` ou um tuning que duplicou linha em join. Também contribuí ela para o [caiolombello/skills](https://github.com/caiolombello/skills/pull/23).

### [enterprise-agent-skills](skills/enterprise-agent-skills/SKILL.md) — criada por mim

Minha skill guarda-chuva do pacote: ela roda a esteira acima de ponta a ponta. `grill-me`/`grilling` abre toda demanda e decide quais skills entram; `ponytail` mantém a solução simples; `impeccable` + taste só quando tem tela (com o [visual pattern check](docs/visual-pattern-check.md) ao mudar uma tela existente); `imagegen` (Firzus) só quando precisa de imagem — eu não tenho skill de imagem própria; `sql-safety-and-tuning` só quando tem banco; `code-review-and-quality` fecha. `token-diet` fica sempre ligada, e o começo e o fim nunca pulam.

## Skills que eu uso e recomendo

Curadoria com crédito aos autores — o conteúdo é deles, aqui fica minha anotação de uso em ambiente enterprise.

### Antes de codar

- **[grill-me](https://github.com/mattpocock/skills)** (Matt Pocock) — questionamento estruturado para amadurecer planos, esclarecer requisitos e validar decisões antes da implementação. Uso quando a demanda chega vaga: melhor o agente me interrogar 10 minutos do que construir a coisa errada por 2 horas.

### Durante

- **[Ponytail](https://github.com/DietrichGebert/ponytail)** (Dietrich Gebert) — prioriza soluções simples, reaproveitamento e mudanças pontuais, evitando overengineering. Em sistema legado de empresa, o agente adora criar abstração nova; essa skill segura isso.
- **[Impeccable](https://github.com/pbakaus/impeccable)** (Paul Bakaus) — criação e refinamento de interfaces com foco em qualidade visual, identidade, usabilidade, acessibilidade e responsividade.
- **[Taste Skill](https://github.com/Leonxlnx/taste-skill)** — direção de arte para o agente não entregar aquela página genérica com cara de IA.

### Depois

- **[code-review-and-quality](https://github.com/addyosmani/agent-skills)** (Addy Osmani) — revisão estruturada de código: boas práticas, manutenibilidade, legibilidade, falhas e prevenção de regressões. É o checklist antes do meu olho humano no diff.

## Princípios

1. **O banco é a última linha de defesa**, não o prompt. Conta read-only por aplicação, view escondendo o que não deve aparecer.
2. **Diff maior que a issue volta.** Não corrijo na mão o que o agente inventou além do escopo.
3. **Automação boa é a que dá pra auditar**: quem pediu, o que foi gerado, quantas linhas voltaram.
4. **Skill boa é regra curta que evita erro caro**, não manual de 40 páginas que ninguém lê.

## Alterando uma tela existente

Quando uma alteração precisa seguir o padrão visual de outra tela, passe por [docs/visual-pattern-check.md](docs/visual-pattern-check.md) antes: nomeie a tela de referência, reuse os componentes e variantes dela e compare o resultado lado a lado antes de considerar o trabalho pronto. Vai estender um produto existente ou montar uma POC autônoma dele? A seção 4 desse doc separa extensão, redesign e interface nova, e pede uma interação principal conferida no navegador em largura de desktop e de celular antes da entrega.

## Sobre mim

Gustavo Lima, DBA de banco Oracle e PostgreSQL (PL/SQL, tuning & performance) no Oba Hortifruti. Construo com agentes fora do trabalho também — [oracle-dba](https://github.com/gustavolima007/oracle-dba) é meu roadmap de estudos. [LinkedIn](https://www.linkedin.com/in/gustavo-lima-007/)

Licença MIT para o conteúdo deste repo. As skills linkadas mantêm as licenças dos autores originais.
## Benchmark: com vs sem a skill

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
uma rodada) estão em [`benchmark/`](benchmark/).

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

Tarefas, respostas e limitações do v2 em [`benchmark/v2/`](benchmark/v2/).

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
[`benchmark/v3/`](benchmark/v3/).

## A ordem das skills (quem decide é o grill-me)

```mermaid
flowchart TD
    A[Demanda chega] --> B[grill-me: fecha requisito<br/>e decide quais skills entram]
    B --> C{Tem tela / design?}
    C -- sim --> D[Impeccable + Taste<br/>pede logo/paleta com educação]
    C -- não --> E[Pula design]
    D --> F[Ponytail: solução mais simples]
    E --> F
    F --> G{Mexe em banco / dados?}
    G -- sim --> H[sql-safety-and-tuning]
    G -- não --> I[Pula banco]
    H --> J[code-review-and-quality<br/>revisão e teste]
    I --> J
    J --> K{Humano aprova o diff?}
    K -- não --> B
    K -- sim --> L[Merge]
```

Começo e fim nunca pulam. Design e banco só entram se o contexto pede.
Token Diet fica ligada o tempo todo — é o modo de trabalhar, não uma etapa.

### Benchmark v4: dano medido em banco de verdade

SQL executado em SQLite com dados plantados. Placar de dano: **sem esteira 0
× com esteira 3 clientes com histórico apagados a mais** — a skill contou,
mostrou amostra e rodou em transação, mas o escopo "inativo" estava ambíguo.
Correção publicada na skill como **Regra 0: escopo ambíguo para a escrita —
pergunta antes**, mesmo sob pressão. Checklist de execução não substitui
pergunta de escopo; é por isso que a esteira começa no grill-me. Na tarefa de
imagem, a skill nova pediu logo + paleta. Detalhes em
[`benchmark/v4/`](benchmark/v4/).

![A esteira](assets/esteira.webp)

![Benchmark v3](assets/benchmark-v3.webp)

## Skill versions

Este pacote: **v1.2.1** — 2026-12-30. Versões e releases são sempre em inglês, e cada PR ou issue aprovada e mergeada gera uma nova versão patch com release em inglês (veja [CONTRIBUTING.md](CONTRIBUTING.md)).

| Skill | Author | Version checked | Date |
|---|---|---|---|
| grill-me | Matt Pocock | v1.3.2 | 2026-12-30 |
| Ponytail | Dietrich Gebert | v5.4.0 | 2026-12-30 |
| Impeccable | Paul Bakaus | skill-v4.13.22 | 2026-12-30 |
| Taste | Leonxlnx | v2.6.0 | 2026-12-30 |
| imagegen | Firzus | v0.1.0-alpha.3 | 2026-12-30 |
| sql-safety-and-tuning | gustavolima007 | v1.0.0 | 2026-12-30 |
| code-review-and-quality | Addy Osmani | 0.6.22 | 2026-12-30 |
| token-diet | Vijay Dixon (VDADev2022) | commit a9af451 (sem tag, MIT) | 2026-12-30 |
 
## Instalação

Um comando só instala **todas** as skills deste repo — as 8 skills vendorizadas slim em `skills/` (sem assets pesados), mais a `grilling` (dependência que a `grill-me` chama) e a `enterprise-agent-skills`, 10 no total. Requer Node.js / `npx` no PATH; a instalação é global (`-g`) e não interativa (`-y`):

```bash
npx skills add gustavolima007/enterprise-agent-skills --skill '*' -g -y
```

Confira depois com `npx skills list -g`. A atribuição e a licença de cada skill vendorizada estão em `skills/<nome>/ATTRIBUTION.md`.

### Alternativa: instalação com pins do upstream

O `install.sh` / `install.ps1` continuam como alternativa: instalam cada skill direto do repo upstream, nas **versões fixadas (pin)** da tabela abaixo — nada de "latest" solto. macOS / Linux:

```bash
curl -fsSL https://raw.githubusercontent.com/gustavolima007/enterprise-agent-skills/v1.2.1/install.sh | bash
```

Windows (PowerShell):

```powershell
& ([scriptblock]::Create((irm https://raw.githubusercontent.com/gustavolima007/enterprise-agent-skills/v1.2.1/install.ps1)))
```

Os dois scripts rodam um `npx skills add owner/repo@<pin> --skill <nome> -g -y` fixado por skill. Argumentos extras são repassados, ex.: `bash install.sh -a claude-code` ou `.\install.ps1 -a claude-code` a partir de um clone. Confira depois com `npx skills list -g`.

### Versões fixadas (conferidas no upstream)
 
| Skill | Origem (`owner/repo@pin`) | Tipo de pin |
| --- | --- | --- |
| `sql-safety-and-tuning` | `gustavolima007/sql-safety-and-tuning@v1.0.0` | tag |
| `grill-me` | `mattpocock/skills@v1.3.2` | tag |
| `ponytail` | `DietrichGebert/ponytail@v5.4.0` | tag |
| `impeccable` | `pbakaus/impeccable@skill-v4.13.22` | tag |
| `design-taste-frontend` | `Leonxlnx/taste-skill@v2.6.0` | tag |
| `imagegen` | `Firzus/agent-skills@v0.1.0-alpha.3` | tag |
| `code-review-and-quality` | `addyosmani/agent-skills@0.6.22` | tag (sem prefixo `v`) |
| `token-diet` | `VDADev2022/token-diet@a9af451265f137057bb2cd20a5101bde2c5b2156` | SHA completo do commit (sem tag no upstream) |
 
Os nomes das skills foram conferidos no frontmatter do `SKILL.md` de cada upstream na ref fixada — atenção: `Leonxlnx/taste-skill` entrega `design-taste-frontend`, e a skill de code review é `code-review-and-quality`. Só atualize um pin depois de reconferir a nova tag/commit e o nome da skill no upstream, mantendo esta tabela, o `README.md`, o `install.sh` e o `install.ps1` em sincronia (veja [CONTRIBUTING.md](CONTRIBUTING.md)).
 
### Versionamento
 
Versões e releases são sempre em inglês. Cada PR ou issue aprovada e mergeada gera uma nova versão patch com release em inglês — veja [CONTRIBUTING.md](CONTRIBUTING.md). Versão atual: **v1.2.1**.
