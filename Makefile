# Fora do container, os comandos Go rodam no serviço `dev` do compose:
# via `exec` se ele estiver de pé (`make up`, mais rápido), senão num container
# descartável. Dentro do container (DEV_CONTAINER=1), rodam direto.
ifeq ($(DEV_CONTAINER),1)
RUN :=
else ifneq ($(shell docker compose ps --status running -q dev 2>/dev/null),)
RUN := docker compose exec dev
else
RUN := docker compose --progress quiet run --rm dev
endif

.DEFAULT_GOAL := help

.PHONY: help
help: ## Lista os comandos disponíveis
	@grep -E '^[a-zA-Z_-]+:.*?## ' $(MAKEFILE_LIST) | awk 'BEGIN {FS = ":.*?## "}; {printf "  \033[36m%-13s\033[0m %s\n", $$1, $$2}'

.PHONY: image
image: ## Constrói a imagem do ambiente de desenvolvimento
	docker compose build

.PHONY: up
up: ## Deixa o container de desenvolvimento de pé (acelera os comandos)
	docker compose up -d --wait dev

.PHONY: down
down: ## Para o container de desenvolvimento (mantém os caches)
	docker compose down

.PHONY: shell
shell: ## Abre um shell no container de desenvolvimento
	docker compose --progress quiet run --rm dev bash

.PHONY: build
build: ## Compila todos os pacotes
	$(RUN) go build ./...

.PHONY: test
test: ## Roda os testes com detector de race e ordem aleatória
	$(RUN) go test -race -shuffle=on ./...

.PHONY: cover
cover: ## Roda os testes e mostra a cobertura por função
	$(RUN) sh -c 'go test -race -coverprofile=coverage.out ./... && go tool cover -func=coverage.out'

.PHONY: fmt
fmt: ## Formata o código
	$(RUN) golangci-lint fmt

.PHONY: fmt-file
fmt-file: ## Formata um arquivo: make fmt-file FILE=caminho.go
	$(RUN) golangci-lint fmt $(FILE)

.PHONY: fmt-check
fmt-check: ## Falha se algum arquivo não estiver formatado
	$(RUN) golangci-lint fmt --diff

.PHONY: vet
vet: ## Análise estática com go vet
	$(RUN) go vet ./...

.PHONY: lint
lint: ## Roda o golangci-lint
	$(RUN) golangci-lint run

.PHONY: vuln
vuln: ## Procura vulnerabilidades conhecidas nas dependências
	$(RUN) govulncheck ./...

.PHONY: tidy
tidy: ## Ajusta go.mod e go.sum
	$(RUN) go mod tidy

.PHONY: tools-update
tools-update: ## Atualiza as ferramentas de tools/ para a versão mais recente
	$(RUN) sh -c 'for m in $$(find tools -name go.mod); do (cd $$(dirname $$m) && go get tool && go mod tidy) || exit 1; done'
	@echo "Ferramentas atualizadas. Rode 'make image' e 'make check'."

.PHONY: check
check: fmt-check vet lint test vuln ## Portão de qualidade: precisa passar antes de commit/PR

.PHONY: clean
clean: ## Remove containers e volumes de cache do ambiente
	docker compose down --volumes --remove-orphans
