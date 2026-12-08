# Checklist — Verificação do IPA Jujutsu RPG 0.0.4

Data: 2026-12-07. Versão: **0.0.4** (build 4).
Artefato: `JujutsuRPG-iOS-0.0.4-unsigned` — run #7 do workflow "Native iPhone prototype" (47895313892), **PASSOU** em 2026-12-07 ~15:57.
**IPA ainda NÃO baixado.** Este checklist é só local; nada publicado.

> Nota: o `RELATORIO-0.0.4.md` termina no registro da correção do run #6 (PR #2 aberto, não mergeado). Ele ainda NÃO registra o merge do PR #2 nem o run #7 verde — este checklist não duplica o relatório, só registra o que falta a partir do run #7.

## 1. Dados esperados do artefato (conferir no download)

| Item | Valor esperado |
|---|---|
| Nome do artefato | `JujutsuRPG-iOS-0.0.4-unsigned` |
| Run | #7 — 47895313892, workflow "Native iPhone prototype" |
| Tamanho do IPA | **22.920.475 bytes (~21,9 MB)** |
| Expira em | **21/12/2026** — baixar antes dessa data |
| Versão no IPA | 0.0.4 / CFBundleVersion 4 |

## 2. Download do IPA (falta — precisa do navegador)

- [ ] Baixar o artefato `JujutsuRPG-iOS-0.0.4-unsigned` pelo navegador, logado como **sugyua** em github.com/sugyua/jujutsu-rpg/actions/runs/47895313892.
- [ ] Não tentar baixar por `curl` sem token: a API pública está com rate limit e o log do run já devolveu 403 sem autenticação.
- [ ] O artefato vem como ZIP — descompactar e guardar o `.ipa` em `~/workspace/jujutsu-rpg-0.0.4/` (ou na pasta de downloads da publicação).
- [ ] Conferir que dentro do ZIP há também o `SHA256SUMS.txt` (o workflow gera um; se não houver, gerar o SHA256 local e anotar aqui).

## 3. Conferência do arquivo baixado

- [ ] Tamanho exato: `22.920.475` bytes.
  ```bash
  ls -l JujutsuRPG-iOS-0.0.4-unsigned.ipa
  stat -f %z JujutsuRPG-iOS-0.0.4-unsigned.ipa   # macOS
  stat -c %s JujutsuRPG-iOS-0.0.4-unsigned.ipa   # Linux
  ```
- [ ] SHA256 do arquivo:
  ```bash
  shasum -a 256 JujutsuRPG-iOS-0.0.4-unsigned.ipa
  ```
- [ ] Comparar com o `SHA256SUMS.txt` do artefato:
  ```bash
  shasum -a 256 -c SHA256SUMS.txt
  ```
  Tem que dar `OK`. Se o hash não bater, **não publicar** — baixar de novo.
- [ ] Anotar o SHA256 conferido aqui: `SHA256: ________________________________________________`

## 4. Limite de upload do GitHub — OK para upload web

- O upload web do GitHub (Add file > Upload files, ou release) recusa arquivos **acima de 25 MB**.
- Este IPA tem **22.920.475 bytes (~21,9 MB) — ABAIXO do limite**, então o **upload pela web deve funcionar** (diferente do Card Collector, ~68–71 MB, que precisou de pré-release + git no Codespace).
- Se mesmo assim a web recusar, alternativa: subir via pré-release temporária + git (mesmo caminho usado no Card Collector).

## 5. Publicação na loja (depois do download conferido)

- [ ] Subir o IPA para `downloads/jujutsu-rpg/0.0.4/` no repo `sugyua-store` (ou o caminho que a loja usa hoje).
- [ ] Atualizar a `source.json` da loja: entrada Jujutsu RPG 0.0.4 no topo (versão `0.0.4`, build `4`, tamanho `22920475`, SHA256 conferido no item 3, URL de download), mantendo a 0.0.3 abaixo.
- [ ] Conferir o link cru do IPA (HTTP 200) de forma independente.
- [ ] Não preencher a `source.json` com dados inventados — só os valores reais do IPA baixado (regra do AGENTS.md).

## 6. Teste no iPhone — passos para o Marcio

Pré-requisito: SideStore instalada; não apagar a 0.0.3.

- [ ] Abrir a SideStore, atualizar a fonte (puxar para atualizar) até a 0.0.4 aparecer.
- [ ] Instalar a 0.0.4 **por cima da 0.0.3, sem apagar o app** — o save antigo tem que continuar lá.
- [ ] Abrir o jogo e confirmar que abre sem travar (o run #6 falhava no import dos scripts; o #7 corrigiu isso).
- [ ] Mapas: viajar pelos 3 mapas (Treino → Floresta Amaldiçoada → Cidade em Ruínas) pelo portal.
- [ ] Chefões: lutar com Mahito (Floresta) e Jogo (Cidade).
- [ ] Missões e NPCs: aceitar e entregar uma missão; falar com Takuma, o Vendedor (comprar/vender).
- [ ] Atalhos no controle (GameSir X5 Lite): L1/R1 lançam feitiços 1 e 2; L2/R2 lançam feitiços 3 e 4 (com 0,25 s de atraso); L2+R2 juntos abrem a Expansão de Domínio sem disparar os outros dois.
- [ ] Poções no D-pad (cima = HP, baixo = EA) — não nas teclas L1/R1.
- [ ] Som: ligar no menu de pausa (item 6 Som, item 7 Música) e **ouvir** — o som nunca foi ouvido em nenhuma versão. Anotar: volume, chiado, atraso, trilha repetitiva.
- [ ] Pixel art: os sprites novos aparecem? A barra de vida cobre o topo do sprite do inimigo (6 px)?
- [ ] Cross-save: fica desligado sem configuração — esperado; não é bug. Não tentar ligar sem o projeto Google Cloud.

## 7. O que ainda NÃO está provado (só o teste prova)

- Que o IPA 0.0.4 instala e abre no iPhone (run verde ≠ teste no aparelho).
- Som e música (nunca ouvidos).
- Atalhos L1/R1/L2/R2 e Domínio no controle de verdade.
- Pixel art legível na tela.
- Que o save da 0.0.3 sobrevive à instalação por cima.

## Estado atual (2026-12-07 ~16:00)

- [x] PR #1 mergeado na main (merge c7cc8ba).
- [x] Run #6 falhou (erro de parse em controls.gd/cloud_save.gd) — correção feita.
- [x] PR #2 mergeado na main (merge 3886472).
- [x] Run #7 PASSOU (job test-and-build, 1m30s).
- [ ] IPA baixado — **FALTA (navegador logado como sugyua)**.
- [ ] SHA256 conferido — falta.
- [ ] Publicado na loja — falta.
- [ ] Testado no iPhone pelo Marcio — falta.
