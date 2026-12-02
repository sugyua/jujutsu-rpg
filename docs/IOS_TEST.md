# iPhone First — teste 0.0.1

iOS é a plataforma primária de validação; Windows permanece suportado e build manual. Sem WebView, sem ARM emulado. Exportação Godot nativa arm64, renderizador Mobile/Metal (iOS 16+), orientação horizontal. Bundle ID inicial: br.sugyua.jujutsurpg, distinto dos apps Destinia. O Team ID 0000000000 é placeholder para geração do projeto Xcode; não é uma credencial válida. O build de CI desativa assinatura; o AltStore aplica a assinatura pessoal posteriormente.

## Instalação pessoal (somente após build bem-sucedido)
1. Abra Actions > Native iPhone prototype e execute Run workflow caso não tenha iniciado.
2. Baixe o ZIP de artefato JujutsuRPG-iOS-0.0.1-unsigned. Extraia o IPA.
3. Com AltServer/AltStore Classic configurados, transfira para Arquivos no iPhone e importe em My Apps > +. Alternativamente assine com Sideloadly. Conta Apple e assinatura são necessárias; conta gratuita geralmente exige renovação a cada 7 dias.
4. Mantenha o mesmo identificador efetivo e conta ao atualizar; não desinstale antes de fazer backup.

## Checklist de aparelho físico
- [ ] Abrir sem crash, modo paisagem, HUD inteiro sem corte.
- [ ] Conectar GameSir X5 Lite; movimento, A, B, X, Y, LB/RB, RS e Menu.
- [ ] Derrotar inimigo, recolher ouro/loot, subir nível e equipar item.
- [ ] Usar poção e feitiços, navegar nos menus.
- [ ] Salvar, fechar e reabrir, verificar progresso.
- [ ] Desconectar/reconectar controle e suspender/retomar o app.
- [ ] Jogar 20 minutos; observar FPS, aquecimento, bateria e travamentos.
- [ ] Registrar modelo do iPhone, iOS e problemas encontrados.

Build, assinatura, instalação e testes físicos ainda não confirmados. Google Drive continua pendente; somente save local neste protótipo. Arte provisória. Nenhum APK ou recurso original de terceiros é incluído. Não publicar builds contendo propriedade intelectual de terceiros sem autorização.
