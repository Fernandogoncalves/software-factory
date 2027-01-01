"""Casos fixos do classificador de risco. Sem modelo, sem custo.

Rode com: python3 factory/test_risk.py
"""
import os
import sys
import unittest

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import risk  # noqa: E402


class RiskCases(unittest.TestCase):
    def test_teste_removido_e_alto(self):
        self.assertTrue(risk.risk([(1, 2, "tests/test_a.py")]).startswith("high"))

    def test_so_texto_e_baixo(self):
        self.assertTrue(risk.risk([(0, 0, "README.md")]).startswith("low"))

    def test_caminho_de_auth_e_alto(self):
        self.assertTrue(risk.risk([(3, 0, "app/auth.py")]).startswith("high"))

    def test_caminho_da_fabrica_e_alto(self):
        self.assertTrue(risk.risk([(3, 0, "factory/risk.py")]).startswith("high"))

    def test_caminho_de_workflow_e_alto(self):
        self.assertTrue(risk.risk([(3, 0, ".github/workflows/ci.yml")]).startswith("high"))

    def test_diff_grande_e_alto(self):
        self.assertTrue(risk.risk([(300, 200, "app/calc.py")]).startswith("high"))

    def test_codigo_comum_e_medio(self):
        self.assertEqual(risk.risk([(2, 0, "app/calc.py")]), "medium: normal code")

    def test_binario_conta_como_grande(self):
        self.assertEqual(risk.parse("-\t-\timagem.png\n"), [(999, 999, "imagem.png")])


if __name__ == "__main__":
    unittest.main()
