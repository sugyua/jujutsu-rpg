# Jujutsu RPG — 0.0.1 (protótipo técnico)

Action RPG 2D nativo para Windows e iPhone, inspirado em Destinia. Projeto de fã, não oficial. Não contém APK, biblioteca ARM, sprites ou áudio extraídos dos jogos/anime.

## Retomar desenvolvimento
Leia [CONTINUAR.md](CONTINUAR.md) para o estado do projeto, decisões, links dos builds e próximas tarefas. [AGENTS.md](AGENTS.md) orienta novas sessões de desenvolvimento.

## Testar primeiro no iPhone
O iPhone é a plataforma prioritária. Consulte [instalação e checklist](docs/IOS_TEST.md) e [Actions](https://github.com/sugyua/jujutsu-rpg/actions). O IPA depende de build bem-sucedido e assinatura pessoal. Windows é mantido como alvo secundário, com build manual.

## Executar no PC
1. Instale Godot 4.4.1 (editor padrão, sem .NET): https://godotengine.org/download/archive/4.4.1-stable/
2. Clone este repositório ou baixe o ZIP de código.
3. Importe project.godot no Godot e pressione F6 apenas se a cena estiver aberta; F5 executa o projeto principal.
4. Conecte o DualSense. O protótipo também oferece teclas de diagnóstico.

## Controles iniciais (inspirados no layout do Destinia existente)
| Ação | DualSense | GameSir X5 Lite | Teclado |
|---|---|---|---|
| Mover | Analógico esquerdo / D-pad | Mesmo | WASD/setas |
| Atacar | Cruz | A | J/espaço |
| Golpe pesado | Quadrado | X | K |
| Esquiva | Círculo | B | L |
| Bolsa / comércio no acampamento | Triângulo | Y | E |
| Poção HP / EA | L1/R1 | LB/RB | 1/2 |
| Punho Divergente / Reforço | RS esquerda/direita | Mesmo | 3/4 |
| Menu | Options | Menu | Esc |
| Save local | Create | View (se reconhecido) | F5 |
| Navegar/confirmar/voltar | D-pad ou analógico, Cruz, Círculo | D-pad ou analógico, A, B | Setas, J, L |

Black Flash: acertar um segundo ataque quando o aviso aparecer após o primeiro golpe. Menus pausam a simulação. Inimigos reaparecem; recolha loot aproximando-se dele. Comércio perto do acampamento.

## Escopo
- Mapa de treinamento com arte geométrica provisória, câmera, colisões e três categorias de inimigos.
- Combate, esquiva, dois feitiços, Black Flash, XP, nível 20, atributos, equipamentos de luvas, ouro, poções, comércio e save local com backup.
- Sem versão Web e sem emulação. O mesmo projeto Godot será usado nos exports nativos.
- A lógica foi escrita para o novo projeto, tomando como referência o modelo de XP e controles do Destinia existente; não foi copiado o motor ARM.
- Sem cross-save Google Drive nesta versão; iOS ainda exige exportação Xcode, assinatura e testes no aparelho. Nenhum IPA ou EXE pré-compilado está incluído.
- CI Windows inicial passou; testes de lógica e smoke na execução iOS passaram, mas exportação Xcode falhou. Nenhum IPA ou teste físico confirmado. Consulte CONTINUAR.md e Actions.

## Testes
`godot --headless --path . --editor --import --quit`
`godot --headless --path . --script res://tests/test_rpg.gd`

Veja [GAME_DESIGN.md](GAME_DESIGN.md) para requisitos. [CHANGELOG.md](CHANGELOG.md) registra versões.
