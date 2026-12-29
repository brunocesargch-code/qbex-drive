# QBEX Drive — ponto fixo de atualização

Este repositório público é o **endereço fixo** que o aplicativo QBEX Drive
consulta para saber se há versão nova:

- **`versao.json`** (este arquivo, servido pelo GitHub Pages) — o instalador
  baixa este JSON, compara o campo `versao` (versionCode) com o instalado e,
  se houver versão maior, baixa o APK do campo `apkUrl`, confere o `sha256`
  publicado e a **assinatura** (tem que ser a keystore do QBEX) antes de
  instalar. APK com hash ou assinatura diferente é descartado.
- **APKs** — publicados como *assets* das **Releases** deste repositório
  (o GitHub bloqueia arquivos acima de 100 MB no git; o limite por asset de
  Release é 2 GB, e o APK do instalador tem ~160 MB).

Endereço que vai gravado no aplicativo (constante `QBEX_UPDATE_URL`):

```
https://brunocesargch-code.github.io/qbex-drive/versao.json
```

## Como publicar uma versão nova

1. Atualize `versao.json`: `versao` = novo versionCode, `apkUrl` = URL do
   asset da nova Release, `sha256` = hash do APK novo, `notas` = o que mudou.
2. `git add versao.json && git commit -m "feed: vXX" && git push`
3. Crie a Release com a tag da versão e anexe o APK:
   `gh release create vXX ~/caminho/qbex-instalador-vXX.apk --title "QBEX Drive vXX"`

## Apps do pacote

O campo `apps` do `versao.json` segue o formato
`[{"pkg": "...", "versao": N, "url": "...", "sha256": "..."}]` e serve para
atualizar apps que o QBEX gerencia. O instalador só aceita o APK se a
assinatura for **idêntica à do app já instalado** na central. Hoje está
vazio: nenhum app entra no feed sem o APK oficial correspondente em mãos.
