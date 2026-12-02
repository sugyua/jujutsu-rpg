# Ponto de retomada — 02/12/2026

Leia este arquivo primeiro ao continuar em outro chat, Codex ou Claude. O repositório oficial é https://github.com/sugyua/jujutsu-rpg (main, público). Autor/conta: sugyua. Versão atual: 0.0.1, protótipo técnico. Este documento registra decisões e estado verificado; não representa todas as funcionalidades prontas.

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
- export_presets.cfg: Windows e iOS; bundle ID br.sugyua.jujutsurpg, team ID placeholder 0000000000, geração de Xcode sem assinatura. Não contém segredos.
- .github/workflows/native-ios.yml: prioridade automática em alterações de código, macOS/Xcode, teste, exportação e tentativa de IPA unsigned; native-windows.yml agora manual.
- source.json: fonte SideStore/AltStore inicial vazia, sem IPA/release publicados.

## Estado verificado no GitHub Actions em 02/12/2026
- Windows: run 46881566809, commit 452598f, conclusão success. https://github.com/sugyua/jujutsu-rpg/actions/runs/46881566809 . Não comprova teste físico, nem build da revisão iOS mais recente.
- iOS: run 46883054864, commit 5ea414c, conclusão failure. https://github.com/sugyua/jujutsu-rpg/actions/runs/46883054864 . Job 143466899969. Instalação Godot/templates e etapa de importação/testes/smoke passaram; log 'RPG tests: 0 failures'. O erro de JSON 'broken' é provocado pelo teste de recuperação de backup. Etapa 'Generate native Xcode project' falhou com 'Cannot export project with preset "iOS" due to configuration errors:' sem detalhes adicionais no log consultado; Xcode build e upload foram pulados. Causa raiz ainda não estabelecida.
- Nenhuma release publicada. Nenhum IPA confirmado, instalado ou testado fisicamente. Sem validação física de DualSense/GameSir. Não anunciar compilação iOS pronta.
- Fonte: https://raw.githubusercontent.com/sugyua/jujutsu-rpg/main/source.json . apps vazio; não inserir URL fictícia nem link temporário de Actions como download permanente.

## Próxima sessão — ordem de trabalho
1. Diagnosticar falha de exportação iOS no run acima: conferir requisitos reais do exportador Godot 4.4.1 (nomes de opções, templates, Team ID, bundle ID, ícones e configuração de exportação de projeto apenas); coletar log verbose. Não presumir causa. Corrigir e validar em Actions.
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
- CHANGELOG.md: alterações por versão.
- Commits: 823c6c2 design inicial; 7af19aa cross-save; dc6ef71 controles; d3923ae RPG clássico; 14aad45 excluir Web; 3ec528d código protótipo; 452598f CI Windows; 5ea414c iPhone First; 7337ef1 fonte e SideStore.
- Este checkpoint não altera código, saves, repositórios Destinia ou credenciais. Projeto de fã não oficial; distribuição de conteúdo protegido requer permissões aplicáveis.
