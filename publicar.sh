#!/bin/bash
# QBEX Drive — publica o ponto fixo de atualizacao no GitHub.
#
# Uso:  ./publicar.sh SEU_USUARIO_GITHUB
#
# Pre-requisito (passo que so o Bruno faz): conta criada em github.com
# e login feito nesta maquina com:  gh auth login
#
# O que o script faz:
#   1. Troca USUARIO_GITHUB pelo usuario real em versao.json e README.md.
#   2. Cria o repositorio PUBLICO "qbex-drive" (se ainda nao existir).
#   3. Faz o primeiro commit (so versao.json, README.md e .gitignore —
#      APK nunca entra no git) e da push.
#   4. Liga o GitHub Pages na branch main (raiz) — e dai que sai o
#      endereco fixo do versao.json.
#   5. Cria a Release v15 com o APK atual como asset.
#
# Nao mexe em nenhuma credencial: usa a sessao do `gh` ja logada.
set -e
cd "$(dirname "$0")"

USUARIO="${1:-}"
if [ -z "$USUARIO" ]; then
  echo "Uso: ./publicar.sh SEU_USUARIO_GITHUB" >&2
  exit 1
fi

APK="$HOME/workspace/qbex-drive/qbex-instalador-v15.apk"
[ -f "$APK" ] || { echo "APK nao encontrado: $APK" >&2; exit 1; }

gh auth status >/dev/null 2>&1 || {
  echo "O gh nao esta logado. Rode antes: gh auth login" >&2
  exit 1
}

# 1) Usuario real nos arquivos do feed.
sed -i "s/USUARIO_GITHUB/$USUARIO/g" versao.json README.md

# 2) Repositorio (idempotente: ignora erro se ja existir).
gh repo create "$USUARIO/qbex-drive" --public \
  --description "QBEX Drive - ponto fixo de atualizacao (feed de versoes + APKs nas Releases)" \
  2>/dev/null || echo "Repositorio ja existe - seguindo."

# 3) Primeiro commit + push.
[ -d .git ] || git init -b main
git add versao.json README.md .gitignore publicar.sh
git commit -m "feed: versao.json inicial (v15, versionCode 16)" 2>/dev/null \
  || echo "Nada novo para commitar."
git remote remove origin 2>/dev/null || true
git remote add origin "https://github.com/$USUARIO/qbex-drive.git"
git push -u origin main

# 4) GitHub Pages a partir da branch main (raiz do repositorio).
gh api -X POST "repos/$USUARIO/qbex-drive/pages" \
  -f "source[branch]=main" -f "source[path]=/" >/dev/null 2>&1 \
  || echo "Pages ja ligado ou precisa ligar na mao: Settings > Pages > main / (root)."

# 5) Release v15 com o APK como asset (limite por asset: 2 GB; o APK tem ~160 MB).
gh release create v15 "$APK" --repo "$USUARIO/qbex-drive" \
  --title "QBEX Drive v15" \
  --notes "Instalador v15 (versionCode 16). SHA-256 no versao.json." \
  2>/dev/null || echo "Release v15 ja existe - confira os assets no site."

echo
echo "PRONTO. Endereco fixo do feed (vai na constante QBEX_UPDATE_URL):"
echo "  https://$USUARIO.github.io/qbex-drive/versao.json"
echo "Confira abrindo esse endereco no navegador em alguns minutos (o Pages demora a primeira vez)."
