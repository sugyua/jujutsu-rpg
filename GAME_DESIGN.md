# Jujutsu RPG — Documento de design

Status: planejamento inicial. Projeto de fã, não oficial. Nome de trabalho: Jujutsu RPG.

## Visão
Action RPG 2D em pixel art, com combate em tempo real e exploração em perspectiva superior, inspirado na experiência de Destinia (Gamevil). Desenvolver código e recursos originais, sem reutilizar código ou arquivos proprietários de Destinia.

## Decisões confirmadas
- Protagonista fixo: Yuji Itadori.
- Referência de jogabilidade: Destinia.
- Plataformas obrigatórias: Windows (PC) e iOS (iPhone), com código-fonte compartilhado e paridade de progressão.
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
- Motor proposto: Godot 4 / GDScript; Windows e iOS desde o início; Android é expansão opcional. Gamepad como entrada principal; teclado, mouse e toque são alternativas opcionais. Interface horizontal adaptável a telas e áreas seguras. Exportação nativa iOS exige macOS/Xcode (runner macOS no GitHub Actions é opção proposta) e assinatura apropriada.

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
- Um mapa de teste com colisões, inimigos, HUD de vida/energia e experiência.
- Depois: três mapas, seis tipos de inimigos, dois chefões, oito habilidades e nível máximo 20.
- Implementar em etapas e testar cada sistema antes de aumentar o escopo.

## Ordem de implementação
1. Projeto Godot, cena de teste, entradas multiplataforma, câmera e contrato do save local.
2. Controlador de Yuji, combate e estados de animação.
3. Inimigos orientados a dados com as três categorias.
4. Vida, energia, experiência, loot e interface.
5. Habilidades e progressão.
6. Mapas, missões, chefões, checkpoints e integração Google Drive (validar cross-save cedo, antes de expandir a campanha).
7. Recursos visuais e áudio originais, testes e exportações.

## Direitos e publicação
O projeto é uma adaptação de fã não oficial. Não incluir arquivos extraídos dos jogos, anime ou mangá. A publicação ou distribuição de uma adaptação com personagens, marcas e outros elementos protegidos depende das permissões aplicáveis. Antes de lançar, avaliar licenciamento ou substituir elementos protegidos por um universo original. Não definir licença aberta para conteúdo de terceiros.
