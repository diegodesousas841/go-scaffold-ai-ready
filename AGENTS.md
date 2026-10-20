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

## Pull Requests pequenos

Todo PR precisa poder ser revisado por uma pessoa de uma vez, sem pressa e sem perder o fio.

- **Um propósito por PR.** Se a descrição precisa de "e também", são dois PRs.
- **Tamanho:** mire em até ~400 linhas alteradas, sem contar arquivos gerados (`go.sum`, código gerado). Passou disso, divida, ou justifique na descrição por que não dá.
- **Separe o mecânico do lógico.** Refatoração, renomeação, formatação em massa e atualização de dependências vão em PRs próprios, nunca misturados com mudança de comportamento.
- **Divida em sequência.** Como todo PR sai da `main`, quebre o trabalho em passos que funcionam sozinhos: abra o primeiro, espere o merge e só então crie a próxima branch a partir da `main` atualizada. Se for preciso entregar algo incompleto, deixe atrás de um ponto de entrada ainda não ligado, em vez de segurar um PR gigante.
- **Antes de começar** uma tarefa grande, o agente propõe a divisão em PRs e espera concordância. Se perceber no meio do caminho que o PR está crescendo demais, para e propõe a divisão em vez de continuar.
- **Descrição do PR:**
  - o quê e por quê;
  - como foi verificado;
  - por onde começar a revisão, quando houver mais de um arquivo importante.
- **Commits** devem contar a história: cada um com uma mudança coerente e mensagem clara. Nada de "wip" ou "fix" soltos no PR final.

## Ambiente de desenvolvimento

O ambiente é containerizado. Todo comando Go (build, test, run, go mod) roda dentro do container, nunca com o Go do host.

- Versão do Go: a imagem (`.devcontainer/Dockerfile`, atualizada pelo Dependabot) define o toolchain. A diretiva `go` do `go.mod` é a versão **mínima** suportada (hoje 1.27.3) e só sobe de propósito, nunca acima da imagem.
- **VS Code:** "Dev Containers: Reopen in Container".

### Ferramentas

golangci-lint, govulncheck, gopls e dlv vêm instalados na imagem, com versões fixadas em `tools/go.mod` (módulo separado, para não misturar dependências com as do projeto). O gopls fica sozinho em `tools/gopls/go.mod`, porque exige uma versão exata de `golang.org/x/tools` que conflita com a do golangci-lint.

- Nunca instale ferramentas no host nem com `go install` solto.
- Para adicionar ou atualizar: `make shell`, depois `cd tools && go get -tool <pacote>@<versão>`, e então `make image`. Se a ferramenta conflitar com as outras, dê a ela um módulo próprio em `tools/<nome>/` e inclua no Dockerfile e no `.github/dependabot.yml`.
- Regras de lint e formatação ficam em `.golangci.yml`.

### Comandos

Use sempre os alvos do `Makefile`, nunca o comando equivalente direto. Eles funcionam no host (delegam ao container via `docker compose`) e dentro do container (rodam direto).

| Comando          | O que faz                                              |
|------------------|--------------------------------------------------------|
| `make help`      | Lista os comandos disponíveis                          |
| `make image`     | Constrói a imagem do ambiente                          |
| `make shell`     | Abre um shell no container (só no host)                |
| `make build`     | Compila todos os pacotes                               |
| `make test`      | Roda os testes com `-race -shuffle=on`                 |
| `make cover`     | Roda os testes e mostra a cobertura por função         |
| `make fmt`       | Formata o código (gofumpt + goimports)                 |
| `make fmt-check` | Falha se algum arquivo não estiver formatado           |
| `make vet`       | Análise estática com `go vet`                          |
| `make lint`      | Roda o golangci-lint                                   |
| `make vuln`      | Procura vulnerabilidades conhecidas (govulncheck)      |
| `make tidy`      | Ajusta `go.mod` e `go.sum`                             |
| `make check`     | Portão de qualidade: fmt-check, vet, lint, test, vuln  |
| `make clean`     | Remove containers e volumes de cache (só no host)      |

Se precisar de um comando recorrente que não existe, adicione um alvo ao `Makefile` (com comentário `##`) e a esta tabela no mesmo PR.

## Critério de pronto

- `make check` precisa estar verde antes de qualquer commit ou PR. O CI roda o mesmo comando, na mesma imagem.
- Não silencie o lint com `//nolint` sem dizer qual linter e por quê (`//nolint:gosec // motivo`). Corrija o código sempre que possível.
- No Claude Code, um hook formata cada `.go` logo após a edição. Mesmo assim, `make check` é o que vale.
