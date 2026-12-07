# Instruções para continuar o Jujutsu RPG

Leia CONTINUAR.md, GAME_DESIGN.md, README.md e docs/IOS_TEST.md antes de alterar o projeto. Confira o HEAD e Actions atuais: o checkpoint é histórico, não substitui verificação. Versão atual: 0.0.5.

- Prioridade absoluta de validação: iPhone nativo + GameSir X5 Lite. Windows nativo + DualSense secundário. Nunca reintroduzir Web/PWA/WebView/WASM.
- Nunca reintroduzir arquivos do Card Collector neste repositório (código, workflows ou entrada na source.json). O Card Collector vive no repositório próprio sugyua/card-collector. Ver docs/LIMPEZA-0.0.4.md.
- Preservar Yuji e as três categorias de inimigos; experiência de RPG clássico estilo Destinia com loot, XP, feitiços, ouro e poções.
- Google Drive cross-save obrigatório no roadmap. Não sobrescrever saves ou expor credenciais; testar backup e conflitos.
- Não copiar arquivos proprietários do APK nem modificar os repositórios Destinia. Arte temporária própria até produção/licenciamento.
- Usar Godot 4.4.1 no protótipo; não trocar motor sem justificar. Priorizar correção do export iOS antes de novas funcionalidades extensas.
- Não declarar build aprovado, IPA disponível ou compatibilidade física sem evidência. A 0.0.5 só está pronta de verdade depois de um run verde no Actions + teste no iPhone. Não publicar binários sem revisão de direitos; não preencher source.json com dados fictícios.
- Testar lógica e smoke, registrar resultados, documentar pendências, fazer commits pequenos e atualizar CONTINUAR.md quando encerrar etapa.
- Manter documentação em português. Não enviar tokens, certificados ou dados de usuário ao repositório público.
- Manter VERSION, project.godot, export_presets.cfg, README.md, CONTINUAR.md, CHANGELOG.md e o workflow na mesma versão. Na 0.0.4 eles estavam dessincronizados (0.0.1 em alguns, 0.0.3 em outros). Na 0.0.5, alinhar também o HUD em scripts/arena.gd (v0.0.5) e docs/IOS_TEST.md.
