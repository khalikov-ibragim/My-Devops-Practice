#!/usr/bin/env bash
set -euo pipefail

usage() {
  echo "Использование: $0 <source_dir> [backup_root]" >&2
  echo "По умолчанию backup_root: /var/my_backups" >&2
}

if [[ $# -lt 1 || $# -gt 2 ]]; then
  usage
  exit 1
fi

SOURCE_DIR=${1%/}
BACKUP_ROOT=${2:-/var/my_backups}
BACKUP_ROOT=${BACKUP_ROOT%/}

if [[ ! -d "$SOURCE_DIR" ]]; then
  echo "Каталог источника не найден: $SOURCE_DIR" >&2
  exit 1
fi

mkdir -p "$BACKUP_ROOT"

if [[ "$SOURCE_DIR" == "$BACKUP_ROOT" || "$SOURCE_DIR" == "$BACKUP_ROOT"/* ]]; then
  echo "Источник не может лежать внутри каталога бэкапов: $BACKUP_ROOT" >&2
  exit 1
fi

timestamp=$(date +%Y%m%d_%H%M%S)
source_name=$(basename "$SOURCE_DIR")
archive="$BACKUP_ROOT/backuping_${source_name}_${timestamp}.tar.gz"

tar -czf "$archive" -C "$(dirname "$SOURCE_DIR")" "$source_name"
echo "Готово: $archive"

# Оставляем 3 самые свежие копии, включая только что созданную.
mapfile -t old_backups < <(
  find "$BACKUP_ROOT" -maxdepth 1 -type f -name 'backuping_*.tar.gz' -printf '%T@ %p\n' \
    | sort -nr \
    | tail -n +4 \
    | cut -d' ' -f2-
)

if ((${#old_backups[@]} > 0)); then
  rm -f -- "${old_backups[@]}"
  echo "Удалено старых бэкапов: ${#old_backups[@]}"
else
  echo "Старых бэкапов для удаления нет"
fi
