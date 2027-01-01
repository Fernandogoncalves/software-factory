#!/usr/bin/env bash
# Estação 1 (Isolar): cria uma worktree própria para um trabalho.
# Uso: ./factory/new.sh <nome-curto>
set -euo pipefail

name="${1:?uso: new.sh <nome-curto>}"
git fetch -q origin 2>/dev/null || true
base=$(git rev-parse --verify -q origin/main || echo main)

git worktree add -q -b "trabalho/$name" "../$name" "$base"
echo "estação pronta: ../$name (branch trabalho/$name)"
