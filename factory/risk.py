#!/usr/bin/env python3
"""Classificador de risco (quem precisa olhar).

Regra: não é o agente que decide. Rode a cópia que está na main,
não a cópia da mudança:

    git show origin/main:factory/risk.py | python3 - <base>..HEAD

Saídas: high (dono humano obrigatório), medium (revisão + humano no PR),
low (gates automáticos; humano amostra).
"""
import subprocess
import sys

HIGH_WORDS = ("auth", "pay", "migrations", "secret", "login")
HIGH_PATHS = ("factory/", ".github/")  # a fábrica não revisa a si mesma
LOW_EXT = (".md", ".css", ".txt")
MAX_LINES_TO_CHECK = 400


def risk(rows):
    if sum(a + r for a, r, _ in rows) > MAX_LINES_TO_CHECK:
        return "high: too big to check"
    for _, _, path in rows:
        if any(w in path.lower() for w in HIGH_WORDS) or path.startswith(HIGH_PATHS):
            return "high: sensitive path"
    for _, removed, path in rows:
        if path.startswith("tests/") and removed:
            return "high: test lines removed"
    if all(p.endswith(LOW_EXT) for _, _, p in rows):
        return "low: words and looks only"
    return "medium: normal code"


def parse(numstat):
    rows = []
    for line in numstat.splitlines():
        parts = line.split("\t")
        if len(parts) != 3:
            continue
        a, r, path = parts
        num = lambda s: 999 if s == "-" else int(s)  # binário conta como grande
        rows.append((num(a), num(r), path))
    return rows


if __name__ == "__main__":
    rng = sys.argv[1] if len(sys.argv) > 1 else "origin/main...HEAD"
    out = subprocess.check_output(["git", "diff", "--numstat", rng], text=True)
    print(risk(parse(out)))
