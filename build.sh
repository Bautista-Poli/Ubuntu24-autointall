#!/usr/bin/env bash
# Genera build/autoinstall.yaml a partir de user-data.tmpl y los valores
# de .env (o del entorno). Ese archivo va en la raiz del pendrive.
set -euo pipefail
cd "$(dirname "$0")"

# shellcheck disable=SC1091
if [[ -f .env ]]; then set -a; . ./.env; set +a; fi

vars=(SRV_HOSTNAME PASSWORD_HASH LUKS_PASSPHRASE LANDSCAPE_ACCOUNT LANDSCAPE_KEY PRO_TOKEN)
for v in "${vars[@]}"; do
  # un .env guardado en Windows deja un \r al final de cada valor
  printf -v "$v" '%s' "${!v%$'\r'}"
  [[ -n "${!v:-}" ]] || { echo "Falta la variable $v (ver .env.example)" >&2; exit 1; }
done
[[ $PASSWORD_HASH == '$6$'* && $PASSWORD_HASH != *...* ]] \
  || { echo "PASSWORD_HASH no parece un hash de 'openssl passwd -6'" >&2; exit 1; }
[[ $LUKS_PASSPHRASE != *[\"\\]* ]] \
  || { echo "LUKS_PASSPHRASE no puede contener comillas dobles ni barras invertidas" >&2; exit 1; }
[[ $LANDSCAPE_KEY != *[\;#]* && $LANDSCAPE_KEY != *[[:space:]] ]] \
  || { echo "LANDSCAPE_KEY no puede contener ; ni # ni terminar en espacios" >&2; exit 1; }
for v in LANDSCAPE_ACCOUNT LANDSCAPE_KEY PRO_TOKEN; do
  [[ ${!v} != *\'* ]] || { echo "$v no puede contener comillas simples" >&2; exit 1; }
done

umask 077
mkdir -p build
out=$(<user-data.tmpl)
out=${out//$'\r'/}
for v in "${vars[@]}"; do
  ph="\${$v}"
  out=${out//"$ph"/"${!v}"}
done
printf '%s\n' "$out" > build/autoinstall.yaml
echo "Listo: build/autoinstall.yaml"
