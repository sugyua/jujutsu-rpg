# Jujutsu RPG — 0.0.4

Action RPG 2D nativo para Windows e iPhone, inspirado em Destinia e
Jujutsu Kaisen, com Yuji Itadori. Projeto de fã, não oficial. Não contém
APK, biblioteca ARM, sprites ou áudio extraídos dos jogos/anime.

## O que é

Protótipo jogável em Godot: arena, combate, progressão e gráficos
provisórios. O iPhone é a plataforma prioritária; o Windows é o alvo
secundário.

## Como instalar (iPhone)

Instale pela loja Sugyua Store (SideStore): versão **0.0.4**.
O IPA depende de build bem-sucedido e assinatura pessoal.
Veja [instalação e checklist](docs/IOS_TEST.md) e
[Actions](https://github.com/sugyua/jujutsu-rpg/actions).

> A 0.0.4 ainda NÃO está publicada: não existe IPA desta versão.
> Falta o build no GitHub Actions e o teste no iPhone.

## Como rodar no PC

1. Instale o Godot 4.4.1 (editor padrão, sem .NET).
2. Clone este repositório ou baixe o ZIP do código.
3. Importe o `project.godot` no Godot e pressione F5 (F6 só com a cena aberta).
4. Dá para jogar com DualSense, GameSir X5 Lite ou teclado
   (WASD/setas move, J/espaço ataca, K golpe pesado, L esquiva).

## Estado atual / versão

- **0.0.4** (07/12/2026): repositório limpo (Card Collector removido),
  documentos arrumados e correção da exportação iOS pronta no código.
  Build no Actions e teste no iPhone pendentes — nada provado ainda.
- **0.0.3** (04/12/2026): controles multitouch, joystick virtual,
  ataques, esquiva, habilidades, itens e suporte a controle físico.
  IPA validado e publicado como release jujutsu-rpg-v0.0.3.
- **0.0.2:** correção de privacidade (permissões vazias removidas do IPA).
- Leia [CONTINUAR.md](CONTINUAR.md) para o estado do projeto, decisões,
  links dos builds e próximas tarefas. [AGENTS.md](AGENTS.md) orienta
  novas sessões de desenvolvimento.
