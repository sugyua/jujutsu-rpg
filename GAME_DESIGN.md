# Jujutsu RPG — Documento de design

Status: v0.0.1 — protótipo técnico; CI Windows inicial passou, testes de lógica iOS passaram, exportação iOS falhou; testes físicos pendentes. Ver CONTINUAR.md. Projeto de fã, não oficial. Nome de trabalho: Jujutsu RPG.

## Visão
Action RPG 2D em pixel art, com combate em tempo real e exploração em perspectiva superior, inspirado na experiência de Destinia (Gamevil). Desenvolver código e recursos originais, sem reutilizar código ou arquivos proprietários de Destinia.

## Decisões confirmadas
- iPhone First: iOS é plataforma primária de testes e refinamento; Windows é secundário, mantendo o mesmo código e cross-save.
- Protagonista fixo: Yuji Itadori.
- Referência de jogabilidade: Destinia (Gamevil); prioridade para Action RPG clássico, não jogo de luta ou arena.
- Núcleo obrigatório: experiência e níveis, distribuição de atributos, loot, equipamentos, feitiços, ouro e poções. A progressão e a exploração devem preservar a sensação de Destinia.
- Plataformas obrigatórias e exclusivas do escopo atual: aplicativo nativo Windows (PC) e aplicativo nativo iOS (iPhone), com código-fonte compartilhado e paridade de progressão. Sem versão web, PWA, jogo no navegador, WebView/WKWebView como motor de jogo ou hospedagem web do cliente. O navegador do sistema pode ser usado exclusivamente quando necessário para autenticação Google.
- Controller First obrigatório: experiência completa sem teclado, mouse ou toque; DualSense no Windows e GameSir X5 Lite no iPhone são os controles prioritários.
- Cross-save obrigatório: mesma conta Google, mesmo progresso no Google Drive, com salvamento local quando offline.
- Três categorias de inimigos:
  1. Espíritos amaldiçoados: criaturas originadas de emoções negativas.
  2. Usuários de maldições: humanos que empregam jujutsu para fins hostis/criminosos.
  3. Feiticeiros hostis: rivais, adversários de treinamento ou feiticeiros com objetivos conflitantes.
- A categoria de feiticeiro hostil é uma distinção de gameplay, não uma classificação canônica independente. Cada encontro deve ter uma categoria principal.

## Propostas a validar
- Campanha offline, com mapas interconectados, missões, inventário, equipamentos, experiência e árvores de habilidades.
- Energia amaldiçoada substitui mana.
- Progressão de Yuji: combate físico, Punho Divergente, Black Flash, ataques à alma, técnica reversa, Manipulação de Sangue, Santuário e expansão de domínio. Desbloqueios devem respeitar a progressão narrativa.
- Black Flash: desafio de precisão temporal (adaptação de gameplay, não reprodução literal da regra do mangá).
- Sukuna interior e aliados temporários como mecânicas narrativas opcionais.
- Graus de inimigos: 4, 3, 2, semigrau 1, 1 e especial; níveis e dificuldade são atributos de gameplay separados.
- Enciclopédia Jujutsu: categoria, grau, técnicas e recompensas dos inimigos.
- New Game+ e personagens adicionais somente após a campanha principal estar consolidada.
- Motor do protótipo: Godot 4.4.1 / GDScript; Windows e iOS nativos desde o início; nenhuma versão web planejada. Gamepad como entrada principal; teclado, mouse e toque são alternativas opcionais. Interface horizontal adaptável a telas e áreas seguras. Exportação nativa iOS exige macOS/Xcode (runner macOS no GitHub Actions é opção proposta) e assinatura apropriada.

