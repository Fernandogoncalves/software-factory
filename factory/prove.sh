#!/usr/bin/env bash
# Estação 3 (Provar): o teste precisa falhar no código antigo e passar no novo.
# Uso: ./factory/prove.sh <arquivo-de-teste>
# Comando de teste padrão: python3 -m pytest -q. Troque com TEST_CMD="...".
set -uo pipefail

t="${1:?uso: prove.sh <arquivo-de-teste>}"
CMD="${TEST_CMD:-python3 -m pytest -q}"
logs=$(mktemp -d)  # logs fora da worktree, para não entrar no commit

[ -f "$t" ] || { echo "REFUSED: teste não existe: $t"; exit 1; }

base=$(git merge-base HEAD origin/main 2>/dev/null || git merge-base HEAD main)
old=$(mktemp -d)
git worktree add -q --detach "$old" "$base"
mkdir -p "$old/$(dirname "$t")"
cp "$t" "$old/$t"

(cd "$old" && bash -c "$CMD \"$t\"" > "$logs/before.txt" 2>&1); before=$?
git worktree remove --force "$old"
rm -rf "$old"

bash -c "$CMD \"$t\"" > "$logs/after.txt" 2>&1; after=$?

if [ "$before" -eq 0 ]; then
  echo "REFUSED: teste passa sem a sua mudança (não prova nada)"; exit 1
fi
if [ "$after" -ne 0 ]; then
  echo "REFUSED: teste ainda falha com a sua mudança"; exit 1
fi
echo "PROVED: vermelho antes, verde depois (logs em $logs)"
