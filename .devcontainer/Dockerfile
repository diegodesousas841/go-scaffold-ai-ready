FROM golang:1.27.3-trixie

ARG USERNAME=dev
ARG USER_UID=1000
ARG USER_GID=1000

# Usuário não-root: evita arquivos criados como root no bind mount
# e é exigido por ferramentas de agentes que se recusam a rodar como root.
RUN apt-get update \
    && apt-get install -y --no-install-recommends make \
    && rm -rf /var/lib/apt/lists/*

RUN groupadd --gid ${USER_GID} ${USERNAME} \
    && useradd --uid ${USER_UID} --gid ${USER_GID} --create-home --shell /bin/bash ${USERNAME} \
    && mkdir -p /go/pkg/mod /home/${USERNAME}/.cache/go-build \
    && chown -R ${USERNAME}:${USERNAME} /go /home/${USERNAME}/.cache \
    && git config --system --add safe.directory /workspace

USER ${USERNAME}
WORKDIR /workspace