## RPG clássico — sistemas centrais
### Loop de jogo
Explorar mapas conectados, receber missões de NPCs, enfrentar inimigos em tempo real, obter XP/ouro/loot, equipar ou vender itens, comprar poções, melhorar atributos e feitiços, enfrentar chefões e desbloquear novas regiões. Permitir revisitar áreas e farmar inimigos. Variar objetivos para evitar repetição excessiva.
### Progressão
- XP por combate e missões; curva crescente configurável. Nível máximo 100 e 3 pontos de atributo + 1 ponto de habilidade por nível são propostas de balanceamento, não valores fechados.
- Atributos propostos: Força (dano físico), Agilidade (velocidade, esquiva e crítico), Vitalidade (HP e resistência), Energia Amaldiçoada (reserva e poder de feitiços), Controle Amaldiçoado (eficiência e regeneração).
- Feitiços ativos, passivas, buffs e efeitos de estado; custo de energia, recarga, requisitos narrativos/nível e aprimoramentos. Quatro atalhos de feitiços equipáveis no controle, mais domínio e ataques básicos. Builds de combate físico, energia/alma e técnicas inatas, sem trocar o protagonista.
- Graus de feiticeiro como progressão narrativa separada do nível numérico e da raridade do equipamento.
### Loot e equipamento
- Tabelas de drop orientadas a dados por inimigo, região e chefão: ouro, equipamentos, materiais, poções. XP é concedida separadamente. Pesos, níveis mínimos, propriedades fixas e afixos aleatórios; loot especial de chefões.
- Raridades propostas, condicionadas à queda de equipamento: comum 55%, incomum 25%, raro 12%, épico 6%, lendário 1,8%, grau especial 0,2%. Valores de teste, tabelas próprias para chefões; probabilidade de cair equipamento é independente.
- Slots iniciais propostos: uniforme, luvas/arma amaldiçoada, botas, proteção, amuleto e anel. Comparar atributos, equipar, desequipar, vender, empilhar consumíveis e materiais, ordenar e filtrar. Bolsa inicial de 40 slots é proposta.
- Equipamentos alteram aparência do sprite quando houver recursos visuais disponíveis; implementar camadas de vestimenta e arma compatíveis com animações. Não bloquear protótipo por falta de arte.
- Fabricar, combinar, aprimorar e desmontar itens em sistema inspirado no item-construct de Destinia; evitar monetização ou RNG pago no projeto inicial.
### Economia e consumíveis
- Ouro (G) como moeda de gameplay, obtido de inimigos, missões e vendas; gasto em poções, equipamentos, materiais e melhorias. NPCs comerciantes com compra/venda e estoque por região.
- Poções de HP e de energia amaldiçoada (pequena/média/grande), antídotos e consumíveis de buff são propostas; empilhamento, atalhos D-pad, recarga de consumo para balanceamento. Poções são adaptação de RPG, não regra do cânone.
- Sem compras com dinheiro real necessárias para evolução. Valores, curvas e custos em dados editáveis para balanceamento.
### UI e persistência
- HUD com HP, energia, XP, nível, ouro, habilidades e recargas; mensagens de ganho de XP/ouro e destaque de drops raros. Menus de personagem, inventário, técnicas, missões, mapa, comércio e fabricação navegáveis pelo gamepad.
- Persistir XP, nível, atributos/pontos disponíveis, habilidades, equipamentos/afixos, inventário, ouro, consumíveis, progresso e checkpoints no save local e Google Drive; IDs únicos de instância para equipamentos e operações de recompensa atômicas.
- Critério inicial: derrotar inimigo, receber XP e loot, subir de nível, distribuir ponto, melhorar feitiço, equipar item, consumir poção, comprar/vender e restaurar progresso sem perda/duplicação.
- Referências de Destinia: https://www.gamespress.com/GAMEVIL-Debuts-New-Action-RPG-Title-DESTINIA-on-the-App-Store ; https://operationrainfall.com/2013/02/02/games-of-the-past-review-destinia/

## Reaproveitamento dos projetos Destinia
- Referências técnicas permitidas: host Windows C++/SDL2, módulos independentes em common/ e port iOS nativo na branch codex/ios-056-deep-telemetry-b31-20261116 (Build 31, commit 5d3c232e02bf5a1748f4d3a58c5c27e987d36f56). Avaliar testes, controles, regras de RPG e salvamento independente do motor, além do pipeline privado de IPA.
- Excluir a implementação web/ do Destinia e o aplicativo iOS baseado em WKWebView como bases do novo jogo. Não excluir ou modificar os repositórios anteriores.
- O uso de Google Drive para cross-save continua obrigatório e não implica uma versão de navegador.
- Motor escolhido para o protótipo: Godot 4.4.1 nativo, com GDScript independente inspirado na lógica de progressão e controles do Destinia; não incorporar binário ou recursos proprietários do APK ao repositório público.

