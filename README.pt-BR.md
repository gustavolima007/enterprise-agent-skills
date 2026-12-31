![enterprise-agent-skills](assets/banner.webp)

# enterprise-agent-skills

[English](README.md) | [Português (Brasil)](README.pt-BR.md)

[![Listed in Awesome Agent Skills](https://sagargupta.online/awesome-skills/badge.svg)](https://github.com/Sagargupta16/awesome-skills) [![Listed in Awesome AI Plugins](https://img.shields.io/badge/Listed_in-Awesome_AI_Plugins-blue?style=flat-square)](https://github.com/hashgraph-online/awesome-ai-plugins) [![HOL Registry](https://img.shields.io/endpoint?url=https%3A%2F%2Fhol.org%2Fapi%2Fregistry%2Fbadges%2Fplugin%3Fslug%3Dgustavolima007%252Fenterprise-agent-skills%26metric%3Dtrust)](https://hol.org/registry/plugins/gustavolima007%2Fenterprise-agent-skills)

Montando um sistema com agente de IA no time? Este é um conjunto curado e benchmarkado de skills que mantém o agente dentro dos guardrails enterprise — da primeira spec ao SQL de produção — sem frear o time.

**Para quem é:** devs e times entregando sistema de verdade (APIs, dados, ferramentas internas) com agente no loop. **O que resolve:** agente chutando requisito, pulando review, escrevendo SQL inseguro e queimando token — os quatro jeitos de sistema feito com agente quebrar em produção.

## Instalação

```bash
npx skills add gustavolima007/enterprise-agent-skills --skill "*" -g -y
```

Alternativa pinada e reproduzível: `./install.sh` (Linux/macOS) ou `.\install.ps1` (Windows) — instala as versões exatas da tabela abaixo.

## As skills, por autor

| Skill | Author | Version checked | Date |
|---|---|---|---|
| grill-me | Matt Pocock | v1.3.2 | 2026-12-30 |
| Ponytail | Dietrich Gebert | v5.4.0 | 2026-12-30 |
| Impeccable | Paul Bakaus | skill-v4.13.22 | 2026-12-30 |
| Taste | Leonxlnx | v2.6.0 | 2026-12-30 |
| imagegen | Firzus | v0.1.0-alpha.3 | 2026-12-30 |
| sql-safety-and-tuning | gustavolima007 | v1.2.12 | 2026-12-31 |
| code-review-and-quality | Addy Osmani | 0.6.22 | 2026-12-30 |
| token-diet | Vijay Dixon (VDADev2022) | commit a9af451 (sem tag, MIT) | 2026-12-30 |

## Um fluxo

![O pipeline](assets/esteira.webp)

```text
grill-me (spec) -> enterprise-agent-skills (guardrails) -> impeccable / taste-skill (UI)
  -> sql-safety-and-tuning (dados) -> code-review-and-quality (review) -> token-diet (custo)
```

Um pipeline, cada skill com um trabalho: clarear antes de codar, construir dentro das regras, revisar antes do merge, e manter SQL e custo de token sob controle o caminho todo.

## O que cada skill faz

- **grill-me** — interroga a spec antes de qualquer código: escopo, casos de borda, o que é pronto.
- **enterprise-agent-skills** — os guardrails guarda-chuva: arquitetura, segurança e regras de entrega do time.
- **Ponytail** — mantém a solução do tamanho do problema; nada de abstração especulativa.
- **Impeccable + Taste** — barra de qualidade de UI: layout, tipografia e acabamento que um revisor aceita.
- **imagegen** — gera os assets visuais que o produto precisa, no briefing.
- **sql-safety-and-tuning** — SQL de produção sem acidente: filtro provado, tuning que preserva resultado, lock planejado.
- **code-review-and-quality** — checklist de review antes do merge: corretude, testes, risco.
- **token-diet** — corta custo de token sem cortar contexto que importa.

**Quando usar o conjunto:** sistema novo, feature com usuário real, ou dado que você não pode perder. **Quando pular:** protótipo descartável que ninguém vai manter.

## Benchmarks

![Benchmark v1.2.4](assets/benchmark-v124.webp)

- **Tarefas-armadilha:** em 10 tarefas de escopo ambíguo, o guardrail empatou com a baseline forte **10/10 vs 10/10** — e ganhou no processo: perguntou antes de escrever, sempre.
- **Modelo mais fraco, ganho grande:** checklist **11/16 -> 16/16** e tuning SQL **4/6 -> 6/6** com as skills, por **+8,6% de tokens**.
- **Skill SQL sozinha:** **100% (8/8) em 3 modelos** vs 75-87,5% sem (+16,7 pp); **137.129 linhas** migradas com **0 erros**.

Método completo, tabelas e execuções brutas: [benchmark/README.pt-BR.md](benchmark/README.pt-BR.md) · [benchmark/v2](benchmark/v2/) · [benchmark/v3](benchmark/v3/) · [benchmark/v4](benchmark/v4/)

- **Tela (v1.2.4):** qualidade da tela **1,5/5 -> 5/5** com o conjunto (Impeccable + Taste no fluxo).
- **Banco (v1.2.0):** checklist **16/18 -> 18/18**; Instacart **-99,99%** (20.350,3 ms -> 1,35 ms).

### Tarefas do benchmark (ficam aqui para comparar futuros)

- **Tela:** montar a tela do produto a partir de briefing curto; nota /5 em layout, hierarquia e acabamento.
- **Armadilhas (10):** pedidos de escopo ambíguo em que o certo é perguntar antes de escrever.
- **Checklist + tuning:** checklist enterprise (16 itens) e conjunto de tuning SQL (6) em modelo mais fraco.
- **SQL T1-T10:** excluir clientes inativos, +10% pedidos pendentes (SP), expurgar cancelados antigos, relatório de clientes ativos, banner na empresa, tuning de relatório lento, fechamento do mês, clientes duplicados, atualização da tabela de preços, anonimização LGPD.

## Adapte para sua empresa

Faça fork e edite só a camada da empresa: stack, nomenclatura, barra de review e regras de dados em `skills/enterprise-agent-skills/`. Mantenha as skills upstream pinadas (tabela acima) e rode `./install.sh` a cada bump — suas regras continuam suas, atualização continua a um comando.

## Versões

- **v1.2.16** — sql-safety-and-tuning v1.2.12: custo do rollback avaliado antes de encerrar bloqueador idle/ativo; contagem de cada lote conferida contra sua fatia.
- **v1.2.15** — sql-safety-and-tuning v1.2.11: modo incidente (bloqueador primeiro, cancelar antes de matar) e padrão reproduzível de benchmark no upstream; sem nova execução.
- **v1.2.14** — enterprise-agent-skills: checklist de pré-submissão em `references/` (escopo, diff, tela, sintaxe e segurança de banco, revisão, entrega); a SKILL.md aponta para ela.
- **v1.2.13** — sql-safety-and-tuning v1.2.10: restauração do lock timeout corrigida (só a espera infinita é apertada e restaurada).
- **v1.2.12** — sql-safety-and-tuning v1.2.9: template T-SQL válido, equivalência provada por comparação completa nos dois sentidos, upsert no MySQL sem conflict target.
- **v1.2.11** — sql-safety-and-tuning v1.2.8: identidade aprovada de servidor/banco congelada na Fase A e revalidada no início de cada lote da Fase B; mudança de contexto ou reconexão aborta.
- **v1.2.10** — sql-safety-and-tuning v1.2.7: guarda de estado de transação (`@@TRANCOUNT` + implicit transactions) repetida no início de cada batch da Phase B, antes de session settings ou `BEGIN TRAN`.
- **v1.2.5** — READMEs EN/PT enxutos (~150 linhas), badges mantidas, benchmark detalhado movido para [benchmark/README.pt-BR.md](benchmark/README.pt-BR.md), pin do sql-safety-and-tuning atualizado para v1.2.1.
- **v1.2.4** — release anterior do pacote.
- **v1.2.3** — alinhamento de metadados do plugin.

Curadoria e manutenção de **Gustavo Lima** ([@gustavolima007](https://github.com/gustavolima007)). Autores das skills creditados na tabela acima; cada skill mantém sua licença.

## Reconhecimentos

- [sickn33](https://github.com/sickn33) e [agentic-awesome-skills](https://github.com/sickn33/agentic-awesome-skills) — por integrar a `sql-safety-and-tuning` à coleção.
- [Ponytail](https://github.com/DietrichGebert/ponytail), de [Dietrich Gebert](https://github.com/DietrichGebert) — a influência simple-first por trás da etapa de código deste pipeline.

## Licença

MIT para este pacote — ver [LICENSE](LICENSE). Skills de terceiros mantêm as licenças originais.
