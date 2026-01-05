# Containerized Development Environment

Lightweight, disposable development containers with Neovim + LazyVim for Python, C#, and TypeScript/JavaScript projects.

## Quick Start

### 1. Build an Image

**Python:**
```bash
docker build --build-arg LANG=python --build-arg VERSION=3.12 -t devenv-python .
```

**C#/.NET:**
```bash
docker build --build-arg LANG=dotnet --build-arg VERSION=8.0 -t devenv-dotnet .
```

**TypeScript/JavaScript:**
```bash
docker build --build-arg LANG=node --build-arg VERSION=20 -t devenv-node .
```

### 2. Run a Container

Navigate to your project directory and run:

```bash
docker run -it --rm \
  -v $(pwd):/home/dev/workspace \
  devenv-python
```

Your code from the current directory will be mounted at `/home/dev/workspace` inside the container.

## Usage Examples

### Python Project

```bash
# Build Python 3.12 environment
docker build --build-arg LANG=python --build-arg VERSION=3.12 -t devenv-python .

# Start container with your project
cd ~/projects/my-python-app
docker run -it --rm -v $(pwd):/home/dev/workspace devenv-python

# Inside container:
# - Edit with: nvim
# - Git UI: lazygit
# - Run code: python main.py
# - Install deps: pip install -r requirements.txt
```

### C# Project

```bash
# Build .NET 8.0 environment
docker build --build-arg LANG=dotnet --build-arg VERSION=8.0 -t devenv-dotnet .

# Start container
cd ~/projects/my-csharp-app
docker run -it --rm -v $(pwd):/home/dev/workspace devenv-dotnet

# Inside container:
# - Create project: dotnet new console
# - Build: dotnet build
# - Run: dotnet run
```

### TypeScript/Node.js Project

```bash
# Build Node 20 with pnpm
docker build \
  --build-arg LANG=node \
  --build-arg VERSION=20 \
  --build-arg PACKAGE_MANAGER=pnpm \
  -t devenv-node .

# Start container
cd ~/projects/my-node-app
docker run -it --rm -v $(pwd):/home/dev/workspace devenv-node

# Inside container:
# - Install: pnpm install
# - Run: node index.js
# - TypeScript: tsc --init
```

## Build Arguments

| Argument | Values | Description |
|----------|--------|-------------|
| `LANG` | `python`, `dotnet`, `node` | Language runtime to install |
| `VERSION` | Version number | Runtime version (e.g., 3.12, 8.0, 20) |
| `PACKAGE_MANAGER` | `npm`, `pnpm`, `yarn` | Node.js package manager (node only) |

## Installed Tools

**All Images:**
- Neovim (latest stable)
- LazyVim (pre-configured)
- LazyGit (terminal Git UI)
- Git
- Build essentials (gcc, make, curl, wget)
- ripgrep, fd-find

**Python Image:**
- Python (specified version)
- pip, venv
- black, ruff, pytest, ipython

**C# Image:**
- .NET SDK (specified version)
- NuGet

**Node.js Image:**
- Node.js (specified version)
- npm/pnpm/yarn (as specified)
- TypeScript

## Workflow

1. **Build** an image once for a language
2. **Clone/create** your project on your laptop
3. **Run** container with project directory mounted
4. **Develop** inside container using Neovim
5. **Exit** container (Ctrl+D) - it auto-destroys with `--rm`
6. **Code persists** on your laptop

```
┌─────────────────────────────────────┐
│        Your Laptop (Host)           │
│                                     │
│  /home/kalle/projects/my-app/       │
│  ├── main.py                        │
│  ├── requirements.txt               │
│  └── ...                            │
│         ↓ mounted ↓                 │
│  ┌──────────────────────────────┐  │
│  │     Container (Disposable)   │  │
│  │                              │  │
│  │  /home/dev/workspace/        │  │
│  │  ├── main.py ← edit here     │  │
│  │  ├── requirements.txt        │  │
│  │  └── ...                     │  │
│  │                              │  │
│  │  Tools: nvim, lazygit, git   │  │
│  └──────────────────────────────┘  │
│                                     │
│  Changes sync automatically! ✓      │
└─────────────────────────────────────┘
```

## Helper Scripts

Use the build script for easier image creation:

```bash
./scripts/build.sh python 3.12
./scripts/build.sh dotnet 8.0
./scripts/build.sh node 20 pnpm
```

## Tips

**Keep containers running between sessions:**
```bash
# Start named container
docker run -it --name myproject -v $(pwd):/home/dev/workspace devenv-python

# Later, reattach to same container
docker start -ai myproject

# When done with project, remove it
docker rm myproject
```

**SSH agent forwarding (for git):**
```bash
docker run -it --rm \
  -v $(pwd):/home/dev/workspace \
  -v $SSH_AUTH_SOCK:/ssh-agent \
  -e SSH_AUTH_SOCK=/ssh-agent \
  devenv-python
```

**Custom Neovim config:**
```bash
# Mount your own LazyVim config
docker run -it --rm \
  -v $(pwd):/home/dev/workspace \
  -v ~/.config/nvim:/home/dev/.config/nvim \
  devenv-python
```

## Maintenance

**Update base image:**
```bash
docker build --no-cache --build-arg LANG=python --build-arg VERSION=3.12 -t devenv-python .
```

**Clean up:**
```bash
# Remove all dev images
docker rmi devenv-python devenv-dotnet devenv-node

# Clean build cache
docker builder prune
```

## System Requirements

- Docker Engine 20.10+
- Linux, macOS, or Windows with WSL2
- Minimum 2GB RAM per container
- ~1-2GB disk space per image

## Troubleshooting

**Permission issues with mounted files:**
- Container user has UID 1000 (matches most Linux users)
- If your host UID is different, modify Dockerfile line: `useradd -m -s /bin/bash -u <your-uid> dev`

**Neovim plugins not loading:**
- First run: `:Lazy sync` inside Neovim
- LazyVim downloads plugins on first launch

**Can't save files:**
- Ensure directory is properly mounted with `-v`
- Check write permissions on host directory