## Controles — Controller First
Requisito confirmado: DualSense no Windows (USB/Bluetooth) e GameSir X5 Lite no iPhone (USB-C, suporte nativo). Todo o jogo, inclusive login na medida permitida pela interface do sistema, menus, diálogos, inventário, árvore de habilidades e seleção de saves, deve ser navegável por gamepad. O navegador/consentimento Google ou diálogos do sistema podem exigir toque ou mouse.
- Usar InputMap do Godot com ações semânticas independentes do hardware. Detectar conexão/desconexão, aplicar deadzone configurável, permitir remapeamento e mostrar glifos do controle. Não pressupor que todo iOS identifica a marca exata; oferecer seleção manual do layout.
- Movimento analógico, controle de direção de ataque, troca/trava de alvo, foco visual de menus, navegação por D-pad e analógico, confirmação e retorno consistentes.
- Pausar em desconexão durante combate; restaurar controle sem perder progresso. Suporte a vibração somente quando hardware e API permitirem. Não exigir vibração, gatilhos adaptativos, touchpad ou giroscópio para jogar.
- HUD sem controles touch permanentes enquanto gamepad estiver ativo. Preferências de mapeamento e glifos ficam locais.
- Mapeamento inicial proposto (DualSense / GameSir, sujeito a teste): analógico esquerdo movimento; direito seleção de alvo; Cross/A ataque básico; Square/X ataque pesado; Circle/B esquiva; Triangle/Y interação; L1/LB habilidade 1; R1/RB habilidade 2; L2/LT habilidade 3; R2/RT habilidade 4; R3/RS travar alvo; L2+R2/LT+RT domínio; D-pad consumíveis; Create/View inventário; Options/Menu pausa.
- Para evitar disparar habilidades 3/4 ao ativar o domínio, implementar reconhecimento de combinação com janela curta configurável, prioridade do acorde e teste de latência. Remapeamento deve oferecer alternativas.
- Black Flash por janela temporal do ataque durante combos; não exige botão extra.
- Critérios de aceite: completar uma missão e navegar em todos os menus com cada controle real; verificar identificação, eixos, botões, combinações, reconexão e troca de dispositivo; testar no iPhone físico em modo paisagem. O mapeamento ainda não foi testado.
- Referências: https://docs.godotengine.org/en/stable/tutorials/inputs/controllers_gamepads_joysticks.html ; https://gamesir.com/support/manuals/gamesir-x5-lite

## Arquitetura de cross-save (proposta técnica)
- Google Drive API v3, pasta privada appDataFolder e escopo mínimo drive.appdata. Usar o mesmo projeto Google Cloud com clientes OAuth distintos para desktop e iOS; validar interoperabilidade com a mesma conta em aparelhos reais.
- Desktop: OAuth no navegador do sistema com PKCE e retorno loopback; iOS: Google Sign-In/SDK nativo via integração Godot. Nunca incluir tokens, credenciais privadas ou chaves de assinatura no repositório público.
- Save JSON versionado com ID do perfil, revisão, checkpoint/mapa, XP, nível, atributos, habilidades, inventário, equipamentos, moedas, missões e estado dos chefões. Preferências de controles e gráficos ficam locais.
- Escrita local atômica, backups rotativos, validação do conteúdo e migração de esquema. Campanha funciona offline; fila persistente de alterações para sincronizar ao reconectar.
- Sincronizar ao entrar, carregar, em checkpoints e periodicamente; tentar ao pausar/sair, sem depender exclusivamente desse evento. Indicar estado da sincronização e permitir sincronização manual.
- Comparar revisão remota e revisão-base local antes de publicar. Se ambas divergirem, preservar os dois saves e pedir ao jogador qual deseja usar; não sobrescrever silenciosamente nem mesclar moedas/itens automaticamente. Serializar operações locais, detectar escritas concorrentes na medida suportada pela API e testar conflitos. Uso simultâneo não é multiplayer.
- Credenciais e tokens protegidos pelo armazenamento seguro do sistema (Keychain no iOS, Credential Manager/DPAPI no Windows); logout preserva cópia local separada por perfil.
- Critérios de aceite: jogar no PC e continuar no iPhone, fazer caminho inverso, jogar offline e sincronizar depois, testar conflito, falha de rede, troca de conta, restauração e compatibilidade entre versões.
- Pré-requisitos: configurar projeto Google Cloud, habilitar Drive API, consentimento OAuth e clientes desktop/iOS. Configurar bundle ID e assinatura Apple, método de instalação e pipeline de build macOS. Nenhuma credencial ou integração está configurada nesta fase.
- Referências: https://developers.google.com/workspace/drive/api/guides/appdata ; https://developers.google.com/identity/protocols/oauth2/native-app ; https://developers.google.com/identity/sign-in/ios/api-access ; https://docs.godotengine.org/en/stable/tutorials/export/exporting_for_ios.html

