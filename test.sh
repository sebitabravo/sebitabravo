#!/usr/bin/env bash
# Protege el README: un bot reescribe la línea AURA a diario y las imágenes rotas no avisan.
set -euo pipefail
cd "$(dirname "$0")"

fail() {
  printf 'FAIL  %s\n' "$1" >&2
  exit 1
}

[ "$(grep -c '<!-- AURA:START -->.*<!-- AURA:END -->' README.md)" -eq 1 ] || fail 'falta la línea AURA que edita update-readme.yml'

while read -r asset; do
  [ -s "$asset" ] || fail "no existe la imagen $asset"
done < <(grep -oE 'assets/[A-Za-z0-9._-]+' README.md | sort -u)

# Imágenes locales: un servicio externo caído deja el perfil con íconos rotos.
if grep -nE '(src|srcset)="https?://' README.md; then fail 'hay imágenes externas'; fi
if grep -nE '<img [^>]*>' README.md | grep -v 'alt="[^"]'; then fail 'hay una imagen sin texto alternativo'; fi

if [ "${CHECK_LINKS:-0}" = 1 ]; then
  while read -r url; do
    curl -fsSL -m 20 -o /dev/null "$url" || fail "enlace caído: $url"
  done < <(grep -oE '\]\(https://[^)]+' README.md | cut -c3- | grep -v linkedin.com | sort -u)
fi
echo 'README OK'
