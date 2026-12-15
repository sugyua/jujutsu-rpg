# JUJ-9 — Smoke test de cenas headless (2026-12-15)

Tarefa do backlog: script/CI carrega as cenas principais e lista
sucessos/erros (dependia da JUJ-3, concluída).

## O que já existia

O workflow `validar.yml` (JUJ-3) já subia só a cena principal
(`scenes/arena.tscn`, 120 frames) e reprovava em `SCRIPT ERROR:` /
`Parse Error:`. As outras cenas — `map_city.tscn` e `map_forest.tscn`,
que usam o mesmo `scripts/arena.gd` com outro nome de nó — nunca eram
carregadas no CI: um `.tscn` quebrado ou um caminho de script errado
nelas só apareceria jogando.

## O que entrou

- `tests/test_cenas.gd`: descobre automaticamente todo `.tscn` em
  `res://scenes` (cena nova entra sozinha, sem editar lista),
  instancia uma por vez, deixa rodar 30 frames, libera e imprime
  `OK <cena> (30 frames)` ou `ERRO <cena>: <motivo>`. No fim imprime
  o total e sai com código 1 se alguma falhar (nenhuma cena encontrada
  também é falha, para a descoberta vazia não passar em silêncio).
- Passo novo no job `validar` do `validar.yml`, depois do smoke da
  cena principal: roda o script, reprova se o log tiver
  `SCRIPT ERROR:`, `Parse Error:` ou linha `ERRO `, e conta as linhas
  `OK ` no log do CI.

## Prova negativa (achou um buraco, corrigido)

Uma cena temporária com `ext_resource` para script inexistente passou
no CI na primeira versão: o Godot carrega o `.tscn` quebrado, instancia
o nó sem script e o smoke imprimia `OK`. Correção no próprio script:
antes de carregar, conferir se todo caminho `res://` declarado no
texto da cena existe (`ResourceLoader.exists`); faltando, é `ERRO` e
código de saída 1. Com a correção a mesma cena quebrada reprovou o CI;
removida ela, o PR voltou a verde.

## Limites honestos

- 30 frames provam carga, `_ready` e os primeiros `_process` de cada
  cena; não provam jogabilidade, troca de mapa em jogo nem entrada do
  jogador (isso é o checklist físico da JUJ-11).
- Erro de script durante os frames não muda o código de saída do
  Godot sozinho — quem reprova é o grep do passo no CI, igual ao
  smoke que já existia.
- Como as três cenas compartilham `arena.gd`, o ganho hoje é cobrir
  os três `.tscn` e os três nomes de nó; o valor cresce quando houver
  cenas com scripts próprios.
