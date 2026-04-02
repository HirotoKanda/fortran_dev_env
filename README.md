# Fortran Ubuntu Dev Container

This folder provides a Docker-based development environment for Fortran work on Ubuntu.

It includes:

- Ubuntu 24.04
- `gfortran`
- LAPACK and BLAS development libraries
- Neovim
- AstroNvim template config
- Starship prompt
- JetBrainsMono Nerd Font
- `zsh`
- `lsd`
- `zsh-autosuggestions`
- `zsh-autocomplete`
- `zsh-syntax-highlighting`
- `zsh-completions`
- `sudo` for the default non-root user
- VS Code Dev Container support

## Installed Packages and Tools

The image installs these core packages:

- `gfortran`
- `liblapack-dev`
- `libblas-dev`
- `git`
- `curl`
- `wget`
- `ripgrep`
- `fd-find`
- `python3`
- `python3-pip`
- `lua5.4`
- `luarocks`
- `lsd`
- `zsh`
- `sudo`
- `zsh` plugins for autosuggestions, autocomplete, syntax highlighting, and completions

Additional setup:

- Neovim is installed from the latest upstream release archive
- AstroNvim template is cloned into `/home/<username>/.config/nvim`
- Starship is installed into `/usr/local/bin`
- Starship uses the copied local config in `/home/<username>/.config/starship.toml`
- `ls` is aliased to `lsd` in both `bash` and `zsh`
- JetBrainsMono Nerd Font is installed under `/usr/local/share/fonts/JetBrainsMonoNerdFont`
- Zsh plugins are installed under `/usr/local/share/zsh/plugins`

## Default User

By default, the container runs as:

- user: `Hiroto`
- uid: `1001`
- gid: `1001`

The configured container user has passwordless `sudo`, so you can install packages from inside the container:

```bash
sudo apt update
sudo apt install gdb
```

## Build the Image

From this folder:

```bash
./build-image.sh
```

This is equivalent to:

```bash
docker build \
  --build-arg USERNAME=Hiroto \
  --build-arg USER_UID=1001 \
  --build-arg USER_GID=1001 \
  -t fortran-dev-ubuntu .
```

To pick a different username at build time:

```bash
./build-image.sh --username developer
```

You can also override the UID, GID, and image tag:

```bash
./build-image.sh --username developer --uid 1000 --gid 1000 --tag fortran-dev-developer
```

If you prefer the raw Docker command:

```bash
docker build \
  --build-arg USERNAME=developer \
  --build-arg USER_UID=1000 \
  --build-arg USER_GID=1000 \
  -t fortran-dev-developer .
```

## Run the Container

To start an interactive shell with the current folder mounted into `/workspace`:

```bash
docker run --rm -it -v "$(pwd):/workspace" fortran-dev-ubuntu
```

If you built with a custom tag, use that tag instead.

If you want to use a pre-created host directory without the `/workspace` path inside the container, mount it to another location and set the working directory explicitly:

```bash
docker run --rm -it \
  -v "/path/to/existing/project:/project" \
  -w /project \
  fortran-dev-ubuntu
```

Do not mount over the container user's home directory such as `/home/Hiroto` or `/home/developer`, because that would hide the container's shell, Starship, and Neovim configuration.

Inside the container:

- your working directory is `/workspace` by default, or the path passed with `-w`
- your shell is `zsh`
- the Starship prompt is enabled with the copied local config
- `ls` is aliased to `lsd`
- zsh completions, autosuggestions, autocomplete, and syntax highlighting are enabled
- `nvim` is available

## Compile Fortran Code

Example:

```bash
gfortran -Wall -Wextra -g hello.f90 -llapack -lblas -o hello
./hello
```

## Use AstroNvim

Launch Neovim with:

```bash
nvim
```

On first use, AstroNvim may install plugins and complete setup inside the container user's home directory.

## VS Code Support

This folder includes:

- `.devcontainer/devcontainer.json`
- `.devcontainer/post-create.sh`
- `.vscode/settings.json`
- `.vscode/extensions.json`
- `.vscode/tasks.json`

### Reopen in Container

In VS Code:

1. Open this folder.
2. Install the Dev Containers extension if prompted.
3. Run `Dev Containers: Reopen in Container`.

The devcontainer setup:

- builds from the local `Dockerfile`
- opens the workspace at `/workspace`
- uses the default `Hiroto` user from `.devcontainer/devcontainer.json`
- installs `fortls` and `fprettify` after container creation

### Recommended Extensions

The workspace recommends:

- Modern Fortran
- Docker
- Dev Containers
- Even Better TOML

### Included VS Code Defaults

The workspace settings configure:

- `fortls` from `/home/Hiroto/.local/bin/fortls` in the default devcontainer build
- `fprettify` as the formatter
- `gfortran` as the linter/compiler
- `zsh` as the integrated terminal shell

### Included Build Task

VS Code includes a default task to build the active Fortran file:

- task name: `Fortran: build active file`

It compiles the current file with:

```bash
gfortran -Wall -Wextra -g <file> -llapack -lblas -o <output>
```

## Notes

- The image is intended for interactive development, not minimal production deployment.
- The default UID/GID is `1001` because Ubuntu 24.04 base images may already reserve `1000`.
- The image username can be changed at build time with `./build-image.sh --username <name>` or `docker build --build-arg USERNAME=<name> ...`.
- If you install extra packages interactively with `apt`, those changes live only in that container unless you commit or rebuild with Dockerfile changes.
