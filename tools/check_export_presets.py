#!/usr/bin/env python3
"""JUJ-10: trava dos export presets — sem segredos e versão coerente.

Confere, sem depender do Godot:
1. `export_presets.cfg` existe e tem os presets Windows Desktop e iOS.
2. Nenhuma opção sensível (senha, keystore, identidade de assinatura,
   chave de criptografia, token) está preenchida no preset versionado.
   No Godot 4 esses valores vivem em `.godot/export_credentials.cfg`
   (ignorado pelo git) ou em variáveis de ambiente do CI — nunca aqui.
3. A versão do preset iOS (`application/short_version`) bate com
   `config/version` do `project.godot`.
4. O `.gitignore` cobre os padrões de assinatura/segredo.
5. Nenhum arquivo com nome de certificado/chave/keystore/`.env` existe
   na árvore do repositório (fora de `.git/`).

Uso: `python3 tools/check_export_presets.py [raiz]` — sai 0 se estiver
tudo certo, 1 listando cada problema encontrado.
"""

import configparser
import os
import re
import sys

PRESETS_ESPERADOS = {"Windows Desktop", "iOS"}
CHAVES_SENSIVEIS = (
    "password",
    "keystore",
    "code_sign_identity",
    "encryption",
    "secret",
    "token",
    "credential",
    "private_key",
)
PADROES_GITIGNORE = (
    "/.godot/",
    "*.keystore",
    "*.jks",
    "*.p12",
    "*.pem",
    "*.key",
    "*.cer",
    "*.mobileprovision",
    ".env",
)
NOME_SUSPEITO = re.compile(
    r"\.(p12|pem|key|cer|crt|keystore|jks|mobileprovision|provisionprofile)$"
    r"|(^|/)\.env($|\.)"
    r"|export_credentials\.cfg$",
    re.IGNORECASE,
)


def ler_cfg(caminho):
    parser = configparser.ConfigParser(interpolation=None, strict=False)
    parser.optionxform = str  # preserva maiúsculas das chaves
    with open(caminho, encoding="utf-8") as fh:
        conteudo = fh.read()
    # project.godot começa com `config_version=5` fora de seção.
    parser.read_string("[__raiz__]\n" + conteudo)
    return parser


def valor_limpo(bruto):
    return bruto.strip().strip('"').strip()


def main():
    raiz = sys.argv[1] if len(sys.argv) > 1 else "."
    problemas = []

    presets_path = os.path.join(raiz, "export_presets.cfg")
    if not os.path.isfile(presets_path):
        print("ERRO export_presets.cfg não encontrado")
        return 1
    presets = ler_cfg(presets_path)

    nomes = set()
    versao_ios = None
    for secao in presets.sections():
        if re.fullmatch(r"preset\.\d+", secao):
            nome = valor_limpo(presets.get(secao, "name", fallback=""))
            if nome:
                nomes.add(nome)
        for chave, bruto in presets.items(secao):
            valor = valor_limpo(bruto)
            if any(trecho in chave.lower() for trecho in CHAVES_SENSIVEIS):
                if valor and valor.lower() not in ("false", "0"):
                    problemas.append(
                        f"opção sensível preenchida no preset: [{secao}] {chave}"
                    )
            if chave == "application/short_version":
                versao_ios = valor
            if chave == "application/bundle_identifier" and not valor:
                problemas.append("bundle_identifier do iOS está vazio")

    faltando = PRESETS_ESPERADOS - nomes
    if faltando:
        problemas.append(f"presets esperados ausentes: {sorted(faltando)}")
    if "Android" not in nomes:
        print("INFO sem preset Android (ver docs/juj-10-export-presets-2026-12-15.md)")

    projeto = ler_cfg(os.path.join(raiz, "project.godot"))
    versao_projeto = valor_limpo(
        projeto.get("application", "config/version", fallback="")
    )
    if versao_ios and versao_projeto and versao_ios != versao_projeto:
        problemas.append(
            f"versão divergente: project.godot={versao_projeto} "
            f"preset iOS short_version={versao_ios}"
        )

    gitignore_path = os.path.join(raiz, ".gitignore")
    linhas = set()
    if os.path.isfile(gitignore_path):
        with open(gitignore_path, encoding="utf-8") as fh:
            linhas = {linha.strip() for linha in fh}
    for padrao in PADROES_GITIGNORE:
        if padrao not in linhas:
            problemas.append(f".gitignore sem o padrão {padrao}")

    for dirpath, dirnames, filenames in os.walk(raiz):
        if ".git" in dirnames:
            dirnames.remove(".git")
        for nome in filenames:
            rel = os.path.relpath(os.path.join(dirpath, nome), raiz)
            if nome == ".env.example":
                continue
            if NOME_SUSPEITO.search(rel.replace(os.sep, "/")):
                problemas.append(f"arquivo suspeito na árvore: {rel}")

    if problemas:
        for problema in problemas:
            print(f"ERRO {problema}")
        return 1
    print(
        f"OK presets {sorted(nomes)} sem segredos; "
        f"versão {versao_projeto} coerente; .gitignore cobre assinatura"
    )
    return 0


if __name__ == "__main__":
    sys.exit(main())
