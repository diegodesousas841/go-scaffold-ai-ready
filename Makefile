# Fora do container, os comandos Go rodam no serviço `dev` do compose.
# Dentro do container (DEV_CONTAINER=1), rodam direto.
ifeq ($(DEV_CONTAINER),1)
RUN :=
else
RUN := docker compose --progress quiet run --rm dev
endif

.DEFAULT_GOAL := help

.PHONY: help
help: ## Lista os comandos disponíveis
	@grep -E '^[a-zA-Z_-]+:.*?## ' $(MAKEFILE_LIST) | awk 'BEGIN {FS = ":.*?## "}; {printf "  \033[36m%-10s\033[0m %s\n", $$1, $$2}'

.PHONY: image
image: ## Constrói a imagem do ambiente de desenvolvimento
	docker compose build

.PHONY: shell
shell: ## Abre um shell no container de desenvolvimento
	docker compose --progress quiet run --rm dev bash

.PHONY: build
build: ## Compila todos os pacotes
	$(RUN) go build ./...

.PHONY: test
test: ## Roda os testes
	$(RUN) go test ./...

.PHONY: fmt
fmt: ## Formata o código
	$(RUN) gofmt -l -w .

.PHONY: vet
vet: ## Análise estática com go vet
	$(RUN) go vet ./...

.PHONY: tidy
tidy: ## Ajusta go.mod e go.sum
	$(RUN) go mod tidy

.PHONY: clean
clean: ## Remove containers e volumes de cache do ambiente
	docker compose down --volumes --remove-orphans