## Primeira versão jogável (meta proposta)
- Yuji com movimentação, combo básico, esquiva, Punho Divergente e Black Flash.
- Um mapa de teste com colisões, inimigos, HUD de vida/energia e experiência, loot, ouro, inventário/equipamentos, poções, pontos de atributos e feitiços, e NPC comerciante simples.
- Depois: três mapas, seis tipos de inimigos, dois chefões, oito habilidades e nível máximo 20.
- Implementar em etapas e testar cada sistema antes de aumentar o escopo.

## Ordem de implementação
1. Projeto Godot, cena de teste, entradas multiplataforma, câmera e contrato do save local.
2. Controlador de Yuji, combate e estados de animação.
3. Inimigos orientados a dados com as três categorias.
4. Vida, energia, experiência, atributos, loot, ouro, poções, equipamentos, inventário e interface.
5. Feitiços ativos/passivos, progressão e comércio; fabricação após o núcleo jogável.
6. Mapas, missões, chefões, checkpoints e integração Google Drive (validar cross-save cedo, antes de expandir a campanha).
7. Recursos visuais e áudio originais, testes e exportações.

## Direitos e publicação
O projeto é uma adaptação de fã não oficial. Não incluir arquivos extraídos dos jogos, anime ou mangá. A publicação ou distribuição de uma adaptação com personagens, marcas e outros elementos protegidos depende das permissões aplicáveis. Antes de lançar, avaliar licenciamento ou substituir elementos protegidos por um universo original. Não definir licença aberta para conteúdo de terceiros.

## Registro da implementação 0.0.1
- Código nativo compartilhado, arte geométrica temporária, sem ARM/Unicorn ou Web. Lógica RPG adaptada de forma independente; sem copiar assets proprietários.
- Layout provisório privilegia os controles do Destinia já existentes: L1/R1 (HP/EA), analógico direito esquerda/direita (dois feitiços), Cruz/A (ataque), Quadrado/X (pesado), Círculo/B (esquiva), Triângulo/Y (bolsa/comércio). Menu/Options e Create/View quando expostos pelo sistema. Substitui o mapeamento proposto anterior apenas para esta demo; remapeamento, quatro feitiços e domínio continuam pendentes.
- Testes de lógica e save incluídos; execução iOS de 02/12/2026 reportou zero falhas. Cross-save, iOS assinado, arte definitiva e campanha ainda não implementados.

## Validação iPhone First
Priorizar IPA nativo e GameSir X5 Lite antes da versão Windows. Pipeline macOS/Xcode com build arm64 não assinado para instalação pessoal; Windows por execução manual. Checklist em docs/IOS_TEST.md. iOS 16+ com Mobile/Metal como alvo inicial; confirmar desempenho em aparelho real. Não implica build ou instalação concluídos.

## Distribuição iOS
Atualizações e renovação diretamente pelo iPhone são prioridade. Preferir SideStore/LocalDevVPN ou AltStore Classic com Remote AltServer configurado; sem exigir PC ligado no uso rotineiro. Fonte JSON inicial vazia; publicar apenas builds validados e autorizados, com URL estável e versão/build únicos. Instalação e assinatura ainda pendentes. Consulte docs/IOS_TEST.md.
