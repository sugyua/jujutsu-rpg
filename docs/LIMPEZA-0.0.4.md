# Limpeza 0.0.4 — o que foi removido / não copiado do Card Collector

Data: 07/12/2026. Trabalho só local em `~/workspace/jujutsu-rpg-0.0.4/`.
Nada foi publicado no GitHub nem na loja.

O Card Collector é outro jogo (SwiftUI, coleção de cartas) que estava
misturado dentro do repositório do Jujutsu RPG. O lugar certo dele é o
repositório próprio sugyua/card-collector — a migração já estava prevista
em docs/STORE_MIGRATION.md no próprio repositório. Nada abaixo foi
copiado para a pasta da 0.0.4.

## Removido / não copiado

| Arquivo no repo | O que era | Por quê |
|---|---|---|
| `.github/workflows/card-collector-ios.yml` | Workflow que compila o Card Collector para iOS (Swift) | É build de outro jogo; não pertence ao Jujutsu RPG (Godot) |
| `.github/workflows/fix-published-ios-privacy.yml` | Workflow de reparo de metadados de privacidade de IPA publicado | Não copiado por instrução da tarefa. Atenção: o conteúdo dele repara o IPA do **Jujutsu RPG 0.0.1 → 0.0.2** (remover permissões vazias), não é código do Card Collector. A mesma limpeza já existe dentro de `native-ios.yml` (etapa que edita o Info.plist), então nada se perde. O coordenador decide se ele deve ser apagado ou mantido no repo |
| `card-collector/CardCollectorApp.swift` | Código-fonte do app Card Collector | É outro aplicativo; vai para o repositório próprio |
| `source.json` — objeto `Card Collector` | Entrada da loja: bundle `br.sugyua.cardcollector`, versões 0.0.2 (build 2) e 0.0.1 (build 1), com links para as releases card-collector-v0.0.2 e card-collector-v0.0.1 | A loja do Jujutsu RPG não deve oferecer outro jogo. A entrada foi apagada inteira; a entrada do Jujutsu RPG (0.0.1) foi mantida igual |

## Não copiado (fora do escopo, verificado limpo)

Estes arquivos existem no repo, não fazem parte dos itens 1–3 e por
isso não foram copiados para a pasta da 0.0.4. Verificado por leitura:
nenhum deles menciona Card Collector, exceto o último:

- `.github/workflows/audit-ios-permissions.yml` — limpo.
- `.github/workflows/publish-jujutsu-003.yml` — limpo.
- `.github/workflows/publish-jujutsu-ios.yml` — limpo.
- `.github/workflows/native-windows.yml` — limpo.
- `GAME_DESIGN.md` — limpo.
- `.gitignore` — limpo.
- `docs/STORE_MIGRATION.md` — menciona o Card Collector, mas só como
  o plano de migração dele para o repositório próprio (é o documento
  que previa esta limpeza). Não copiado; depois que a migração
  terminar, ele deve ser atualizado ou apagado no repo.

## O que NÃO dá para remover só com arquivos locais (pendente)

- Releases `card-collector-v0.0.1` e `card-collector-v0.0.2` no GitHub,
  neste repositório, com os IPAs do Card Collector. Apagar ou mover
  releases só no site do GitHub, com decisão do Marcio.
- Histórico do git: os arquivos do Card Collector continuam nos
  commits antigos. Apagar do histórico exigiria reescrever o repo —
  não fazer sem decisão explícita do Marcio.
- A `source.json` antiga (com o Card Collector) continua valendo na
  loja até a 0.0.4 ser aplicada no repo.

## Conferência

- Depois da limpeza, nenhum arquivo da pasta `~/workspace/jujutsu-rpg-0.0.4/`
  menciona Card Collector, exceto este documento e o registro curto da
  remoção em `CONTINUAR.md` e `CHANGELOG.md`.
- A entrada do Jujutsu RPG na `source.json` local foi mantida
  byte a byte igual à do repo (versão 0.0.1, mesmo link, mesmo tamanho
  22936068). Nenhum dado de versão 0.0.4 foi inventado nela: não existe
  IPA 0.0.4, então não há link nem tamanho para colocar.
