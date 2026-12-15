# Checklist de teste físico no iPhone — Jujutsu RPG

Roteiro passa/falha para validar um IPA no aparelho real. Serve para
qualquer versão (a atual em preparação é a 0.0.5, ainda sem IPA — ver
[IOS_TEST.md](IOS_TEST.md)); preencha a identificação abaixo a cada
teste e copie a tabela de registro para onde o resultado for anotado
(issue, hub ou nota pessoal).

> Por que este roteiro existe: build verde no CI não prova nada no
> aparelho. As lições vêm do Destinia (issue #25): medição de FPS sem
> contexto térmico engana, save só é confiável depois de fechar e
> reabrir o app, e "instalou" não é "jogou". Cada item abaixo tem um
> critério objetivo de passa/falha — anote o que aconteceu, não só o
> ✓.

## Identificação do teste (preencher antes de começar)

| Campo | Valor |
|---|---|
| Versão / build do IPA | (ex.: 0.0.5 / 5 — conferir em Ajustes do app ou no nome do artefato) |
| Origem do IPA | (artefato do Actions run nº ___ / release ___ / loja) |
| SHA-256 conferido? | (sim/não; hash anotado onde) |
| Instalação | (por cima da versão ___ sem apagar / instalação limpa) |
| iPhone / iOS | (modelo e versão do iOS) |
| Bateria no início / fim | (% e se estava carregando) |
| Controle | (só toque / GameSir X5 Lite / outro) |
| Data e duração da sessão | |

## 1. Instalação e primeira abertura

- [ ] **Instala por cima sem apagar** (se já havia versão anterior):
  passa se o app atualiza mantendo ícone e dados; falha se exigir
  apagar o app ou se o save antigo sumir (ver item 5).
- [ ] **Abre sem crash** em até ~10 s até a tela jogável: passa se
  chega à arena; falha se fechar sozinho, travar em tela preta/branca
  ou pedir permissão inesperada (anote qual).
- [ ] **Paisagem e HUD inteiro**: passa se o jogo ocupa a tela em
  horizontal, sem corte de HUD, barras ou botões de toque, inclusive
  na área do notch/Dynamic Island; falha se algo ficar cortado ou
  ilegível (foto da tela ajuda).
- [ ] **Versão exibida confere**: o rodapé do jogo mostra a versão
  esperada (ex.: `v0.0.5`); falha se mostrar versão antiga — sinal de
  IPA errado ou instalação que não atualizou.

## 2. Controles de toque (sem controle físico conectado)

Os botões de toque só aparecem sem controle conectado
(`scripts/arena.gd`). Teste cada um:

- [ ] **Analógico virtual** move nas 4 direções e para ao soltar;
  falha se o personagem continuar andando sozinho ou se o analógico
  "grudar" num dedo.
- [ ] **ATQ** ataca, **FORTE** dá golpe pesado, **ESQ** esquiva
  (custa 5 EA): passa se cada botão responde ao toque sem atraso
  perceptível; falha se precisar tocar duas vezes.
- [ ] **Multitouch**: mover com um dedo e atacar/esquivar com outro ao
  mesmo tempo funciona; falha se um toque cancelar o outro.
- [ ] **BOLSA** abre a bolsa/comércio; nos menus, tocar na linha
  seleciona, **OK** confirma e **VOLTAR** volta; falha se alguma tela
  ficar sem saída pelo toque.
- [ ] **HP / EA** usam as poções correspondentes (com poção no
  inventário); falha se beber a poção errada ou nenhuma.
- [ ] **PUNHO / REF** disparam Punho Divergente e Reforço (caminhos
  legados do toque); anote se algo inesperado acontecer junto.
- [ ] **MENU** abre a pausa e **SAVE** salva manualmente (com alguma
  confirmação visível); falha se não houver retorno visual do save.

## 3. Controle físico (GameSir X5 Lite ou equivalente)

- [ ] Conectar o controle **esconde os botões de toque** e o analógico
  esquerdo move; falha se os dois esquemas ficarem ativos ao mesmo
  tempo.
- [ ] **A** ataque, **X** pesado, **B** esquiva, **Y** bolsa/interagir.
- [ ] **L1/R1** feitiços 1 e 2; **L2/R2** feitiços 3 e 4; **L2+R2
  juntos** (dentro de 0,25 s) abrem a Expansão de Domínio **sem**
  disparar os feitiços 3 e 4 antes — este é um risco conhecido do
  código, anote exatamente o que aconteceu.
- [ ] **D-pad ↑/↓** poções de HP/EA (não movimento); nos menus, D-pad
  ↑/↓ navega.
- [ ] **Start** abre o menu, **Back/Select** salva.
- [ ] **Desconectar e reconectar** no meio do jogo: passa se o jogo
  volta ao toque ao desconectar e ao controle ao reconectar, sem
  travar nem exigir reiniciar o app.

## 4. Jogabilidade mínima (sessão de ~20 minutos)

- [ ] Derrotar pelo menos um inimigo, recolher ouro/loot, subir de
  nível e equipar um item.
- [ ] Viajar pelos 3 mapas pelo portal (Treino → Floresta Amaldiçoada
  → Cidade em Ruínas) sem travar nas transições.
- [ ] Falar com um NPC e aceitar/entregar uma missão; comprar ou
  vender com o Takuma.
- [ ] **Som**: ligar som e música no menu de pausa e ouvir de verdade
  (o áudio é sintetizado e começa desligado; nunca foi ouvido em
  aparelho). Anote volume, chiado, atraso entre ação e som e se a
  trilha incomoda. Falha se não sair som nenhum com os dois ligados.
- [ ] **Pixel art legível** na tela do iPhone: sprites distinguíveis,
  barra de vida sem cobrir o sprite do inimigo, texto legível sem
  zoom. Foto da tela se algo estiver ruim.

## 5. Save e ciclo de vida do app

- [ ] **Autosave**: jogar, esperar >15 s, fechar o app pela multitarefa
  (arrastar para cima), reabrir — passa se o progresso (nível, ouro,
  mapa) estiver lá.
- [ ] **Save manual** (SAVE/Back), fechar e reabrir: mesmo critério.
- [ ] **Suspender/retomar**: bloquear a tela ou trocar de app por
  1 minuto e voltar — passa se continuar de onde parou, sem crash e
  sem o personagem andando sozinho.
- [ ] **Atualização por cima preserva o save** (quando houver versão
  anterior instalada): o progresso da versão antiga continua na nova.
  Este item só pode ser marcado num teste de atualização de verdade.

## 6. Desempenho e térmico (lições do Destinia)

Não existe contador de FPS no jogo hoje, então a medição é
qualitativa mas estruturada — o objetivo é comparar versões, não
cravar um número:

- [ ] **Fluidez**: nos 3 mapas, o movimento e o combate parecem
  fluidos ou há engasgos? Anote onde engasga (mapa cheio, muitos
  inimigos, transição) e se é constante ou em picos.
- [ ] **Sessão longa**: jogar 20 minutos seguidos. Anote aos 5, 10 e
  20 min: o aparelho esquentou? (frio / morno / quente / desconfortável
  de segurar) e a fluidez piorou com o tempo? Piora progressiva é
  sinal de throttling térmico — foi assim que o Destinia mascarou o
  problema de FPS.
- [ ] **Bateria**: % no início e no fim dos 20 min, sem carregar
  durante o teste. Queda muito acima do normal de um jogo 2D leve
  merece registro.
- [ ] **Brilho**: o iOS reduziu o brilho sozinho durante a sessão?
  (sinal térmico, anotar em que minuto).

## 7. Registro do resultado

Copie e preencha ao fim de cada teste:

```text
Teste físico Jujutsu RPG — <versão/build> — <data>
Aparelho/iOS: ___  Instalação: por cima de ___ / limpa  Duração: ___
Passou: instalação / toque / controle / jogabilidade / save / desempenho
Falhou: <item + o que aconteceu, com foto/vídeo se der>
Térmico/bateria: ___% → ___% em 20 min; aparelho frio/morno/quente
Veredito: aprovado para publicar / aprovado com ressalvas / reprovado
```

Um teste só conta como **aprovado para publicar** se as seções 1, 2
(ou 3, se o uso for só com controle) e 5 passarem inteiras e a 6 não
tiver piora térmica progressiva. Falha em save ou crash na abertura
reprova a versão, mesmo com o resto verde.
