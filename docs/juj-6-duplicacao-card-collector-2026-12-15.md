# JUJ-6 — Duplicação do Card Collector: estado e fonte única

Data: 15/12/2026. Verificação somente leitura das árvores `main` dos dois
repositórios, das releases e das menções no código. **Nenhuma deleção
neste PR** — itens que exigem apagar algo ficam como decisão do Marcio.

## Conclusão curta

A duplicação de **código já foi resolvida** na limpeza da 0.0.4
(`docs/LIMPEZA-0.0.4.md`): não há mais código, workflow nem entrada de
loja do Card Collector neste repositório. O que resta é histórico
(menções em documentos, releases antigas e commits antigos) e um
`source.json` de compatibilidade parado na versão 0.0.1 do RPG.

**Fonte única recomendada (já é a prática):** `sugyua/card-collector`
para tudo do Card Collector; `sugyua/jujutsu-rpg` só para o RPG;
`sugyua/sugyua-store` para o catálogo da loja. Não reintroduzir arquivos
do Card Collector aqui — regra já registrada no `AGENTS.md`.

## Tabela comparativa (main em 15/12/2026)

| Item | jujutsu-rpg | card-collector |
|---|---|---|
| Produto | Action RPG 2D (Godot 4.4.1) | Colecionador de cartas (SwiftUI iOS) |
| Versão atual | 0.0.5 (`VERSION`) | 0.1.6, build 16 (README) |
| Arquivos na main | 64 (345.478 bytes) | 283 (71.476.245 bytes, quase tudo arte das cartas) |
| Código do Card Collector | **nenhum** (sem `card-collector/`, sem workflow `card-collector-ios.yml`) | `card-collector/CardCollectorApp.swift` + `CardArt/` |
| Menções a "Card Collector" | 12 arquivos, todos documentos/histórico (README, CHANGELOG, CONTINUAR, AGENTS, THIRD_PARTY, relatórios e docs de migração/limpeza) | é o próprio produto |
| Releases | 7: `jujutsu-rpg-v0.0.1`…`v0.0.5` + **`card-collector-v0.0.1` e `v0.0.2` antigas** | 14: `card-collector-v0.0.3`…`v0.1.6` |
| `source.json` local | catálogo antigo só com Jujutsu RPG 0.0.1 (compatibilidade) | sem catálogo próprio; loja é o `sugyua-store` |
| CI | `validar.yml` (Godot headless) + builds nativos | `ci.yml` de build sem assinatura em PR (CAR-5) + workflows de versão |

## O que ainda está duplicado ou pendente

1. **Releases `card-collector-v0.0.1`/`v0.0.2` neste repositório** —
   IPAs antigos do outro jogo. Apagar/mover é decisão do Marcio
   (recomendado: manter por ora; são o histórico das duas primeiras
   versões e links antigos podem apontar para elas — custo de manter é
   só confusão, não tamanho da árvore).
2. **Histórico do git** — os arquivos do Card Collector continuam nos
   commits antigos. Reescrever histórico: **não recomendado** (quebra
   clones e links; o ganho é cosmético num repo de 345 KB de árvore).
3. **`source.json` deste repo parado na 0.0.1** — é o catálogo de
   compatibilidade previsto em `docs/STORE_MIGRATION.md` (passo 5).
   Atualizar ou aposentar depende de confirmar no iPhone que o
   SideStore já usa o catálogo do `sugyua-store` — decisão do Marcio,
   fora deste PR (não mexer na loja sem autorização pontual).
4. **`docs/STORE_MIGRATION.md` diz "migração ainda não executada"** —
   desatualizado: os repositórios existem, o código saiu daqui e o
   Card Collector publica no repo próprio desde a 0.0.3. Este PR marca
   o estado real no documento, sem apagar o plano.

## Recomendação

- **Opção A (recomendada):** declarar a fonte única como acima, manter
  releases antigas e histórico, e só aposentar o `source.json` local
  depois da confirmação no aparelho. Custo zero, nenhum risco.
- **Opção B:** apagar as releases `card-collector-v0.0.1/v0.0.2` daqui.
  Limpa a lista, mas quebra qualquer link antigo para esses IPAs.
- **Opção C:** reescrever o histórico para expurgar o Card Collector.
  Não recomendada: destrutiva, quebra hashes/clones, ganho cosmético.

Nada foi apagado ou movido por esta tarefa.
