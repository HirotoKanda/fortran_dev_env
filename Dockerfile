FROM ubuntu:24.04

SHELL ["/bin/bash", "-o", "pipefail", "-c"]

ARG USERNAME=Hiroto
ARG USER_UID=1001
ARG USER_GID=1001

ENV LANG=C.UTF-8
ENV LC_ALL=C.UTF-8
ENV TERM=xterm-256color
ENV ZSH_PLUGIN_DIR=/usr/local/share/zsh/plugins

ARG DEBIAN_FRONTEND=noninteractive

RUN apt-get update && apt-get install -y --no-install-recommends \
    bash \
    build-essential \
    ca-certificates \
    curl \
    fd-find \
    fontconfig \
    gfortran \
    git \
    lsd \
    locales \
    libblas-dev \
    liblapack-dev \
    lua5.4 \
    luarocks \
    python3 \
    python3-pip \
    ripgrep \
    sudo \
    unzip \
    wget \
    xclip \
    zsh \
    && locale-gen en_US.UTF-8 \
    && rm -rf /var/lib/apt/lists/*

RUN ln -sf /usr/bin/fdfind /usr/local/bin/fd

RUN arch="$(dpkg --print-architecture)" \
    && case "${arch}" in \
        amd64) nvim_arch="x86_64" ;; \
        arm64) nvim_arch="arm64" ;; \
        *) echo "Unsupported architecture: ${arch}" >&2; exit 1 ;; \
       esac \
    && curl -fsSL "https://github.com/neovim/neovim/releases/latest/download/nvim-linux-${nvim_arch}.tar.gz" \
      | tar -xz -C /opt \
    && ln -sf "/opt/nvim-linux-${nvim_arch}/bin/nvim" /usr/local/bin/nvim

RUN curl -fsSL https://starship.rs/install.sh | sh -s -- --yes --bin-dir /usr/local/bin

RUN mkdir -p /usr/local/share/fonts/JetBrainsMonoNerdFont \
    && curl -fsSL -o /tmp/JetBrainsMono.zip \
      https://github.com/ryanoasis/nerd-fonts/releases/latest/download/JetBrainsMono.zip \
    && unzip -q /tmp/JetBrainsMono.zip -d /usr/local/share/fonts/JetBrainsMonoNerdFont \
    && rm -f /tmp/JetBrainsMono.zip \
    && fc-cache -f

COPY starship.toml /usr/local/share/starship.toml

RUN mkdir -p "${ZSH_PLUGIN_DIR}" \
    && git clone --depth=1 https://github.com/zsh-users/zsh-autosuggestions \
      "${ZSH_PLUGIN_DIR}/zsh-autosuggestions" \
    && git clone --depth=1 https://github.com/marlonrichert/zsh-autocomplete \
      "${ZSH_PLUGIN_DIR}/zsh-autocomplete" \
    && git clone --depth=1 https://github.com/zsh-users/zsh-syntax-highlighting \
      "${ZSH_PLUGIN_DIR}/zsh-syntax-highlighting" \
    && git clone --depth=1 https://github.com/zsh-users/zsh-completions \
      "${ZSH_PLUGIN_DIR}/zsh-completions"

RUN existing_group="$(getent group "${USER_GID}" | cut -d: -f1 || true)" \
    && if [ -z "${existing_group}" ]; then \
         groupadd --gid "${USER_GID}" "${USERNAME}"; \
       fi \
    && useradd --uid "${USER_UID}" --gid "${USER_GID}" -m -s /usr/bin/zsh "${USERNAME}" \
    && echo "${USERNAME} ALL=(ALL) NOPASSWD:ALL" > "/etc/sudoers.d/${USERNAME}" \
    && chmod 0440 "/etc/sudoers.d/${USERNAME}" \
    && mkdir -p /workspace \
    && chown "${USER_UID}:${USER_GID}" /workspace

USER ${USERNAME}
ENV DEBIAN_FRONTEND=
ENV HOME=/home/${USERNAME}
ENV LANG=en_US.UTF-8
ENV LC_ALL=en_US.UTF-8
WORKDIR /home/${USERNAME}

RUN mkdir -p "${HOME}/.config" \
    && cp /usr/local/share/starship.toml "${HOME}/.config/starship.toml" \
    && git clone --depth=1 https://github.com/AstroNvim/template "${HOME}/.config/nvim" \
    && rm -rf "${HOME}/.config/nvim/.git"

RUN printf '\nalias ls=lsd\neval "$(starship init bash)"\n' >> "${HOME}/.bashrc" \
    && printf '\nalias ls=lsd\nfpath=(%s/zsh-completions/src $fpath)\nautoload -Uz compinit\ncompinit\nsource %s/zsh-autosuggestions/zsh-autosuggestions.zsh\nsource %s/zsh-autocomplete/zsh-autocomplete.plugin.zsh\nsource %s/zsh-syntax-highlighting/zsh-syntax-highlighting.zsh\neval "$(starship init zsh)"\n' \
      "${ZSH_PLUGIN_DIR}" "${ZSH_PLUGIN_DIR}" "${ZSH_PLUGIN_DIR}" "${ZSH_PLUGIN_DIR}" >> "${HOME}/.zshrc"

WORKDIR /workspace

CMD ["/usr/bin/zsh"]
