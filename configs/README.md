# LazyVim Configuration

By default, LazyVim starter is cloned during image build. The Dockerfile includes:

```dockerfile
RUN git clone https://github.com/LazyVim/starter ~/.config/nvim \
    && rm -rf ~/.config/nvim/.git
```

## Customization Options

### Option 1: Use Default LazyVim (Current Setup)
- No action needed
- Standard LazyVim configuration loads on first `nvim` run
- Plugins auto-install on first launch

### Option 2: Mount Your Own Config
If you have a custom LazyVim config on your host:

```bash
docker run -it --rm \
  -v $(pwd):/home/dev/workspace \
  -v ~/.config/nvim:/home/dev/.config/nvim \
  devenv-python
```

### Option 3: Add Custom Config to Image
Place your custom LazyVim config in `configs/nvim/` and modify the Dockerfile:

```dockerfile
# Replace the git clone line with:
COPY --chown=dev:dev configs/nvim /home/dev/.config/nvim
```

## First Run

On first Neovim launch:
1. LazyVim will automatically install plugins
2. May take 30-60 seconds
3. Restart Neovim after installation completes

Or manually trigger:
```vim
:Lazy sync
```

## Recommended LazyVim Extras (Optional)

Inside Neovim, enable language-specific extras:

**Python:**
```vim
:LazyExtras
" Enable: lang.python
```

**TypeScript:**
```vim
:LazyExtras
" Enable: lang.typescript
```

Configuration persists if you keep the container or mount config from host.

## Persisting LazyVim Config

**Method 1 - Named Container:**
```bash
# Create named container (config persists in container)
docker run -it --name myproject -v $(pwd):/home/dev/workspace devenv-python

# Reattach later
docker start -ai myproject
```

**Method 2 - Volume:**
```bash
# Create named volume for LazyVim config
docker volume create lazyvim-config

# Mount it
docker run -it --rm \
  -v $(pwd):/home/dev/workspace \
  -v lazyvim-config:/home/dev/.config/nvim \
  devenv-python
```

**Method 3 - Host Mount (Recommended):**
```bash
# Use your host's LazyVim config directly
docker run -it --rm \
  -v $(pwd):/home/dev/workspace \
  -v ~/.config/nvim:/home/dev/.config/nvim \
  devenv-python
```
