#!/usr/bin/env bash
set -euo pipefail

LOG_FILE=${NGINX_LOG:-/var/log/nginx/Myown.log}
FIELD=${NGINX_FIELD:-1}

usage() {
  echo "Использование: $0 [pattern]" >&2
  echo "Без аргументов: топ-5 значений поля \$NGINX_FIELD (по умолчанию 1 — IP)." >&2
  echo "С аргументом: строки лога, содержащие pattern." >&2
  echo "Путь к логу: \$NGINX_LOG (по умолчанию $LOG_FILE)." >&2
}

if [[ $# -gt 1 ]]; then
  usage
  exit 1
fi

if [[ ! -r "$LOG_FILE" ]]; then
  echo "Лог недоступен для чтения: $LOG_FILE" >&2
  exit 1
fi

if ! [[ "$FIELD" =~ ^[0-9]+$ ]] || (( FIELD < 1 )); then
  echo "NGINX_FIELD должен быть положительным целым числом, получено: $FIELD" >&2
  exit 1
fi

if (($# == 0)); then
  awk -v field="$FIELD" '
    { count[$field]++ }
    END { for (value in count) print count[value], value }
  ' "$LOG_FILE" | sort -nr | head -n 5
  exit 0
fi

pattern=$1
matches=$(grep -- "$pattern" "$LOG_FILE" || true)

if [[ -z "$matches" ]]; then
  echo "Совпадений не найдено: $pattern"
  exit 0
fi

printf '%s\n' "$matches" | awk '{ print $9, $1, $7, $11 }'
