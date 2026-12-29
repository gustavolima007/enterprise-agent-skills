# Enterprise Agent Skills

**Agente sem regra em banco de produção é incidente esperando acontecer.**

Sou DBA Oracle e trabalho com agentes de IA em equipe no dia a dia. Este repositório é minha curadoria de skills que eu realmente uso no trabalho — com anotação de quando cada uma entra no fluxo, e não só uma lista de links. A skill de SQL seguro é minha, escrita a partir do que vejo em produção.

## Como fica o desenvolvimento

```mermaid
flowchart LR
    A[Demanda] --> B[grill-me<br/>amarrar requisitos]
    B --> C[Issue fechada<br/>critério de aceite]
    C --> D[Agente implementa<br/>ponytail: solução simples]
    D --> E{Mexe em banco?}
    E -->|sim| F[sql-safety-and-tuning<br/>contar linhas, amostra, esperado]
    E -->|não| G[code-review-and-quality]
    F --> G
    G --> H[Humano revisa o diff]
    H -->|aprovado| I[Merge]
    H -->|diff maior que a issue| C
```

```mermaid
flowchart TD
    subgraph Antes[Antes de codar]
        G1[grill-me]
    end
    subgraph Durante[Durante]
        P1[ponytail]
        S1[sql-safety-and-tuning]
        I1[Impeccable / Taste Skill]
    end
    subgraph Depois[Depois]
        R1[code-review-and-quality]
    end
    Antes --> Durante --> Depois
```

A regra que amarra tudo: **tarefa pequena, limite claro, revisão humana**. O agente escreve, eu reviso o diff, e o merge é sempre decisão de uma pessoa. Fila overnight sem revisão vira bagunça — aprendi do jeito difícil.

## Instalar

```bash
npx skills add gustavolima007/enterprise-agent-skills
```

## Minha skill

### [sql-safety-and-tuning](skills/sql-safety-and-tuning/SKILL.md) — criada por mim

Escrita segura em banco e tuning sem mudar o resultado. Sem `WHERE` não roda; antes de escrever, contar as linhas com o mesmo predicado, olhar uma amostra e declarar quantas linhas espera afetar. Tuning que muda o resultado não é tuning, é bug com performance.

Nasceu do meu trabalho como DBA: a maioria dos incidentes de banco não é exótica, é um `UPDATE` sem `WHERE` ou um tuning que duplicou linha em join. Também contribuí ela para o [caiolombello/skills](https://github.com/caiolombello/skills/pull/23).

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

## Sobre mim

Gustavo Lima, DBA Oracle (PL/SQL, tuning & performance) no Oba Hortifruti. Construo com agentes fora do trabalho também — [oracle-dba](https://github.com/gustavolima007/oracle-dba) é meu roadmap de estudos. [LinkedIn](https://www.linkedin.com/in/gustavo-lima-007/)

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
