# Padrões de desenvolvimento

Regras válidas para qualquer pessoa ou agente que trabalhe neste repositório.

## Fluxo de branches

- `main` é a única branch de longa duração e deve estar sempre estável.
- Toda mudança na base de código, pedida por uma pessoa ou feita por um agente, segue este fluxo: branch no padrão abaixo, commits e PR para a `main`. Vale para qualquer tamanho de mudança, inclusive uma linha de documentação.
- Todo trabalho sai da `main` atualizada, numa branch `<tipo>/<descricao-curta>`. O `<tipo>` segue o [Conventional Commits](https://www.conventionalcommits.org/pt-br/v1.0.0/) e é o mesmo do título do PR (lista em [Pull Requests pequenos](#pull-requests-pequenos)). Por exemplo:
  - `feat/<descricao-curta>`: funcionalidade nova ou melhoria.
  - `fix/<descricao-curta>`: correção de defeito.
  - `docs/`, `refactor/`, `test/`, `ci/`, `build/` e `chore/` para os demais tipos.
- Use kebab-case na descrição, por exemplo `feat/health-endpoint`. O `!` de mudança incompatível vai só no título do PR, nunca no nome da branch.
- A integração acontece só por Pull Request para a `main`. Nunca faça commit ou push direto na `main`.
- Exceção: numa stack (veja [Tarefas grandes: stacks](#tarefas-grandes-stacks)), só a primeira camada sai da `main`. Cada camada seguinte sai da anterior e tem o PR apontando para ela. Tudo chega à `main` pelo merge da stack.
- O merge é sempre **squash** (o repositório só permite esse tipo). O título do PR vira a mensagem do commit na `main`, e a branch é apagada automaticamente.

```sh
git switch main && git pull
git switch -c feat/minha-feature
# ... commits ...
git push -u origin feat/minha-feature
gh pr create --base main
```

## Pull Requests pequenos

Todo PR precisa poder ser revisado por uma pessoa de uma vez, sem pressa e sem perder o fio.

- **Um propósito por PR.** Se a descrição precisa de "e também", são dois PRs.
- **Tamanho:** mire em até ~400 linhas alteradas, sem contar arquivos gerados (`go.sum`, código gerado). Passou disso, divida, ou justifique na descrição por que não dá.
- **Separe o mecânico do lógico.** Refatoração, renomeação, formatação em massa e atualização de dependências vão em PRs próprios, nunca misturados com mudança de comportamento.
- **Tarefa grande vira stack.** Quando a tarefa não cabe num PR pequeno, quebre em passos menores e encadeie com uma stack do GitHub (próxima seção). Se for preciso entregar algo incompleto, deixe atrás de um ponto de entrada ainda não ligado, em vez de segurar um PR gigante.
- **Antes de começar** uma tarefa grande, o agente propõe a divisão em camadas e espera concordância. Se perceber no meio do caminho que o PR está crescendo demais, para e propõe a divisão em vez de continuar.
- **Título do PR** em [Conventional Commits](https://www.conventionalcommits.org/pt-br/v1.0.0/): `<tipo>: <descrição>`. O tipo fica em inglês, a descrição em português, no presente e sem ponto final.
  - Tipos: `feat` (funcionalidade), `fix` (correção), `docs`, `refactor`, `test`, `ci`, `build` (imagem, ferramentas, dependências) e `chore`.
  - Mudança incompatível: `!` depois do tipo, por exemplo `feat!: remove endpoint v1`.
  - Exemplos: `feat: adiciona endpoint de health`, `fix: corrige timeout na conexão`.
- **Descrição do PR:** siga o `.github/pull_request_template.md`:
  - o quê e por quê;
  - como foi verificado;
  - por onde começar a revisão, quando houver mais de um arquivo importante.
- **Commits** devem contar a história: cada um com uma mudança coerente e mensagem clara, no mesmo formato do título. Nada de "wip" ou "fix" soltos no PR final.

## Tarefas grandes: stacks

Uma stack é uma cadeia de PRs pequenos e dependentes: cada camada é revisada sozinha, mas uma se apoia na outra. Use a extensão oficial [`gh stack`](https://docs.github.com/en/pull-requests/how-tos/stacked-pull-requests), que ainda está em preview.

- **Cada camada segue as regras de PR pequeno:** um propósito, até ~400 linhas, `make check` verde *naquela camada*. A ordem vai da base para o topo, por exemplo modelo → repositório → handler.
- **Nomes:** prefixo normal e um slug comum à tarefa, por exemplo `feat/auth-model`, `feat/auth-api`, `feat/auth-handler`.
- **Merge:** sempre de baixo para cima, feito por uma pessoa (interface do GitHub ou `gh stack merge`). O agente nunca faz merge sem pedido explícito.
- `git` e `gh` rodam no host, não no container. Em scripts e agentes, defina `GH_STACK_NO_UPDATE_NOTIFIER=1`.

```sh
gh extension install github/gh-stack          # uma vez por máquina
git switch main && git pull
gh stack init feat/auth-model              # 1ª camada, base main
# ... commits ... make check
gh stack add -Am "Repositório de usuários" feat/auth-api   # próxima camada, sobre a anterior
# ... commits ... make check
gh stack submit --auto --open                 # push + cria/atualiza os PRs encadeados
gh stack view                                 # estado da stack
```

- **Ajuste pedido na revisão:** vá para a camada (`gh stack checkout <pr>` ou `gh stack down`/`up`), faça o commit, depois `gh stack rebase` para propagar às camadas de cima, e `gh stack push`.
- **Depois de um merge:** `gh stack sync --prune` atualiza a `main`, rebaseia o que sobrou e apaga as branches mergeadas.
- **Códigos de saída:**
  - `3` é conflito de rebase: resolva, faça `git add` e rode `gh stack rebase --continue`.
  - `9` significa que as stacks não estão habilitadas no repositório. Nesse caso, não improvise. Avise a pessoa e siga em sequência: abra a primeira camada contra a `main`, espere o merge e só então crie a próxima branch a partir da `main` atualizada.

## Ambiente de desenvolvimento

O ambiente é containerizado. Todo comando Go (build, test, run, go mod) roda dentro do container, nunca com o Go do host.

- Versão do Go: a imagem (`.devcontainer/Dockerfile`, atualizada pelo Dependabot) define o toolchain. A diretiva `go` do `go.mod` é a versão **mínima** suportada (hoje 1.27.3) e só sobe de propósito, nunca acima da imagem.

### Ferramentas

golangci-lint, govulncheck, gopls e dlv vêm instalados na imagem, com versões fixadas em `tools/go.mod` (módulo separado, para não misturar dependências com as do projeto). O gopls fica sozinho em `tools/gopls/go.mod`, porque exige uma versão exata de `golang.org/x/tools` que conflita com a do golangci-lint.

- Nunca instale ferramentas no host nem com `go install` solto.
- **Atualizar:** `make tools-update`, depois `make image` e `make check`, num PR próprio (`build: atualiza ferramentas`). O Dependabot **não** cobre isso, porque ainda não suporta a diretiva `tool` ([dependabot-core#12050](https://github.com/dependabot/dependabot-core/issues/12050)).
- **Adicionar:** `make shell`, depois `cd tools && go get -tool <pacote>@<versão>`, e então `make image`. Se a ferramenta conflitar com as outras, dê a ela um módulo próprio em `tools/<nome>/` e inclua no Dockerfile. O `make tools-update` já encontra o módulo novo sozinho.
- Regras de lint e formatação ficam em `.golangci.yml`.

### Comandos

Use sempre os alvos do `Makefile`, nunca o comando equivalente direto. Eles funcionam no host (delegam ao container via `docker compose`) e dentro do container (rodam direto).

| Comando                   | O que faz                                                               |
|---------------------------|-------------------------------------------------------------------------|
| `make help`               | Lista os comandos disponíveis                                           |
| `make image`              | Constrói a imagem do ambiente                                           |
| `make up`                 | Deixa o container de pé; os comandos passam a usar `exec` (mais rápido) |
| `make down`               | Para o container (mantém os caches)                                     |
| `make shell`              | Abre um shell no container (só no host)                                 |
| `make build`              | Compila todos os pacotes                                                |
| `make run`                | Executa a aplicação (`make run ARGS="..."`)                             |
| `make test`               | Roda os testes com `-race -shuffle=on`                                  |
| `make cover`              | Roda os testes e mostra a cobertura por função                          |
| `make fmt`                | Formata o código (gofumpt + goimports)                                  |
| `make fmt-file FILE=x.go` | Formata um arquivo só                                                   |
| `make fmt-check`          | Falha se algum arquivo não estiver formatado                            |
| `make vet`                | Análise estática com `go vet`                                           |
| `make lint`               | Roda o golangci-lint                                                    |
| `make vuln`               | Procura vulnerabilidades conhecidas (govulncheck)                       |
| `make tidy`               | Ajusta `go.mod` e `go.sum` (projeto e `tools/`)                         |
| `make tools-update`       | Atualiza as ferramentas de `tools/` para a mais recente                 |
| `make rename MODULE=...`  | Adapta o template a um projeto novo (caminho do módulo)                 |
| `make repo-setup`         | Aplica a política de merge no repo do GitHub (só no host)               |
| `make check`              | Portão de qualidade: fmt-check, vet, lint, test, vuln                   |
| `make clean`              | Remove containers e volumes de cache (só no host)                       |

Se precisar de um comando recorrente que não existe, adicione um alvo ao `Makefile` (com comentário `##`) e a esta tabela no mesmo PR.

## Critério de pronto

- `make check` precisa estar verde antes de qualquer commit ou PR. O CI roda o mesmo comando, na mesma imagem.
- Não silencie o lint com `//nolint` sem dizer qual linter e por quê (`//nolint:gosec // motivo`). Corrija o código sempre que possível.
- No Claude Code, um hook formata cada `.go` logo após a edição. Mesmo assim, `make check` é o que vale.

## Travas para agentes (Claude Code)

Como a `main` não tem proteção no GitHub (repositório privado no plano gratuito), as regras acima são garantidas localmente por `.claude/settings.json` e `.claude/hooks/`:

| Situação                                | O que acontece                                     |
|-----------------------------------------|----------------------------------------------------|
| `go ...` ou `gofmt ...` no host         | Negado. Use os alvos do `make`.                    |
| `git commit` ou `git push` na `main`    | Bloqueado pelo hook `guard-git.sh`, com explicação |
| `git push` com destino `main`           | Bloqueado pelo hook `guard-git.sh`                 |
| `git commit` ou `git push` numa branch fora do padrão `<tipo>/<descricao>` | Bloqueado pelo hook `guard-git.sh` |
| `gh pr merge`, `gh stack merge`         | Sempre pede confirmação à pessoa                   |
| `make ...`, `git status/diff/log/branch`, `gh pr view/checks` | Liberado sem confirmação     |
| Editar um `.go`                         | Formatado na hora pelo hook `format-go.sh`         |

- Os hooks precisam de `jq` e Docker no host. Se faltar algum, o hook avisa e não bloqueia.
- Ao receber um pedido de mudança, o agente cria a branch antes de editar e entrega o trabalho como PR.
- Crie a branch num comando separado do commit. O guard olha a branch atual, então `git switch -c x && git commit` na `main` é bloqueado.
- Não contorne as travas. Se uma delas estiver errando, corrija o hook num PR.
