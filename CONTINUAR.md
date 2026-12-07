# Ponto de retomada — 07/12/2026

Leia este arquivo primeiro ao continuar em outro chat, Codex ou Claude. O repositório oficial é https://github.com/sugyua/jujutsu-rpg (main, público). Autor/conta: sugyua. Versão atual: 0.0.5, protótipo técnico. Este documento registra decisões e estado verificado; não representa todas as funcionalidades prontas.

> A 0.0.5 existe SÓ no código, local, nesta pasta. Nada foi publicado
> no GitHub nem na loja. Não há IPA 0.0.5, e a versão só está provada
> depois de um run verde no GitHub Actions + teste no iPhone.
> A 0.0.4 foi publicada na loja em 07/12/2026 (release
> jujutsu-rpg-v0.0.4, IPA 23.001.092 bytes, build passou no run #7).

## Gráficos melhorados 0.0.5 — pixel art completa
- 13 sprites originais 48×48 em `art/`: herói, 6 inimigos (tipos 0–5), 2 chefões e 4 NPCs (gojo, takuma, nanami, aoi). Os 3 inimigos e 4 NPCs que ainda eram desenho geométrico ganharam arte própria; os 6 sprites da 0.0.4 foram refeitos com mais detalhe. Detalhe em docs/ARTE.md.
- Barra de vida do inimigo e do chefe subiu para y −32: não cobre mais o sprite (antes cobria 6 px do inimigo e 1 px do chefe).
- Nenhum personagem ficou geométrico — só chão, paredes, portais, acampamento, loot e botões de toque continuam geométricos.
- Versão alinhada em 0.0.5 (build 5) em VERSION, project.godot, export_presets.cfg, README.md, CONTINUAR.md, CHANGELOG.md, workflow, HUD da arena e docs/IOS_TEST.md. O workflow agora também dispara com alteração em `art/**` (antes, só código/scene/teste/preset/workflow disparavam).

## Requisitos do usuário — preservar
- Action RPG clássico inspirado o mais próximo possível na jogabilidade de Destinia da Gamevil, em pixel art 2D, combate em tempo real e visão superior. Não transformar em arena ou jogo de luta.
- Yuji Itadori protagonista fixo; universo Jujutsu Kaisen. Três categorias: espíritos amaldiçoados, usuários de maldições, feiticeiros hostis. Graus de dificuldade independentes.
- Loot, experiência, níveis, atributos, feitiços (equivalentes a magias), ouro, poções, equipamentos, comerciantes, exploração/farm, missões, fabricação e aprimoramento. Planejar campanha offline, sem anúncios ou monetização obrigatória.
- Windows nativo e iOS nativo, mesmo código. iPhone First: testar primeiro no iPhone porque é onde o usuário pretende jogar mais. **Não criar versão web, PWA, WebView, WASM ou jogo no navegador.**
- Controller First: DualSense no PC, GameSir X5 Lite no iPhone; jogo inteiro navegável pelo controle, paisagem, sem botões touch permanentes. Manter familiaridade com o Destinia.
- Mesmo save no Google Drive, conta Google, cópia local offline, backup e resolução de conflitos sem sobrescrita silenciosa. Autenticação pode exigir navegador do sistema; isso não é uma versão web.
- Atualizar e renovar assinatura diretamente no iPhone, sem computador ligado/próximo e sem repetir iLoader. Preferência técnica SideStore; AltStore Classic com Remote AltServer é alternativa a validar. Fonte personalizada prevista, não publicada com aplicativo ainda.

## Arquitetura e origem
- Godot 4.4.1/GDScript escolhido para o protótipo nativo, sem emulação ARM32. iOS Mobile/Metal, arm64, alvo inicial iOS 16+, paisagem; Windows GL Compatibility. Meta de 60 FPS, não medida.
- Projetos de referência: sugyua/destinia (Windows C++/SDL2, common/), branch codex/ios-056-deep-telemetry-b31-20261116 commit 5d3c232e02bf5a1748f4d3a58c5c27e987d36f56 (iOS nativo diagnóstico Build 31), sugyua/Destinia_iOS_Builds (pipeline privado). Ignorar web/ e sugyua/Destinia_IOS com WKWebView.
- Destinia usa biblioteca Android compilada e emulada, não código-fonte completo do motor. Reaproveitar regras, testes, controles e experiência técnica, não copiar binários/assets proprietários. O APK original 1.0.6 foi anexado ao chat anterior; não está no novo repo e não é dependência do projeto. Não pressupor acesso ao anexo em outro chat.
- Referências: common/progression.h (curva XP), common/player_controls.h, common/loot_economy.h, common/safe_save.h. A lógica do novo jogo foi escrita em GDScript, não um port integral dos módulos C++.

## Estado implementado
- project.godot, scenes/arena.tscn, scripts/arena.gd: mapa de treinamento, câmera, colisões, inimigos de três tipos com respawn, combate básico/pesado, dash, Black Flash por timing, Punho Divergente e Reforço, coleta de loot, HUD e menus; gráficos geométricos provisórios.
- scripts/rpg.gd: XP, cap 20, 3 pontos de atributo e 1 de habilidade/nível, cinco atributos, seis raridades, luvas equipáveis, bolsa 40, ouro, poções, compra/venda. Valores provisórios.
- scripts/controls.gd: InputMap, gamepad e teclado de diagnóstico. Mapeamento real do protótipo: A/Cruz ataque, X/Quadrado pesado, B/Círculo esquiva/voltar, Y/Triângulo bolsa/comércio, LB/L1 HP, RB/R1 EA, RS esquerda/direita dois feitiços, Menu/Options pausa, View/Create save quando reconhecido. O mapeamento anterior de quatro habilidades nos gatilhos é proposta superada para esta demo.
- scripts/save_store.gd: JSON local versão 1, arquivo temporário, validação e backup. Autosave 15 s durante jogo. Google Drive ainda não implementado.
- tests/test_rpg.gd: testes de progressão, loot, economia, equipamento, save e recuperação do backup.
- export_presets.cfg: Windows e iOS; bundle ID br.sugyua.jujutsurpg, team ID placeholder 0000000000, geração de Xcode sem assinatura. Não contém segredos. Ícone 1024x1024 agora registrado no preset (`res://ios-test-icon.png`, gerado pelo workflow antes da exportação).
- .github/workflows/native-ios.yml: prioridade automática em alterações de código, macOS/Xcode, teste, exportação e tentativa de IPA unsigned; native-windows.yml agora manual.
- source.json: fonte SideStore/AltStore. Só o Jujutsu RPG está listado (0.0.1). A entrada do Card Collector foi removida na 0.0.4 (ver docs/LIMPEZA-0.0.4.md).

## Limpeza 0.0.4 — Card Collector fora do repositório
- O Card Collector (outro jogo, SwiftUI) estava misturado neste repositório: código em `card-collector/`, workflows próprios e entrada na `source.json`. Isso foi removido. Detalhe completo em docs/LIMPEZA-0.0.4.md.
- O destino certo do Card Collector é o repositório próprio sugyua/card-collector, conforme docs/STORE_MIGRATION.md já previa. Não reintroduzir esses arquivos aqui.
- As releases card-collector-v0.0.1 e card-collector-v0.0.2 continuam existindo no GitHub neste repositório; apagar ou mover releases só no site do GitHub, com decisão do Marcio — não dá para fazer só com arquivos locais.

## Falha da exportação iOS em 02/12/2026 — causa encontrada, correção no código
- Windows: run 46881566809, commit 452598f, conclusão success. https://github.com/sugyua/jujutsu-rpg/actions/runs/46881566809 . Não comprova teste físico, nem build da revisão iOS mais recente.
- iOS: run 46883054864, commit 5ea414c, conclusão failure. https://github.com/sugyua/jujutsu-rpg/actions/runs/46883054864 . Job 143466899969. Instalação Godot/templates e etapa de importação/testes/smoke passaram; log 'RPG tests: 0 failures'. O erro de JSON 'broken' é provocado pelo teste de recuperação de backup. Etapa 'Generate native Xcode project' falhou com 'Cannot export project with preset \"iOS\" due to configuration errors:' sem detalhes adicionais no log consultado; Xcode build e upload foram pulados.
- Causa raiz (verificada em 07/12/2026, lendo o código-fonte do exportador iOS do Godot 4.4.1 e o `project.godot` do commit 5ea414c): naquele commit o `project.godot` NÃO tinha a linha `textures/vram_compression/import_etc2_astc=true`. O exportador iOS invalida o preset quando essa opção está desligada, mas não escreve nenhuma mensagem de erro — por isso o log veio em branco. É o mesmo defeito silencioso documentado no Godot (issue godotengine/godot#119895, para Android; o código do iOS tem o mesmo trecho sem mensagem).
- A correção entrou depois de 02/12: o `project.godot` atual já tem `textures/vram_compression/import_etc2_astc=true`, e a 0.0.3 gerou IPA validado (ver abaixo). Na 0.0.4 foi acrescentada uma trava no workflow (`native-ios.yml`, etapa de pre-flight): o build falha logo, com mensagem clara, se essa opção, o Team ID, o bundle ID, o ícone ou os templates estiverem faltando — em vez de falhar em silêncio na exportação.
- Atenção: a correção da 0.0.4 NÃO está provada. Só um run verde do Actions + instalação e teste no iPhone provam que a exportação funciona nesta versão. Não anunciar compilação iOS pronta antes disso.
- Nenhuma release 0.0.4 publicada. Nenhum IPA 0.0.4 confirmado, instalado ou testado fisicamente. Sem validação física de DualSense/GameSir. Não anunciar compilação iOS pronta.

## Versões publicadas e loja
- Release jujutsu-rpg-v0.0.3 publicada em 2026-12-04T01:48:03Z, com `JujutsuRPG-iOS-0.0.3-unsigned.ipa` (22.940.376 bytes) e SHA256SUMS.txt. IPA validado (commit 7cfede6). Release jujutsu-rpg-v0.0.2 (correção de privacidade) também existe.
- Release jujutsu-rpg-v0.0.4 publicada em 2026-12-07, com `JujutsuRPG-iOS-0.0.4-unsigned.ipa` (23.001.092 bytes, SHA256 cc6f123a...) e SHA256SUMS.txt. Build passou no run #7 (47895313892, merge 3886472).
- Mesmo assim, a `source.json` do repositório continua oferecendo só a 0.0.1 do Jujutsu RPG. A loja Sugyua Store (repo sugyua/sugyua-store) oferece a 0.0.4 no topo, com a 0.0.3 abaixo. Promover a 0.0.5 na loja é decisão do Marcio, depois de build validado; não colocar versão nova na `source.json` sem IPA validado e acessível. Não inserir URL fictícia nem link temporário de Actions como download permanente.
- Fonte: https://raw.githubusercontent.com/sugyua/jujutsu-rpg/main/source.json . Não confundir artefato temporário de Actions com URL estável de download.

## Bagunça de versões corrigida na 0.0.4
- Antes da 0.0.4 cada arquivo dizia uma versão diferente: `VERSION` dizia 0.0.1, `CONTINUAR.md` dizia 0.0.1, `CHANGELOG.md` só ia até 0.0.1, enquanto `project.godot` e `export_presets.cfg` já estavam em 0.0.3 e a `source.json` oferecia 0.0.1. Na 0.0.4 tudo foi alinhado: `VERSION`, `project.godot`, `export_presets.cfg`, `README.md`, `CONTINUAR.md`, `CHANGELOG.md` e o workflow dizem 0.0.4 (build 4).
- O commit 7d651d6 tem na mensagem "atualizar README para 0.3.0" por engano; a versão certa era 0.0.3. O conteúdo do README estava certo (0.0.3). Registrado aqui para não confundir.

## Próxima sessão — ordem de trabalho
1. Rodar o workflow Native iPhone prototype no GitHub Actions com a 0.0.5 e conferir o run: pre-flight, exportação do projeto Xcode, build arm64 e IPA. Se falhar, ler o `export.log` do artefato de logs antes de mexer no código.
2. Gerar IPA arm64 nativo unsigned, verificar Payload/app, executável, Info.plist, SHA-256 e instalar pessoalmente no iPhone pelo SideStore. Manter bundle ID efetivo e conta nas atualizações; preservar save. Validar fluxo sem PC ligado.
3. Executar checklist físico docs/IOS_TEST.md, GameSir, menus, safe area, pausa/retomada, save, estabilidade e FPS. Corrigir defeitos antes de expandir conteúdo.
4. Definir distribuição pessoal/privada compatível com SideStore ou autorizada; somente após ter IPA validado, configurar fonte com URL direta estável, ícone original, versão/build/tamanho reais. Não publicar sem revisão de direitos. Não usar tokens públicos. Automatizar promoção de builds aprovados, não publicar cada commit.
5. Implementar cross-save Google Drive cedo: projeto Cloud, Drive API, OAuth desktop/iOS, appDataFolder, tokens seguros, fila offline, revisão e conflitos; testar ida e volta PC/iPhone.
6. Evoluir combate, sprites/animações originais, inventário multi-slot, quatro feitiços, missões, mapas, chefões, fabricação. Meta demo: 3 mapas, 6 tipos de inimigos, 2 chefões, 8 feitiços, 50 itens e nível 20 (proposta). Campanha maior depois; nível 100 proposto.
7. Manter Windows funcional e testes de regressão. Atualizar documentação, changelog, commits e este ponto de retomada.

## Leitura e histórico
- GAME_DESIGN.md: requisitos completos e propostas de campanha/progressão.
- README.md: execução e controles atuais.
- docs/IOS_TEST.md: instalação, checklist e distribuição.
- docs/LIMPEZA-0.0.4.md: o que foi removido do Card Collector e por quê.
- CHANGELOG.md: alterações por versão.
- Commits: 823c6c2 design inicial; 7af19aa cross-save; dc6ef71 controles; d3923ae RPG clássico; 14aad45 excluir Web; 3ec528d código protótipo; 452598f CI Windows; 5ea414c iPhone First; 7337ef1 fonte e SideStore; 290b563 controles multitouch 0.0.3; b423b0a IPA corrigido sem permissões vazias; 7cfede6 publicação da 0.0.3 validada; 7d651d6 README 0.0.3 (mensagem com "0.3.0" por engano).
- A 0.0.4 (07/12/2026) foi publicada na loja (release jujutsu-rpg-v0.0.4, IPA 23.001.092 bytes). A 0.0.5 (07/12/2026) está só local, nesta pasta: gráficos melhorados, sem commit nem publicação ainda.
- Este checkpoint não altera código, saves, repositórios Destinia ou credenciais. Projeto de fã não oficial; distribuição de conteúdo protegido requer permissões aplicáveis.
