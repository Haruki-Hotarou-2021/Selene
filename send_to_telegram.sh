#!/usr/bin/env bash
# Envia arquivos pelo Telegram via Bot API.
#
# Uso:
#   ./send_to_telegram.sh [arquivo] [legenda]
# Sem argumentos, envia selene-site.zip para o chat padrão.
#
# Credenciais (obrigatórias) lidas de, em ordem:
#   1. Variáveis de ambiente TELEGRAM_BOT_TOKEN / TELEGRAM_CHAT_ID
#   2. Arquivo telegram.env no diretório do projeto (gitignored)
#
# Nunca commite o token: ele deve ficar apenas em telegram.env ou no ambiente.

set -euo pipefail

DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

# Carrega telegram.env, se existir, sem sobrescrever variáveis já definidas.
if [[ -f "$DIR/telegram.env" ]]; then
  while IFS='=' read -r key value; do
    [[ -z "$key" || "$key" == \#* ]] && continue
    if [[ -z "${!key:-}" ]]; then
      export "$key=$value"
    fi
  done < "$DIR/telegram.env"
fi

: "${TELEGRAM_BOT_TOKEN:?Defina TELEGRAM_BOT_TOKEN em telegram.env ou no ambiente}"
: "${TELEGRAM_CHAT_ID:?Defina TELEGRAM_CHAT_ID em telegram.env ou no ambiente}"

FILE="${1:-$DIR/selene-site.zip}"
CAPTION="${2:-Selene — site do framework 2D/3D em Lua}"

if [[ ! -f "$FILE" ]]; then
  echo "Erro: arquivo não encontrado: $FILE" >&2
  exit 1
fi

RESPONSE="$(curl --fail-with-body --silent --show-error \
  -F "document=@$FILE" \
  -F "chat_id=${TELEGRAM_CHAT_ID}" \
  --form-string "caption=${CAPTION}" \
  "https://api.telegram.org/bot${TELEGRAM_BOT_TOKEN}/sendDocument")"

echo "$RESPONSE"

# A Telegram responde HTTP 200 mesmo em erro; valide o campo "ok".
if ! grep -q '"ok":true' <<< "$RESPONSE"; then
  echo "Erro: Telegram recusou o envio." >&2
  exit 1
fi
