# iPhone First — teste 0.0.5

iOS é a plataforma primária de validação; Windows permanece suportado e build manual. Sem WebView, sem ARM emulado. Exportação Godot nativa arm64, renderizador Mobile/Metal (iOS 16+), orientação horizontal. Bundle ID inicial: br.sugyua.jujutsurpg, distinto dos apps Destinia. O Team ID 0000000000 é placeholder para geração do projeto Xcode; não é uma credencial válida. O build de CI desativa assinatura; o AltStore aplica a assinatura pessoal posteriormente.

> Status da 0.0.5: NÃO PROVADA. Não existe IPA desta versão. Falta o
> build no GitHub Actions e o teste no iPhone. Não instalar nem
> anunciar a 0.0.5 antes disso. A 0.0.4 está publicada na loja
> (release jujutsu-rpg-v0.0.4, IPA 23.001.092 bytes).

## O que falhou em 02/12/2026 e o que mudou

- Run 46883054864 (commit 5ea414c): a exportação falhou com
  `Cannot export project with preset "iOS" due to configuration errors:`
  e nenhuma explicação no log.
- Causa: naquele commit o `project.godot` não tinha
  `textures/vram_compression/import_etc2_astc=true`. O exportador iOS
  do Godot 4.4.1 invalida o preset nesse caso sem escrever mensagem
  nenhuma — por isso o log veio em branco.
- Correção na 0.0.4: a opção já está no `project.godot`, o ícone
  1024x1024 está registrado no `export_presets.cfg`, e o workflow
  ganhou uma etapa de pre-flight que falha logo, com mensagem clara,
  se a opção, o Team ID, o bundle ID, o ícone ou os templates
  estiverem faltando. Se o build falhar de novo, ler o `export.log`
  no artefato `JujutsuRPG-iOS-build-logs` antes de mexer no código.

## Instalação pessoal (somente após build bem-sucedido)
1. Abra Actions > Native iPhone prototype e execute Run workflow caso não tenha iniciado.
2. Baixe o ZIP de artefato JujutsuRPG-iOS-0.0.5-unsigned. Extraia o IPA.
3. Com AltServer/AltStore Classic configurados, transfira para Arquivos no iPhone e importe em My Apps > +. Alternativamente assine com Sideloadly. Conta Apple e assinatura são necessárias; conta gratuita geralmente exige renovação a cada 7 dias.
4. Mantenha o mesmo identificador efetivo e conta ao atualizar; não desinstale antes de fazer backup.

## Checklist de aparelho físico

Roteiro completo passa/falha (instalação, toque, controle, save,
desempenho/térmico e registro do resultado):
[checklist-teste-fisico-ios.md](checklist-teste-fisico-ios.md).
Resumo:
- [ ] Abrir sem crash, modo paisagem, HUD inteiro sem corte.
- [ ] Conectar GameSir X5 Lite; movimento, A, B, X, Y, LB/RB, RS e Menu.
- [ ] Derrotar inimigo, recolher ouro/loot, subir nível e equipar item.
- [ ] Usar poção e feitiços, navegar nos menus.
- [ ] Salvar, fechar e reabrir, verificar progresso.
- [ ] Desconectar/reconectar controle e suspender/retomar o app.
- [ ] Jogar 20 minutos; observar FPS, aquecimento, bateria e travamentos.
- [ ] Registrar modelo do iPhone, iOS e problemas encontrados.

Build, assinatura, instalação e testes físicos da 0.0.5 ainda não confirmados. Google Drive continua pendente; somente save local neste protótipo. Arte provisória. Nenhum APK ou recurso original de terceiros é incluído. Não publicar builds contendo propriedade intelectual de terceiros sem autorização.

## Atualizações sem computador — SideStore / AltStore Classic
- Priorizar SideStore com LocalDevVPN. iLoader apenas para configuração inicial ou reparo, se necessário. Renovar assinatura antes do vencimento (normalmente 7 dias para conta gratuita). AltStore Classic 2.3+ oferece Remote AltServer via configuração própria; versões antigas precisam de AltServer local.
- Fonte planejada: https://raw.githubusercontent.com/sugyua/jujutsu-rpg/main/source.json . A fonte do repositório oferece a 0.0.1 do Jujutsu RPG; a loja Sugyua Store oferece a 0.0.4, e a 0.0.5 só entra nela depois de build validado e decisão do Marcio. Não confundir artefato temporário de Actions com URL estável de download.
- Para distribuição autorizada: publicar IPA testado em release HTTPS com acesso direto, ícone original, tamanho real, SHA-256, versão e build do Info.plist, permissões reais quando exigidas. Atualizar source.json com versões mais novas primeiro somente após confirmar que o arquivo está acessível. Não publicar automaticamente cada commit; promover builds aprovados. Manter identificador efetivo e conta ao atualizar.
- Como o jogo é uma adaptação de fã, publicação pública dos binários depende da revisão de direitos. Se o uso ficar pessoal, usar hospedagem privada compatível com download direto autenticado ou importar IPA no SideStore pelo iPhone a partir do artefato privado/autenticado; não colocar tokens em URL pública. Não depende de PC ligado nem de navegador para jogar.
- Referências: https://docs.sidestore.io/docs/installation/prerequisites.html ; https://docs.sidestore.io/docs/faq.html ; https://faq.altstore.io/developers/make-a-source ; https://faq.altstore.io/developers/updating-apps
