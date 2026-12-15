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

Para mexer nos dados do jogo (stats, itens, inimigos, mapas, missões,
NPCs e feitiços), veja [docs/dados-do-jogo.md](docs/dados-do-jogo.md).

## Como instalar (iPhone)

Instale pela loja Sugyua Store (SideStore): versão **0.0.5**.
O IPA depende de build bem-sucedido e assinatura pessoal.
Veja [instalação e checklist](docs/IOS_TEST.md) e
[Actions](https://github.com/sugyua/jujutsu-rpg/actions).

> A 0.0.5 ainda NÃO está publicada: não existe IPA desta versão.
> Falta o build no GitHub Actions e o teste no iPhone.

## Como rodar no PC (a partir do código)

Pré-requisito único: **Godot 4.4.1, editor padrão (sem .NET)** — é a
versão fixada no `project.godot` (`config/features` = 4.4) e nos
workflows de CI. Outras versões 4.x podem abrir, mas não são a
referência testada.

1. Clone este repositório ou baixe o ZIP do código e descompacte.
2. Abra o Godot 4.4.1 → **Importar** → selecione o `project.godot` da
   raiz do repositório → **Importar e editar**. Na primeira abertura o
   editor importa os assets (cria a pasta `.godot/`, ignorada pelo git);
   espere a importação terminar.
3. Pressione **F5** (ou o ▶ "Executar projeto"). O jogo abre direto na
   cena principal `scenes/arena.tscn` — não é preciso abrir cena nenhuma
   antes. (F6 roda só a cena aberta no editor; não é o caminho normal.)
4. Jogue com teclado, controle (DualSense, GameSir X5 Lite etc.) ou, no
   iPhone, pelos botões de toque na tela. Tabela completa abaixo.

Não precisa instalar dependência nenhuma além do Godot: não há pacotes
externos, e o save é local (o jogo salva sozinho; ver "Save" na tabela).

### Controles

Conferidos em `scripts/controls.gd` (registro das ações) e
`scripts/arena.gd` (uso no jogo e botões de toque) na versão 0.0.5:

| Ação | Teclado | Controle | Toque (iPhone) |
|---|---|---|---|
| Mover | WASD ou setas | Analógico esquerdo ou D-pad ←/→ | Analógico virtual |
| Ataque | J ou Espaço | A / ✕ | ATQ |
| Golpe pesado | K | X / □ | FORTE |
| Esquiva (custa 5 EA) | L | B / ○ | ESQ |
| Bolsa / comércio / interagir | E | Y / △ | BOLSA |
| Feitiço 1 | 1 | L1 | — |
| Feitiço 2 | 2 | R1 | — |
| Feitiço 3 | 3 | L2 | PUNHO* |
| Feitiço 4 | 4 | R2 | REF* |
| Poção de HP | — (só controle/toque) | D-pad ↑ | HP |
| Poção de EA | — (só controle/toque) | D-pad ↓ | EA |
| Menu | Esc | Start | MENU |
| Save manual | F5 dentro do jogo† | Back/Select | SAVE |

- **Expansão de domínio:** apertar Feitiço 3 + Feitiço 4 juntos
  (L2+R2 no controle, 3+4 no teclado) dentro de 0,25 s.
- **Black Flash:** sem botão próprio — acerte o ataque de novo na janela
  de combo (0,08–0,22 s após o golpe) para o dano ×2,5.
- \* No toque, PUNHO/REF são os caminhos legados (Punho Divergente e
  Reforço); os feitiços equipados nos slots 1–4 são de teclado/controle.
- † No editor, F5 **inicia** o jogo; já dentro do jogo, F5 salva. Além do
  save manual há autosave a cada 15 s — fechar e reabrir mantém o progresso local.
- Nos menus: ↑/↓ (ou D-pad ↑/↓) navega, ataque confirma, esquiva volta;
  no toque, toque na linha e use OK/VOLTAR.

### Se algo der errado ao abrir

- **Versão errada do Godot:** sintomas típicos são erro de importação ou
  cena que não carrega. Confira se é o **4.4.1 padrão (sem .NET)**.
- **Importação interrompida:** feche o editor, apague a pasta `.godot/`
  gerada na raiz do projeto e importe de novo — ela é cache regenerável,
  não faz parte do repositório.
- **Controle não responde:** conecte o controle **antes** de apertar F5;
  no iPhone, conectar um controle esconde os botões de toque.
- **Sem som:** o áudio é sintetizado em código e começa desligado por
  padrão nesta versão — não é defeito da sua máquina.

### Testes (para quem for mexer no código)

Os mesmos comandos do CI (`.github/workflows/native-windows.yml`),
rodando da raiz do repositório com o Godot 4.4.1 no PATH:

```sh
godot --headless --path . --editor --import --quit   # importa e confere scripts
godot --headless --path . --script res://tests/test_rpg.gd
godot --headless --path . --quit-after 120           # smoke: abre o jogo 120 quadros
```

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

## Licença e terceiros

> **Decisão do Marcio (2026-12-12, opção A): manter o repositório sem
> arquivo de licença por enquanto.** Sem licença, vale o padrão de
> direitos autorais (todos os direitos reservados sobre o material
> original) e ninguém tem permissão expressa para copiar/redistribuir.
> A decisão é reversível. A origem de cada asset e o que é IP de
> terceiros estão classificados em [THIRD_PARTY.md](THIRD_PARTY.md).

Opções avaliadas para o **material original** (código GDScript, arte e
áudio gerados pelo projeto; nenhuma opção licencia a IP de
*Jujutsu Kaisen*, que não é do projeto):

| Opção | Efeito | Observação |
|---|---|---|
| **Manter sem licença** (estado atual) | Todos os direitos reservados; uso só com permissão | Mais conservador para um fan game público |
| **MIT só para o código original** | Qualquer um pode reusar o código, com atribuição | Exige deixar claro que arte/personagens/IP de terceiros ficam fora |
| **CC BY-NC-SA para arte/docs originais** | Compartilhamento não comercial com atribuição | Não cobre código; pode ser combinada com a opção acima |

As opções acima ficam registradas para uma eventual revisão da
decisão. Até lá, considere o projeto "todos os direitos reservados"
quanto ao material original.
