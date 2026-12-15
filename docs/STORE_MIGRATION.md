# Separação da Sugyua Store

Objetivo: separar os pipelines e manter todos os downloads já publicados funcionando.

## Repositórios de destino
- sugyua/jujutsu-rpg: RPG Godot e seus workflows nativos.
- sugyua/card-collector: projeto SwiftUI, workflow iOS e futuras releases.
- sugyua/sugyua-store: catálogo source.json (sem código de jogos); público somente para leitura pelo SideStore.
- sugyua/Destinia_iOS_Builds: permanece privado.

## Migração segura
1. Criar os dois novos repositórios, sem alterar visibilidade de nenhum repositório existente.
2. Copiar card-collector/ e .github/workflows/card-collector-ios.yml para card-collector. Adaptar a publicação para que o workflow publique IPA/ícone/checksum no próprio repositório, sem escrever source.json local. Manter bundle ID br.sugyua.cardcollector, preservar versões 0.0.1/0.0.2 e usar 0.0.3 para a primeira nova compilação.
3. Copiar source.json atual para sugyua-store, mantendo todos os URLs de releases antigos válidos. Não mover nem excluir as releases existentes.
4. Testar o novo endereço raw do catálogo no SideStore e conferir os downloads, inclusive do RPG. Atualizar o catálogo central somente depois de validar cada nova release. Não usar tokens públicos; se automatizar atualizações entre repos, usar credencial de escopo mínimo armazenada como secret.
5. Depois da validação, desativar o workflow antigo do Card Collector no repositório jujutsu-rpg e retirar a cópia do código de lá, mantendo o histórico e as releases. Manter source.json antigo como catálogo de compatibilidade até a migração do iPhone.
6. Destinia: preservar release privada Build 31; não transformar o repositório em público. Hospedagem de IPA para instalação direta depende de URL direta verificada e distribuição autorizada.

Estado (atualizado em 15/12/2026, JUJ-6): migração executada — `sugyua/card-collector` e `sugyua/sugyua-store` existem, o código do Card Collector saiu deste repositório na limpeza da 0.0.4 e as releases dele saem do repo próprio desde a 0.0.3. Pendente só a confirmação no aparelho para aposentar o `source.json` local de compatibilidade e decidir o destino das releases antigas `card-collector-v0.0.1/v0.0.2` daqui. Ver `docs/juj-6-duplicacao-card-collector-2026-12-15.md`. Não remover arquivos ou releases antes de confirmar o novo catálogo no aparelho.
