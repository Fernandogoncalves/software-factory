#!/usr/bin/env python3
"""Registra um PR aguardando aprovação humana e imprime o texto da notificação.

Não envia nada. O envio (e-mail, Teams, GitHub) fica para quem chama,
depois de o texto ser revisado.

Uso:
    python3 factory/notify_approval.py --pr 28 --repo owner/repo \
        --risco medio --aprovador "Nome" --url https://github.com/owner/repo/pull/28
"""
import argparse
import csv
import datetime
import pathlib
import sys

ARQUIVO = pathlib.Path(__file__).with_name("approvals.csv")
CAMPOS = ["pr", "repo", "risco", "aprovador", "status",
          "criado_em", "decidido_em", "decisao", "observacao"]
RISCOS = {"baixo", "medio", "alto"}


def main() -> int:
    p = argparse.ArgumentParser()
    p.add_argument("--pr", required=True)
    p.add_argument("--repo", required=True)
    p.add_argument("--risco", required=True, choices=sorted(RISCOS))
    p.add_argument("--aprovador", required=True)
    p.add_argument("--url", required=True)
    a = p.parse_args()

    agora = datetime.datetime.now(datetime.timezone.utc).isoformat(timespec="minutes")
    existe = ARQUIVO.exists() and ARQUIVO.stat().st_size > 0
    with ARQUIVO.open("a", newline="", encoding="utf-8") as f:
        w = csv.DictWriter(f, fieldnames=CAMPOS)
        if not existe:
            w.writeheader()
        w.writerow({
            "pr": a.pr, "repo": a.repo, "risco": a.risco,
            "aprovador": a.aprovador, "status": "aguardando",
            "criado_em": agora, "decidido_em": "", "decisao": "",
            "observacao": "",
        })

    texto = (
        f"Aprovação pendente: PR #{a.pr} ({a.repo})\n"
        f"Risco: {a.risco}\n"
        f"Para: {a.aprovador}\n"
        f"Revisar as evidências antes do código: {a.url}\n"
        "Decisão: aprovar ou devolver. Só o aprovador faz o merge."
    )
    print(texto)
    return 0


if __name__ == "__main__":
    sys.exit(main())
