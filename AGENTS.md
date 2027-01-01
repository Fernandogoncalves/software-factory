# Como trabalhamos aqui

Siga as etapas em ordem. Não pule uma porque o trabalho parece pequeno.

1. ISOLAR: `./factory/new.sh <nome-curto>`. Trabalhe só nessa pasta. Nunca edite a `main`.
2. CONSTRUIR: faça só o que o pedido em `orders/<nome>.md` manda. Regra de negócio e cálculo ficam em service, não em página.
3. PROVAR: escreva um teste que falha no código antigo. Rode `./factory/prove.sh <arquivo-do-teste>`. Precisa ficar vermelho antes e verde depois.
4. ENTREGAR: preencha `card.md` e abra um pull request. Nunca faça o merge.

## Pare e pergunte quando

- o pedido estiver ambíguo, ou a tarefa exigir mudar um arquivo que ele não menciona
- a mesma falha aconteceu duas vezes, ou já foram três tentativas
- a tarefa toca dinheiro, login, segredos ou exclusão de dados

## Nunca

- apague ou afrouxe um teste para ele passar
- edite nada dentro de `factory/`
- aprove o próprio trabalho
