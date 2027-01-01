#!/usr/bin/env bash
# Teste ponta a ponta sem modelo: agente simulado e repositório descartável.
# Uso: ./factory/test-e2e.sh
# Não toca no seu repositório: trabalha numa cópia local em pasta temporária.
set -euo pipefail

repo_root=$(cd "$(dirname "$0")/.." && pwd)
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT
name="teste-soma"

git clone -q --bare "$repo_root" "$tmp/origin.git"
git clone -q "$tmp/origin.git" "$tmp/work"
cd "$tmp/work"

mkdir -p orders
cat > "orders/$name.md" <<'EOF'
# Pedido: função add(a, b) retorna a soma

Quem sofre: ninguém (teste ponta a ponta da fábrica)
Agora: não existe app/calc.py
Quero: app/calc.py com add(a, b) retornando a + b
Prova: tests/test_add.py, com add(2, 3) == 5
Não faça: mexer em outros arquivos
Tamanho: até 100 linhas
KR impactado: nenhum (teste)
EOF
git add orders
git -c user.name=Teste -c user.email=teste@local commit -q -m "Pedido de teste"
git push -q origin HEAD:main

# Agente simulado: faz a mudança, prova e entrega. Substitui o claude real.
mkdir -p "$tmp/bin"
cat > "$tmp/bin/claude" <<'EOF'
#!/usr/bin/env bash
set -e
mkdir -p app tests
printf 'def add(a, b):\n    return a + b\n' > app/calc.py
cat > tests/test_add.py <<'PY'
import os, sys, unittest
sys.path.insert(0, os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
from app.calc import add

class T(unittest.TestCase):
    def test_add(self):
        self.assertEqual(add(2, 3), 5)

if __name__ == "__main__":
    unittest.main()
PY
./factory/prove.sh tests/test_add.py
printf '# Cartão: add(a, b)\n\nProva: ver saída do prove.sh\nRisco: ver risk.py\n' > card.md
git add -A
git -c user.name=Agente -c user.email=agente@local commit -q -m "Adiciona add(a, b) com teste"
EOF
chmod +x "$tmp/bin/claude"

out=$(PATH="$tmp/bin:$PATH" TEST_CMD=python3 ./factory/run.sh "$name" 3)
echo "$out"

wt="$tmp/$name"
fail() { echo "FALHOU: $1"; exit 1; }

echo "$out" | grep -q "PROVED" || fail "prova não passou"
echo "$out" | grep -q "medium: normal code" || fail "classificação diferente de médio"

files=$(git -C "$wt" show --name-only --format= HEAD | sort | tr '\n' ' ')
[ "$files" = "app/calc.py card.md tests/test_add.py " ] || fail "arquivos inesperados no commit: $files"

echo "OK: teste ponta a ponta passou"
