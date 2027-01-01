#!/usr/bin/env bash
# Roda um pedido no seu computador: worktree própria, agente, classificação de risco.
# Uso: ./factory/run.sh <nome-do-pedido> [max-turnos]
# Pré-requisitos: orders/<nome>.md já está na main (commitado), claude e gh instalados.
# Não abre o PR sozinho: o PR é aberto depois que você revisar o trabalho.
set -euo pipefail

name="${1:?uso: run.sh <nome-do-pedido> [max-turnos]}"
turns="${2:-10}"
order="orders/$name.md"

git fetch -q origin
[ -f "$order" ] || { echo "falta $order na main: commite o pedido antes"; exit 1; }

./factory/new.sh "$name"
cd "../$name"

# O agente lê as regras e o pedido. Ele para sozinho nas condições do AGENTS.md
# ou quando esgota os turnos. Limite de custo: veja a opção do claude no seu CLI.
claude -p "Leia AGENTS.md e $order. Siga as etapas na ordem e pare nas condições de parada. Ao terminar, preencha card.md." \
  --max-turns "$turns" || echo "agente terminou com erro; revise antes de seguir"

echo
echo "--- classificação de risco (regra da main) ---"
git show origin/main:factory/risk.py | python3 -

echo
echo "Próximo passo, depois de revisar o código e o card.md:"
echo "  cd ../$name && git push -u origin HEAD"
echo "  gh pr create --title \"<título do card>\" --body-file card.md"
