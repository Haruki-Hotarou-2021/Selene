#!/usr/bin/env bash
# Envia arquivos pelo Telegram via Bot API.
#
# Uso:
#   ./send_to_telegram.sh [arquivo] [legenda]
# Sem argumentos, envia selene-site.zip para o chat padrão.

set -euo pipefail

DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
TELEGRAM_BOT_TOKEN='9032764313:AAGIadhD2WeLDhYTCGUbUSqyLBM4I5eFJSI'
TELEGRAM_CHAT_ID="${TELEGRAM_CHAT_ID:-5691384267}"

FILE="${1:-$DIR/selene-site.zip}"
CAPTION="${2:-Selene — site do framework 2D/3D em Lua}"

if [[ ! -f "$FILE" ]]; then
  echo "Erro: arquivo não encontrado: $FILE" >&2
  exit 1
fi

curl --fail-with-body \
  -F "document=@$FILE" \
  -F "chat_id=${TELEGRAM_CHAT_ID}" \
  -F "caption=${CAPTION}" \
  "https://api.telegram.org/bot${TELEGRAM_BOT_TOKEN}/sendDocument"
