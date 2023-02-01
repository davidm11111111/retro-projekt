#!/usr/bin/env bash
set -euo pipefail

PLAN_FILE="${1:-plan.csv}"
SRC_DIR="snapshots"
TARGET_DIR="app"   # nur dieser Ordner wird überschrieben

if [[ ! -f "$PLAN_FILE" ]]; then
  echo "❌ Plan '$PLAN_FILE' nicht gefunden."; exit 1
fi
if [[ ! -d ".git" ]]; then
  echo "❌ Kein Git-Repository. Bitte zuerst 'git init' ausführen."; exit 1
fi
mkdir -p "$TARGET_DIR"

while IFS=, read -r DATE SNAPSHOT MSG; do
  [[ -z "${DATE// }" ]] && continue
  [[ "$DATE" =~ ^# ]] && continue

  SNAP_PATH="$SRC_DIR/$SNAPSHOT/app"
  if [[ ! -d "$SNAP_PATH" ]]; then
    echo "⚠️  Snapshot '$SNAP_PATH' nicht gefunden – überspringe"; continue
  fi

  echo "🔁 $SNAPSHOT → $TARGET_DIR  @ $DATE"
  rsync -a --delete "$SNAP_PATH"/ "$TARGET_DIR"/

  git add -A
  GIT_AUTHOR_DATE="$DATE" GIT_COMMITTER_DATE="$DATE" git commit -m "$MSG" > /dev/null
  echo "✅ Commit: $MSG"
done < "$PLAN_FILE"

echo "🎉 Fertig: $(git rev-list --count HEAD) Commits erzeugt."
