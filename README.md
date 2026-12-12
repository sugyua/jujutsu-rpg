# Jujutsu RPG — 0.0.5

> **Aviso — projeto de fã (fan game), não oficial.** Este é um projeto de
> fã, sem fins comerciais, feito por hobby. **Não é afiliado, endossado
> nem patrocinado** pelos detentores dos direitos de *Jujutsu Kaisen*
> (obra, personagens como Yuji Itadori, nomes e marcas pertencem aos
> respectivos detentores). O código, a arte em pixel art e o áudio aqui
> são originais deste projeto — não contém APK, biblioteca ARM, sprites
> ou áudio extraídos dos jogos/anime. Se você é detentor de direitos e
> quer a remoção de algo, abra uma issue neste repositório.

Action RPG 2D nativo para Windows e iPhone, inspirado em Destinia e
Jujutsu Kaisen, com Yuji Itadori.

## O que é

Protótipo jogável em Godot: arena, combate, progressão e gráficos
provisórios. O iPhone é a plataforma prioritária; o Windows é o alvo
secundário.

## Como instalar (iPhone)

Instale pela loja Sugyua Store (SideStore): versão **0.0.5**.
O IPA depende de build bem-sucedido e assinatura pessoal.
Veja [instalação e checklist](docs/IOS_TEST.md) e
[Actions](https://github.com/sugyua/jujutsu-rpg/actions).

> A 0.0.5 ainda NÃO está publicada: não existe IPA desta versão.
> Falta o build no GitHub Actions e o teste no iPhone.

## Como rodar no PC

1. Instale o Godot 4.4.1 (editor padrão, sem .NET).
2. Clone este repositório ou baixe o ZIP do código.
3. Importe o `project.godot` no Godot e pressione F5 (F6 só com a cena aberta).
4. Dá para jogar com DualSense, GameSir X5 Lite ou teclado
   (WASD/setas move, J/espaço ataca, K golpe pesado, L esquiva).

## Estado atual / versão

- **0.0.5** (07/12/2026): gráficos melhorados — 13 sprites em pixel art
  (6 inimigos, 2 chefões, 4 NPCs e o herói), barra de vida fora do
  sprite. Build no Actions e teste no iPhone pendentes — nada provado ainda.
- **0.0.4** (07/12/2026): repositório limpo (Card Collector removido),
  documentos arrumados e correção da exportação iOS pronta no código.
  Build no Actions passou (run #7) e a versão foi publicada na loja
  (release jujutsu-rpg-v0.0.4, IPA 23.001.092 bytes).
- **0.0.3** (04/12/2026): controles multitouch, joystick virtual,
  ataques, esquiva, habilidades, itens e suporte a controle físico.
  IPA validado e publicado como release jujutsu-rpg-v0.0.3.
- **0.0.2:** correção de privacidade (permissões vazias removidas do IPA).
- Leia [CONTINUAR.md](CONTINUAR.md) para o estado do projeto, decisões,
  links dos builds e próximas tarefas. [AGENTS.md](AGENTS.md) orienta
  novas sessões de desenvolvimento.

## Licença — proposta (decisão pendente do Marcio)

> **Isto é uma proposta, não uma licença vigente.** Hoje o repositório
> **não tem arquivo `LICENSE`**; sem licença, vale o padrão de direitos
> autorais (todos os direitos reservados sobre o material original) e
> ninguém tem permissão expressa para copiar/redistribuir. A decisão
> final é do Marcio — nada foi licenciado por este aviso.

Opções avaliadas para o **material original** (código GDScript, arte e
áudio gerados pelo projeto; nenhuma opção licencia a IP de
*Jujutsu Kaisen*, que não é do projeto):

| Opção | Efeito | Observação |
|---|---|---|
| **Manter sem licença** (estado atual) | Todos os direitos reservados; uso só com permissão | Mais conservador para um fan game público |
| **MIT só para o código original** | Qualquer um pode reusar o código, com atribuição | Exige deixar claro que arte/personagens/IP de terceiros ficam fora |
| **CC BY-NC-SA para arte/docs originais** | Compartilhamento não comercial com atribuição | Não cobre código; pode ser combinada com a opção acima |

**Recomendação registrada como proposta:** manter sem licença por
enquanto (fan game público com IP de terceiros) e, se o Marcio quiser
abrir o código, adotar MIT restrita ao código original com a ressalva
acima num `LICENSE` próprio. Até lá, considere o projeto "todos os
direitos reservados" quanto ao material original.
