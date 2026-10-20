# Padrões de desenvolvimento

Regras válidas para qualquer pessoa ou agente que trabalhe neste repositório.

## Fluxo de branches

- `main` é a única branch de longa duração e deve estar sempre estável.
- Todo trabalho sai da `main` atualizada, numa branch com um destes prefixos:
  - `feature/<descricao-curta>`: funcionalidade nova ou melhoria.
  - `bugfix/<descricao-curta>`: correção de defeito.
- Use kebab-case na descrição, por exemplo `feature/health-endpoint`.
- A integração acontece só por Pull Request direto para a `main`. Nunca faça commit ou push direto na `main`.
- Depois do merge, apague a branch.

```sh
git switch main && git pull
git switch -c feature/minha-feature
# ... commits ...
git push -u origin feature/minha-feature
gh pr create --base main
```

## Ambiente de desenvolvimento

O ambiente é containerizado. Todo comando Go (build, test, run, go mod) roda dentro do container, nunca com o Go do host.

- Versão do Go: **1.27.3**, definida em `.devcontainer/Dockerfile` e `go.mod`. Quando atualizar, mude os dois juntos.
- **VS Code:** "Dev Containers: Reopen in Container".

### Comandos

Use sempre os alvos do `Makefile`, nunca o comando equivalente direto. Eles funcionam no host (delegam ao container via `docker compose`) e dentro do container (rodam direto).

| Comando      | O que faz                                        |
|--------------|--------------------------------------------------|
| `make help`  | Lista os comandos disponíveis                    |
| `make image` | Constrói a imagem do ambiente                    |
| `make shell` | Abre um shell no container (só no host)          |
| `make build` | Compila todos os pacotes                         |
| `make test`  | Roda os testes                                   |
| `make fmt`   | Formata o código                                 |
| `make vet`   | Análise estática com `go vet`                    |
| `make tidy`  | Ajusta `go.mod` e `go.sum`                       |
| `make clean` | Remove containers e volumes de cache (só no host)|

Se precisar de um comando recorrente que não existe, adicione um alvo ao `Makefile` (com comentário `##`) e a esta tabela no mesmo PR.
