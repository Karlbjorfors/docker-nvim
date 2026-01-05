# Lightweight Development Environment - Multi-Language Support
# Build with: docker build --build-arg LANG=python --build-arg VERSION=3.12 -t devenv-python .

ARG LANG=python
ARG VERSION=3.12
ARG EXTRAS=""

# Base stage - common for all languages
FROM ubuntu:24.04 AS base

# Avoid prompts during package installation
ENV DEBIAN_FRONTEND=noninteractive
ENV TERM=xterm-256color

# Install common dependencies and tools
RUN apt-get update && apt-get install -y \
    git \
    curl \
    wget \
    unzip \
    ripgrep \
    fd-find \
    build-essential \
    software-properties-common \
    ca-certificates \
    gnupg \
    && rm -rf /var/lib/apt/lists/*

# Install Neovim (latest stable from official releases)
RUN curl -Lo /tmp/nvim.tar.gz "https://github.com/neovim/neovim-releases/releases/download/stable/nvim-linux-x86_64.tar.gz" \
    && tar -C /opt -xzf /tmp/nvim.tar.gz \
    && ln -s /opt/nvim-linux-x86_64/bin/nvim /usr/local/bin/nvim \
    && rm /tmp/nvim.tar.gz

# Install LazyGit
RUN LAZYGIT_VERSION=$(curl -s "https://api.github.com/repos/jesseduffield/lazygit/releases/latest" | grep -Po '"tag_name": "v\K[^"]*') \
    && curl -Lo /tmp/lazygit.tar.gz "https://github.com/jesseduffield/lazygit/releases/latest/download/lazygit_${LAZYGIT_VERSION}_Linux_x86_64.tar.gz" \
    && tar xf /tmp/lazygit.tar.gz -C /tmp \
    && install /tmp/lazygit /usr/local/bin \
    && rm -rf /tmp/lazygit*

# Create non-root user with UID 1000 (matches most Linux hosts)
# If UID 1000 exists, modify it; otherwise create new user
RUN if id 1000 >/dev/null 2>&1; then \
        usermod -l dev -d /home/dev -m $(id -nu 1000); \
    else \
        useradd -m -s /bin/bash -u 1000 dev; \
    fi

# ============================================================
# Python Stage
# ============================================================
FROM base AS python-env

ARG VERSION=3.12

# Install Python and common development tools
RUN add-apt-repository ppa:deadsnakes/ppa -y \
    && apt-get update \
    && apt-get install -y \
    python${VERSION} \
    python${VERSION}-venv \
    python${VERSION}-dev \
    python3-pip \
    && rm -rf /var/lib/apt/lists/*

# Create symlinks for python and pip
RUN update-alternatives --install /usr/bin/python python /usr/bin/python${VERSION} 1 \
    && update-alternatives --install /usr/bin/python3 python3 /usr/bin/python${VERSION} 1

# Remove EXTERNALLY-MANAGED marker to allow pip installs (safe for disposable containers)
RUN rm -f /usr/lib/python${VERSION}/EXTERNALLY-MANAGED

# Install common Python dev tools
RUN pip3 install --no-cache-dir \
    black \
    ruff \
    pytest \
    ipython

# ============================================================
# .NET Stage
# ============================================================
FROM base AS dotnet-env

ARG VERSION=8.0

# Install .NET SDK
RUN wget https://packages.microsoft.com/config/ubuntu/24.04/packages-microsoft-prod.deb -O packages-microsoft-prod.deb \
    && dpkg -i packages-microsoft-prod.deb \
    && rm packages-microsoft-prod.deb \
    && apt-get update \
    && apt-get install -y dotnet-sdk-${VERSION} \
    && rm -rf /var/lib/apt/lists/*

# ============================================================
# Node.js Stage
# ============================================================
FROM base AS node-env

ARG VERSION=20
ARG PACKAGE_MANAGER=npm

# Install Node.js
RUN curl -fsSL https://deb.nodesource.com/setup_${VERSION}.x | bash - \
    && apt-get install -y nodejs \
    && rm -rf /var/lib/apt/lists/*

# Install package manager (pnpm or yarn if specified)
RUN if [ "$PACKAGE_MANAGER" = "pnpm" ]; then npm install -g pnpm; fi \
    && if [ "$PACKAGE_MANAGER" = "yarn" ]; then npm install -g yarn; fi

# Install TypeScript globally
RUN npm install -g typescript

# ============================================================
# Final Stage - Select based on LANG argument
# ============================================================
FROM ${LANG}-env AS final

# Switch to non-root user
USER dev
WORKDIR /home/dev

# Add user's local bin to PATH for pip-installed tools
ENV PATH="/home/dev/.local/bin:${PATH}"

# Set default editor for git and other tools
ENV EDITOR=nvim
ENV VISUAL=nvim

# Install LazyVim
RUN git clone https://github.com/LazyVim/starter ~/.config/nvim \
    && rm -rf ~/.config/nvim/.git

# Create workspace directory
RUN mkdir -p /home/dev/workspace

# Set working directory for mounted projects
WORKDIR /home/dev/workspace

# Configure git safe directory (for mounted volumes)
RUN git config --global --add safe.directory '*'

# Default command: start bash
CMD ["/bin/bash"]
