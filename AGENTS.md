# Instruções para continuar o Jujutsu RPG

Leia CONTINUAR.md, GAME_DESIGN.md, README.md e docs/IOS_TEST.md antes de alterar o projeto. Confira o HEAD e Actions atuais: o checkpoint é histórico, não substitui verificação.

- Prioridade absoluta de validação: iPhone nativo + GameSir X5 Lite. Windows nativo + DualSense secundário. Nunca reintroduzir Web/PWA/WebView/WASM.
- Preservar Yuji e as três categorias de inimigos; experiência de RPG clássico estilo Destinia com loot, XP, feitiços, ouro e poções.
- Google Drive cross-save obrigatório no roadmap. Não sobrescrever saves ou expor credenciais; testar backup e conflitos.
- Não copiar arquivos proprietários do APK nem modificar os repositórios Destinia. Arte temporária própria até produção/licenciamento.
- Usar Godot 4.4.1 no protótipo; não trocar motor sem justificar. Priorizar correção do export iOS antes de novas funcionalidades extensas.
- Não declarar build aprovado, IPA disponível ou compatibilidade física sem evidência. Não publicar binários sem revisão de direitos; não preencher source.json com dados fictícios.
- Testar lógica e smoke, registrar resultados, documentar pendências, fazer commits pequenos e atualizar CONTINUAR.md quando encerrar etapa.
- Manter documentação em português. Não enviar tokens, certificados ou dados de usuário ao repositório público.
