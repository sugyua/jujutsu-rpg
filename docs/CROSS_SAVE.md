# Cross-save — mesmo save no PC e no iPhone

O Jujutsu RPG salva o progresso no Google Drive, na conta Google do
jogador. Jogou no PC, continua no iPhone — e o contrário também.
O jogo continua funcionando offline: sem internet, tudo fica guardado
no aparelho e sincroniza quando a internet voltar.

> **Status:** só o código existe. Nenhum projeto Google Cloud foi
> criado, nenhum login real foi testado e o vai-e-volta PC/iPhone
> ainda não foi testado. Ver `CROSS_SAVE_SETUP.md` para configurar.

## Como funciona (simples)

1. O save local continua igual: JSON v1 em `user://save-v1.json`,
   com backup e autosave de 15 segundos (`scripts/save_store.gd`).
2. O `scripts/cloud_save.gd` é um "envelope" por cima do save local:
   ele lê o save com `SaveStore.load_state()`, envia para o Drive e
   baixa de volta quando preciso. Ele **não muda** o formato do save.
3. O save na nuvem fica na pasta privada `appDataFolder` do Drive.
   Só o nosso jogo enxerga esses arquivos — eles não aparecem no
   Drive do jogador nem podem ser abertos por outros aplicativos.
4. Cada envio recebe um número de **revisão** (1, 2, 3...), guardado
   junto com o arquivo no Drive e num arquivo local
   (`user://cloud-save-meta.json`). É a revisão que decide o que fazer.

## Quando sincroniza

- Ao entrar no jogo.
- Nos checkpoints.
- Ao pausar e ao sair (tenta, mas não depende só disso).
- No botão de sincronizar (manual).
- A cada mudança do save local (inclusive o autosave), com um
  intervalo mínimo de 30 segundos entre envios.

## Fluxo PC → iPhone

1. No PC, jogue normalmente. O save sobe para o Drive sozinho.
2. No iPhone, abra o jogo. Na entrada, ele baixa o save do Drive.
3. Continue de onde parou. Ao jogar no iPhone, o save volta para o
   Drive — e o PC baixa na próxima vez.

O fluxo iPhone → PC é o mesmo, ao contrário.

## Offline (sem internet)

- Jogar offline funciona normalmente: o save local não depende da
  nuvem.
- Cada mudança do save entra numa **fila persistente**
  (`user://cloud-save-queue.json`). A fila sobrevive a fechar o jogo.
- Quando a internet volta, a fila é enviada em ordem.
- Só o save mais novo da fila precisa subir: se você jogou 1 hora
  offline, sobe o save final, não 240 cópias.
- Se o envio falhar 5 vezes, ele continua na fila e o jogo avisa —
  nada é apagado sem ter sido enviado.

## Conflito (mudou nos dois aparelhos ao mesmo tempo)

Exemplo: você jogou no PC offline e no iPhone offline, e os dois
saves mudaram desde a última sincronização.

1. O jogo compara a revisão remota com a revisão-base local.
   Os dois lados mudaram → é conflito.
2. **Nada é sobrescrito.** Os dois saves são guardados em arquivos
   separados: `user://save-conflict-local.json` (deste aparelho) e
   `user://save-conflict-remote.json` (do outro aparelho).
3. O jogo mostra a tela de escolha ao jogador: qual save manter —
   o deste aparelho ou o do outro.
4. A escolha do jogador vale: o save escolhido vira o save atual e
   é enviado para a nuvem. O outro fica guardado nos arquivos de
   conflito até a próxima sincronização bem-sucedida.

## O que NUNCA acontece

- **Nunca sobrescreve em silêncio:** se os dois lados mudaram, o
  jogo para e pede a escolha do jogador.
- **Nunca mescla moedas/itens sozinho:** não soma ouro, não junta
  bolsas, não mistura atributos. O save é sempre um ou outro,
  inteiro, escolhido pelo jogador.
- **Nunca apaga o save local ao sair da conta:** sair do Google só
  apaga os tokens deste aparelho. O save local continua lá.
- **Nunca envia save inválido:** o save é validado com
  `RPG.valid()` antes de subir e depois de baixar. Se o save do
  Drive estiver inválido, o save local é preservado e o jogo avisa.

## O que o jogador vê na tela

O jogo mostra o estado do cross-save com `CloudSave.status_text()`:

| Estado | O que aparece |
|---|---|
| Desligado (sem configuração) | "Cross-save desligado (sem configuração)." |
| Sem login | "Cross-save desligado. Faça login no Google." |
| Sem internet | "Sem internet. O progresso fica guardado e sincroniza depois." |
| Sincronizado | "Progresso sincronizado com o Google Drive." |
| Pendente | "Sincronização pendente. Vai enviar quando houver internet." |
| Conflito | "O progresso mudou no PC e no iPhone. Escolha qual manter." |
| Erro | "Erro na sincronização: (motivo)." |

## Arquivos envolvidos

| Arquivo | Para quê |
|---|---|
| `scripts/cloud_save.gd` | Todo o cross-save: login, Drive, fila, conflito. |
| `scripts/save_store.gd` | Save local (não mexido por este item). |
| `scripts/rpg.gd` | Validação do save (não mexido por este item). |
| `cloud_save_config.json` | Credenciais do Google — **fora do repositório**, ver `CROSS_SAVE_SETUP.md`. |
| `user://cloud-save-meta.json` | Revisão, revisão-base e último sync (local, por aparelho). |
| `user://cloud-save-queue.json` | Fila offline de envios (local, por aparelho). |
| `user://cloud-tokens.json` | Tokens do Google deste aparelho (local, por aparelho). |
| `user://save-conflict-local.json` | Cópia do save local em conflito. |
| `user://save-conflict-remote.json` | Cópia do save remoto em conflito. |

## Limitações conhecidas (honestas)

- **Janela de corrida:** a checagem "o remoto mudou?" e o envio são
  dois passos separados. Se dois aparelhos enviarem no mesmo segundo,
  o segundo pode não ver o primeiro a tempo. O conflito aparece na
  próxima sincronização — e aí os dois saves são preservados. Não há
  perda silenciosa, mas o conflito pode demorar um sync para aparecer.
- **Tokens no PC/iPhone:** os tokens ficam em `user://` (pasta do
  jogo) até existir o plugin nativo de armazenamento seguro
  (Keychain no iOS, Credential Manager/DPAPI no Windows). O `user://`
  não vai para o repositório, mas não é o cofre do sistema — trocar
  antes de publicar.
- **Um save por conta:** o cross-save sincroniza um único save
  (o `save-v1.json`) por conta Google. Não há vários perfis na nuvem
  nesta versão.
- **Login no iOS precisa do SDK nativo do Google** (plugin Godot),
  que ainda não existe neste projeto. No PC, o login já é feito pelo
  próprio `cloud_save.gd` (PKCE no navegador).
- **Sem teste real ainda:** nada disto foi testado com uma conta
  Google de verdade, nem no PC nem no iPhone.
