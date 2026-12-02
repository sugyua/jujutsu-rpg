# Jujutsu RPG — Documento de design

Status: planejamento inicial. Projeto de fã, não oficial. Nome de trabalho: Jujutsu RPG.

## Visão
Action RPG 2D em pixel art, com combate em tempo real e exploração em perspectiva superior, inspirado na experiência de Destinia (Gamevil). Desenvolver código e recursos originais, sem reutilizar código ou arquivos proprietários de Destinia.

## Decisões confirmadas
- Protagonista fixo: Yuji Itadori.
- Referência de jogabilidade: Destinia.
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
- Motor proposto: Godot 4 / GDScript; PC inicialmente, com controles adaptáveis a Android e iOS. Exportação iOS requer ambiente de build apropriado.

## Primeira versão jogável (meta proposta)
- Yuji com movimentação, combo básico, esquiva, Punho Divergente e Black Flash.
- Um mapa de teste com colisões, inimigos, HUD de vida/energia e experiência.
- Depois: três mapas, seis tipos de inimigos, dois chefões, oito habilidades e nível máximo 20.
- Implementar em etapas e testar cada sistema antes de aumentar o escopo.

## Ordem de implementação
1. Projeto Godot, cena de teste, entradas e câmera.
2. Controlador de Yuji, combate e estados de animação.
3. Inimigos orientados a dados com as três categorias.
4. Vida, energia, experiência, loot e interface.
5. Habilidades e progressão.
6. Mapas, missões, chefões e salvamento.
7. Recursos visuais e áudio originais, testes e exportações.

## Direitos e publicação
O projeto é uma adaptação de fã não oficial. Não incluir arquivos extraídos dos jogos, anime ou mangá. A publicação ou distribuição de uma adaptação com personagens, marcas e outros elementos protegidos depende das permissões aplicáveis. Antes de lançar, avaliar licenciamento ou substituir elementos protegidos por um universo original. Não definir licença aberta para conteúdo de terceiros.
