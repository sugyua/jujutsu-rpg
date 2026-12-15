# JUJ-8 — Lint/format GDScript (gdtoolkit + CI)

Data: 2026-12-15. Tarefa do backlog: "lint verde ou exceções
justificadas; config e reformatação em PRs separados" (dep: JUJ-3,
concluída). A **PR 1 (config + CI)** foi a #11; a reformatação veio na PR 2,
separada, como manda o aceite, para o diff mecânico não esconder a
decisão de configuração.

## Medição antes (gdtoolkit 4.8.0, regras padrão)

`gdlint scripts tests` sobre os 14 arquivos `.gd`
(12 em `scripts/`, 2 em `tests/`): **73 problemas**.

| Regra | Ocorrências | Onde |
|---|---|---|
| `max-line-length` (>100) | 59 | arena 20, cloud_save 14, maps 13, rpg 6, spells 5, pixel_art 1 |
| `class-definitions-order` | 7 | arena 3 (consts após vars), cloud_save 4 (sinais/enum após consts) |
| `max-returns` (>6) | 5 | `valid` (rpg), `status_text`/`sync_now`/`resolve_conflict`/`_upload_to_drive` (cloud_save) |
| `max-public-methods` (>20) | 2 | arena e cloud_save |

Nenhum problema de nomeação, variável não usada, `pass` desnecessário
etc.: fora dessas quatro regras, o código já passa no padrão.

`gdformat --check scripts tests`: **14/14 arquivos seriam
reformatados** (o estilo atual é compacto, sem espaços ao redor de
`=` em vários pontos). Por isso a conferência de formato ainda não
entra no CI: ela entra junto com a PR de reformatação.

## Configuração adotada (`gdlintrc` na raiz)

Todas as regras padrão valem, exceto quatro desativadas com motivo:

- `max-line-length` e `class-definitions-order` — **temporárias**.
  A PR de reformatação (`gdformat` nos 14 arquivos) derruba as linhas
  longas de 59 para 4 e a ordem de definições se corrige movendo
  consts/sinais; nessa PR as duas regras voltam a valer.
- `max-public-methods` e `max-returns` — **estruturais**. `arena.gd`
  (932 linhas) e `cloud_save.gd` (848 linhas) são módulos grandes por
  desenho atual do jogo; fatiá-los é refatoração própria, com teste
  em aparelho, não trabalho de lint. As funções com muitos `return`
  são máquinas de estado/erro (`sync_now`, `resolve_conflict`), onde
  retorno antecipado é o padrão legível. Revisitar se esses arquivos
  forem fatiados um dia.

## CI

Job `lint` novo em `.github/workflows/validar.yml` (mesmos gatilhos
do JUJ-3: PR e push na `main`), sem Godot: Python 3.12,
`pip install 'gdtoolkit==4.8.0'` (fixado, para o lint não mudar
sozinho) e `gdlint scripts tests`. Permissões continuam só
`contents: read`; nenhum segredo envolvido.

## Provas locais

- Com o `gdlintrc`: `gdlint scripts tests` → `Success: no problems
  found` (exit 0).
- Prova negativa: arquivo temporário com variável não usada →
  `unused-variable`, exit 1 (removido em seguida). O lint reprova de
  verdade; não é um job decorativo.
- Sem o `gdlintrc`, os mesmos comandos reproduzem os 73 problemas da
  tabela acima.

## Próximo passo (PR 2, separada)

1. `gdformat scripts tests` (14 arquivos, diff só mecânico).
2. Corrigir as 4 linhas >100 que sobram e a ordem de definições.
3. Reativar `max-line-length` e `class-definitions-order` no
   `gdlintrc` e adicionar `gdformat --check scripts tests` ao job.
4. Validar com o job `validar` existente (import, testes de lógica e
   smoke headless) antes do merge.

## PR 2 — reformatação (conclusão da JUJ-8)

- `gdformat scripts tests` nos 14 arquivos (diff mecânico:
  espaçamento, quebra de linhas longas, linhas em branco entre
  funções).
- Correções manuais mínimas para reativar as regras temporárias:
  consts de toque do `arena.gd` movidas para junto das outras consts;
  sinais/enum do `cloud_save.gd` antes dos preloads; 4 strings longas
  divididas por concatenação com texto final idêntico (3 descrições
  em `spells.gd` e a query OAuth em `cloud_save.gd` — nesta, a
  divisão exigiu variável intermediária para o operador `%` continuar
  valendo para a query inteira).
- `gdlintrc` final: `max-line-length` e `class-definitions-order`
  reativadas; restam desativadas só `max-public-methods` e
  `max-returns` (estruturais, acima) e `max-file-lines` elevado para
  1200, porque o `arena.gd` formatado tem 1184 linhas (era 932
  compactas) — teto justo: crescer além disso exige fatiar.
- CI: job `lint` ganhou `gdformat --check scripts tests`.
- Conferência de equivalência: literais de string e números de cada
  arquivo comparados antes/depois — só mudaram as 4 strings divididas
  de propósito, com concatenação idêntica ao original. O job
  `validar` (import, testes de lógica, smoke headless) é a prova de
  comportamento.
