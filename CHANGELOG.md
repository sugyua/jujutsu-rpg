# Changelog

## 0.0.4 — limpeza e correção da exportação iOS (07/12/2026, só no código — não publicada)
- Card Collector removido do repositório: código, workflows e entrada na source.json. Detalhe em docs/LIMPEZA-0.0.4.md.
- Documentos arrumados: CONTINUAR.md e CHANGELOG.md atualizados para 0.0.4; VERSION, project.godot, export_presets.cfg, README.md e workflow alinhados na mesma versão (build 4). Antes cada arquivo dizia uma versão diferente.
- Exportação iOS: causa da falha de 02/12/2026 encontrada — faltava `textures/vram_compression/import_etc2_astc=true` no project.godot do commit 5ea414c, e o Godot 4.4.1 falha em silêncio nesse caso. Opção já presente no project.godot atual; workflow ganhou uma etapa de pre-flight que falha com mensagem clara se a opção, o Team ID, o bundle ID, o ícone ou os templates faltarem. Ícone 1024x1024 registrado no export_presets.cfg.
- Correção de registro: o commit 7d651d6 dizia "0.3.0" na mensagem por engano; a versão certa era 0.0.3.
- Pendente: build no GitHub Actions, IPA, teste no iPhone e promoção na loja. Nada disto está provado.

## 0.0.3 — controles multitouch (04/12/2026)
- Controles multitouch, joystick virtual, ataques, esquiva, habilidades, itens e suporte a controle físico.
- IPA validado e publicado como release jujutsu-rpg-v0.0.3 (22.940.376 bytes).
- Correção de privacidade do IPA (permissões vazias removidas).

## 0.0.2 — correção de privacidade
- Permissões vazias removidas do IPA; release jujutsu-rpg-v0.0.2 publicada.

## 0.0.1 — protótipo técnico
- Projeto Godot 4.4 nativo, mapa de treinamento e controles inspirados em Destinia.
- Lógica RPG independente: experiência, níveis, atributos, feitiços, loot, equipamento, ouro e poções.
- Save local versionado com cópia de segurança e testes de lógica.
- Arte temporária desenhada pelo jogo. Sem recursos proprietários extraídos.
- CI Windows inicial aprovado; iOS importação, testes e smoke aprovados, exportação Xcode falhou. Ver CONTINUAR.md.
- iPhone First, pipeline nativo iOS, fonte SideStore/AltStore vazia, documentação de instalação e retomada.
- Pendente: corrigir exportação iOS, testes físicos, distribuição, arte definitiva e Google Drive.
