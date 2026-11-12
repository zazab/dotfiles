# Dotfiles Agents Documentation

This document contains the compiled knowledge and configuration details for the dotfiles project.

## Overview

This is an Ansible-based configuration management project that sets up a developer's environment with Vim/neovim, Zsh, Tmux/Zellij, Git, and various development tools. The project emphasizes modularity and extensibility.

---

## Table of Contents

1. [Environment Setup](#environment-setup)
2. [Vim/Neovim Configuration](#vimneovim-configuration)
3. [Zsh Configuration](#zsh-configuration)
4. [Terminal Multiplexers](#terminal-multiplexers)
5. [K8s Utilities](#k8s-utilities)
6. [Custom Extensions](#custom-extensions)

---

## Environment Setup

### Ansible Playbook Execution

**Basic setup:**
```bash
ansible-playbook -c local -i localhost, strap_configs.yaml
```

**With specific roles:**
```bash
ansible-playbook -c local -i localhost, strap_configs.yaml -t zsh,shell -e terminal_multiplexer=zellij
```

**Quick Zsh setup script:**
```bash
./apply_zsh.sh
```

### Pre-requirements
- Ansible installed on control node
- SSH access to target hosts (localhost or remote servers)
- Target OS family support (Darwin/macOS for brew, Debian/Ubuntu for Linux)

---

## Vim/Neovim Configuration

### Structure
- **Plugin Manager**: Lazy.nvim (https://github.com/folke/lazy.nvim)
- **Color Scheme**: iceberg
- **Data Directory**: `~/.local/share/nvim/lazy/`

### Configuration Files

#### Main Entry Point (`init.lua`)
```lua
local load = function(mod)
  package.loaded[mod] = nil
  require(mod)
end

load('user.settings')
load('user.keymaps')
require('user.plugins')

pcall(vim.cmd.colorscheme, 'iceberg')
```

#### User Settings (`lua/user/settings.lua`)

**General Options:**
```lua
vim.opt.number = true                 -- Show line numbers
vim.opt.mouse = 'nv'                  -- Mouse support (normal + visual)
vim.opt.updatetime = 500              -- Update timeout in ms
vim.opt.encoding = 'utf8'            -- File encoding

-- Search settings
vim.opt.ignorecase = true            -- Case-insensitive search
vim.opt.smartcase = true             -- Smart case (preserve case if typed uppercase)
vim.opt.hlsearch = true              -- Highlight matches
vim.opt.incsearch = true             -- Incremental search

-- Visual feedback
vim.opt.errorbells = false           -- Disable error bells
vim.opt.visualbell = true            -- Use visual bell instead

-- Display options
vim.opt.listchars = 'tab:▸ ,trail:·,eol:¶,extends:→,precedes:←,nbsp:×'
vim.opt.scrolloff = 5                -- Scroll padding
vim.opt.showcmd = true               -- Show command line
vim.opt.title = true                 -- Show title bar
vim.opt.colorcolumn = '80,120'       -- Visual column markers

-- Clipboard & tabs
vim.opt.clipboard = 'unnamed'        -- Copy to system clipboard
vim.opt.history=1000                 -- Command history size
vim.opt.undolevels=1000             -- Undo levels
vim.opt.expandtab = true             -- Convert tabs to spaces
vim.opt.tabstop = 2                  -- Tab width
vim.opt.shiftwidth = 2               -- Indent width
vim.opt.wrap = false                 -- Don't wrap lines
vim.opt.wildmenu = true              -- Menu for autocomplete
```

**Key Bindings** (`lua/user/keymaps.lua`)

**Navigation:**
```lua
nmap('<C-j>', '<C-W>j')  -- Next window (down)
nmap('<C-k>', '<C-W>k')  -- Previous window (up)
nmap('<C-h>', '<C-W>h')  -- Left window
nmap('<C-l>', '<C-W>l')  -- Right window

nmap('<leader>+', '<C-W>+')     -- Increase window size
nmap('<leader>-', '<C-W>-')     -- Decrease window size
nmap('<leader>_', '<c-w>_')     -- Resize (equal)

-- Text manipulation
nmap('0', '^')           -- Move to first non-whitespace char
nmap('j', 'gj')          -- Follow word on next line
nmap('k', 'gk')          -- Follow word on previous line
nmap('<leader>llll', ':set list!<cr>')  -- Toggle whitespace display

-- File operations
nmap('<leader>w', ':w<cr>')       -- Save file
nmap('<leader><cr>', ':noh<cr>')  -- Clear search highlights
nmap('<leader>bd', ':bd<cr>')     -- Delete buffer
```

**Leader Key:** Space bar (`vim.g.mapleader = ' '`)

#### Plugins (`lua/user/plugins.lua`)
- **Telescope**: Advanced file/search finder
- **Neo-tree**: File explorer with tree view
- **Neogit**: Git integration within Vim
- **Syntastic**: Syntax checking/linting
- **Lualine**: Status line customization
- **Tagbar**: Symbol browser for C/C++, Rust, etc.
- **Easymotion**: Fast text jumping
- **Indent guides**: Visual indent markers
- **Detectindent**: Smart indentation detection
- **Argwrap**: Argument wrapping helpers
- **Vim-gurl**: GitHub URL handling

---

## Zsh Configuration

### Architecture

The Zsh configuration uses a modular approach with automatic loading of all `*.zsh` files from specific directories:

```
~/.zsh/
├── alias.d/          # Grouped aliases by purpose
│   ├── global.zsh    # Global shell options
│   ├── git.zsh       # Git aliases
│   ├── docker.zsh    # Docker aliases
│   ├── k8s.zsh       # K8s related
│   └── ...
├── custom.d/         # User-specific customizations (copied via playbook)
│   ├── avito.zsh     # Company-specific configs
│   ├── ilo.zsh       # ILO server utilities
│   └── mktmp.zsh     # Temporary directory helpers
├── zshrc.d/          # Zshrc enhancements
│   ├── p10k.zsh      # Powerlevel10k theme
│   ├── history.zsh   # History settings
│   ├── rvm.zsh       # Ruby version manager
│   └── ...
└── profile.d/        # Profile modifications
    ├── fzf.zsh       # Fuzzy finder configuration
    ├── keybindings.zsh # Keyboard shortcuts
    └── tokens.zsh     # API token helpers
```

### Key Features

#### Shell Shortcuts (`global.zsh`)
```zsh
# Global operators as aliases
alias -g G='| grep'          # Pipe to grep
alias -g GO='| grep -o'      # Pipe to grep - only matching
alias -g S='| sort'          # Pipe to sort
alias -g SK='| sort -k '     # Sort with keys
alias -g L='| less'          # Pipe to less
alias -g H='| head'          # Pipe to head
alias -g T='| tail'          # Pipe to tail
alias -g SU='| sort | uniq'  # Unique sorted list
alias -g WC='| wc -l'        # Line count
alias -g PBC='| pbcopy'      # Copy to clipboard

# Quick copy alias (incomplete, likely continues)
```

#### Fuzzy Finder (`profile.d/fzf.zsh`)
```zsh
export FZF_DEFAULT_COMMAND='fd --type f --exclude .git --ex'
export FZF_DEFAULT_OPTS='--color dark'
```

#### K8s Session Management

**`kcfork` command** creates a session-specific kubeconfig:
- Copies `~/.kube/config` to temp directory
- Allows switching between clusters safely
- Changes are lost when session ends (ephemeral)

**Available commands:**
- `kcfork` - Create session config copy
- `kcreset` - Reset to standard config
- `kcrefresh` - Refresh from standard
- `kcpersist` - Save session config back to standard

#### Custom Utilities

**Avito Configuration** (`.zsh/custom.d/avito.zsh`):
```zsh
# Python package mirrors
export PIP_INDEX_URL=http://pypi.k.avito.ru/pypi/
export PIP_TRUSTED_HOST=pypi.k.avito.ru
export PIP_EXTRA_INDEX_URL=https://pypi.org/pypi/

# Vault configuration
export VAULT_ADDR="https://active.vault.service.avito:8200"
export VAULT_CACERT=/Users/evpersienko/.avito/certs/root_rsa_2025.crt

# Go proxy settings
export GONOPROXY="go.avito.ru"
export GONOSUMDB="go.avito.ru"

# Tiller namespace (Helm 3)
export TILLER_NAMESPACE="tiller"

# Vault switching functions
ru_vault() {
    echo "Switching to RU-vault"
    export VAULT_ADDR="https://active.vault.service.avito:8200"
}

uz_vault() {
    echo "Switching to UZ-vault"
    export VAULT_ADDR=https://vault-uz-01.sc.uz.internal:8200
}
```

**Metal/ILO Utilities** (`.zsh/custom.d/ilo.zsh`):
```zsh
# Get ILO IP for a node
get_ilo_ip() {
    local node="$1"
    dig $node.admin.msk.avito.ru +noall +answer | tail -n 1 | awk '{print $5}'
}

# Get Metal device ID by ILO IP
get_metal_id() {
    local ip="$1"
    local out=$(infra metal device list -o json)
    jq --arg ipmi_ip "$ip" '.[] | select(.ipmi_ip == $ipmi_ip) | .id' <<< "$out"
}

# Get Metal ID by node name
get_metal_id_by_name() {
    local node="$1"
    get_ilo_ip $node | get_metal_id
}

# Get ILO credentials and copy to clipboard
get_ilo_cred() {
    local node="$1"
    local creds=$(infra metal device credentials "$node")
    echo "$creds" | grep "password" | awk '{ print $2 }' | pbcopy
    echo "login $(echo $creds | grep "login" | awk '{ print $2 }'), password copied"
}

# Open ILO web interface
open_ilo() {
    local node="$1"
    get_ilo_cred "$node"
    sleep 2
    open "https://$node.admin.msk.avito.ru"
}

alias creds="get_ilo_cred"
alias ilo="open_ilo"
```

**Temporary Directory Helper** (`.zsh/custom.d/mktmp.zsh`):
```zsh
function mktmp() {
    local prefix created_dir
    
    # Use provided prefix or generate with timestamp
    local prefix="$1"
    if [[ -z "$prefix" ]]; then
        prefix="generic-$(date -Idate)"
    fi
    
    # Create temp directory (or use PERSISTENT_TMP=$HOME/code/Duty-general)
    created_dir=$(mktemp -d -p "${PERSISTENT_TMP-/tmp}" -t "$prefix")
    
    echo "using ${created_dir}"
    cd "${created_dir}"
}

# Example: codex_duty creates temp dir in Duty-general
function codex_duty() {
    PERSISTENT_TMP=$HOME/code/Duty-general mktmp $@
    codex
}
```

---

## Terminal Multiplexers

### Tmux Configuration
- **Theme**: Default (can be customized)
- **Keybindings**: tmux-compatible defaults
- **Terminal Emulator**: Alacritty (default)

### Zellij Configuration
- **Theme**: Tokio Night
- **Status Line**: `zjstatus`
- **Keybindings**: tmux-compatible for easy switching

#### Installation & Selection
```bash
# Default: Tmux with Alacritty
ansible-playbook -c local -i localhost, strap_configs.yaml -t shell

# With Zellij
ansible-playbook -c local -i localhost, strap_configs.yaml -t zellij,shell -e terminal_multiplexer=zellij

# Both can be installed simultaneously
```

---

## K8s Utilities

### Local K8s Helpers
Located in `~/.local/bin/` (created by playbook):

- **`describe_cluster`**: Display cluster information
- **`describe_ns`**: Describe Kubernetes namespace
- **`k8s`**: Universal kubectl command wrapper

These provide a consistent interface for common K8s operations.

---

## Calendar Health Check (macOS)

`~/bin/cal_ghost_check` (source: `roles/scripts/files/cal_ghost_check`, installed by the `scripts` role).

Symptom it covers: Calendar.app's Exchange client (`exchangesyncd`) stops applying deletions while it keeps applying creates/updates, so events deleted or moved in Outlook stay visible forever ("ghosts"). The native Exchange account is the only place this happens; the Outlook app is unaffected.

```bash
cal_ghost_check                 # check Exchange calendars, update snapshot
cal_ghost_check --all           # every calendar (iCloud, Google, subscribed)
cal_ghost_check --days 30       # narrower window (default: +-365 days)
cal_ghost_check --json          # machine-readable, for scripting/monitoring
cal_ghost_check --no-sync       # skip exchangesyncd liveness probe
cal_ghost_check --reset         # drop history, start a fresh baseline
```

Exit codes: `0` ok, `1` warning, `2` problem. Snapshots live in `~/.local/state/cal_ghost_check/state.json`, keyed by scope+window, keeping 24 runs of history.

What it reports:

- **event count delta** vs previous run (warning above `max(10, 1%)`) — the early ghost signal
- **duplicates** (same title + start, distinct server UIDs); duplicates created by *different organizers* exist server-side and are reported as `[info]`, not problems
- **future "cancelled" events** (titles prefixed `Canceled:` / `Отменено:` still in the future)
- **`exchangesyncd` liveness** — 200/5xx counts from `log show --last 3h`

Fix when it warns: quit Calendar, then **System Settings → Internet Accounts → Exchange → toggle "Calendars" off and on**. That rebuilds the account's local cache from the server; nothing changes server-side and the Outlook app is untouched. Removing the account entirely is the fallback.

First invocation compiles the embedded Swift helper into `~/.cache/cal_ghost_check/` (~10 s) and asks for Calendar access once. Nothing is stored in the repo.

---

## Custom Extensions

### How to Add Custom Configurations

1. **Create in `roles/zsh/files/`:**
   ```
   roles/zsh/files/
   ├── custom.d/your-config.zsh
   ├── alias.d/your-aliases.zsh
   ├── zshrc.d/your-enhancements.zsh
   └── profile.d/your-profile-settings.zsh
   ```

2. **Run playbook to copy to home:**
   ```bash
   ansible-playbook -c local -i localhost, strap_configs.yaml -t zsh \
       -e home=$HOME \
       -e custom_items=your-config \
       --diff  # or just run without --diff to actually install
   ```

3. **Source manually (if already installed):**
   ```bash
   source ~/.zsh/custom.d/your-config.zsh
   ```

### Template Examples

Based on the existing structure, here are templates you can create:

#### Example: Git Helper Config
```zsh
# roles/zsh/files/custom.d/git-helpers.zsh

function git_commit_msg() {
    # Your commit message generation logic
}

alias gcm="git commit -m"
alias gcmsg='git commit --fixup $1'
```

#### Example: Service Management
```zsh
# roles/zsh/files/custom.d/service-mgmt.zsh

function service_health() {
    # Health check for services
}

alias svchealth="service_health"
```

---

## Quick Reference

### Common Commands

**Playbook execution:**
```bash
# Full setup
ansible-playbook -c local -i localhost, strap_configs.yaml

# Just Zsh
./apply_zsh.sh

# With custom configs
ansible-playbook -c local -i localhost, strap_configs.yaml \
    -t zsh \
    -e home=$HOME \
    -e custom_items=avito,ilo,custom-config
```

**K8s session switching:**
```bash
kcfork          # Create session-specific kubeconfig
kcreset         # Reset to standard config
kcrefresh       # Refresh from standard
kcpersist       # Save current to standard
```

---

## Maintenance & Updates

### Updating Configuration Files
- Edit files in `roles/zsh/files/`, `roles/vim/files/`, etc.
- Re-run playbook:
  ```bash
  ansible-playbook -c local -i localhost, strap_configs.yaml -t zsh --diff
  ```

### Version Control
- The project itself is version controlled (`.gitignore` present)
- Sensitive data should be excluded from repository
- Custom items can be tracked separately or stored in home directory

---

## Support & Troubleshooting

### Common Issues

**Zsh not loading custom configs:**
```bash
# Check which .zsh files are loaded
echo $fpath
echo $PATH | grep -o '\.zsh'

# Source specific config manually
source ~/.zsh/custom.d/avito.zsh
```

**Vim plugins not loading:**
```bash
# Reinstall lazy.nvim
rm -rf ~/.local/share/nvim/lazy
cd ~ && nix develop --command "lazy install"  # or use your package manager
```

**Ansible playbook issues:**
```bash
# Check Ansible version
ansible --version

# Dry run to see what would change
ansible-playbook -c local -i localhost, strap_configs.yaml --check
```

---

## Additional Resources

- **Lazy.nvim**: https://github.com/folke/lazy.nvim
- **Zsh**: http://www.zsh.org/
- **Powerlevel10k**: https://github.com/romkatv/powerlevel10k
- **FZF**: https://github.com/junegunn/fzf

---

## NixPKGS - Preferred Installation Method ⚡

### Overview

**Nix package manager** is now the preferred method for installing new applications and tools. This approach provides:

- **Reproducible builds** - Same environment across machines
- **Version isolation** - Multiple versions can coexist without conflicts
- **Dependency management** - No dependency hell
- **Rollback capability** - Easy to revert to previous states
- **Declarative configuration** - Environment as code

### Installation Requirements

#### macOS (Apple Silicon/M1/M2)
```bash
# Install nix installer for Apple Silicon
curl --proto '=https' --tlsv1.2 -sSf -L https://install.darwin-nix.com | sh

# Verify installation
nix --version
```

#### macOS (Intel/x86_64)
```bash
curl --proto '=https' --tlsv1.2 -sSf -L https://install.nix-os.org/install | sudo sh
```

### Usage Guidelines

#### 1. Installing New Applications

**Always prefer nix over Homebrew for new tools:**

```bash
# Example: Install a new tool via nix
nix profile install nixpkgs#git
nix profile install nixpkgs#golang
nix profile install nixpkgs#kubectl
```

#### 2. Using Nix Profiles

**Manage your personal collection of packages:**

```bash
# View installed packages
nix profile list

# Install a package
nix profile install nixpkgs#<package-name>

# Remove a package
nix profile uninstall <package-name>

# Edit your profile (add custom .nix files)
nano ~/.config/nix/profiles/per-user/$USER/profile.nix
```

#### 3. Common Package Patterns

```bash
# Git utilities
nix profile install nixpkgs#git
nix profile install nixpkgs#hub
nix profile install nixpkgs#git-lfs

# Container tools
nix profile install nixpkgs#docker-compose
nix profile install nixpkgs#kind
nix profile install nixpkgs#k3d

# Development tools
nix profile install nixpkgs#golang
nix profile install nixpkgs#rustup
nix profile install nixpkgs#nodejs
nix profile install nixpkgs#python311

# Utilities
nix profile install nixpkgs#fzf
nix profile install nixpkgs#ripgrep
nix profile install nixpkgs#just
```

### Migration Strategy

#### Keep Using Ansible for Core Setup
- **Do NOT migrate**: Vim, Zsh, Tmux, Zellij configurations (they work well via Ansible)
- **DO use Nix for**: New tools, utilities, development environments

#### When to Use Nix vs Homebrew

| Scenario | Recommended Method |
|----------|-------------------|
| Core editor/shell/terminal tools | Ansible + Nix |
| New utility tools | Nix |
| System-level packages | Homebrew (if nix not available) |
| Language runtimes (golang, rust, node) | Nix |
| Docker-related tools | Nix |
| macOS-specific system extensions | Homebrew |

### Benefits of This Approach

1. **Consistency**: Environment setup documented in `strategy.nix` or similar files
2. **Reproducibility**: Team members can reproduce exact same tooling
3. **No Conflicts**: Each package manages its own dependencies
4. **Easy Cleanup**: Single command to remove packages and their dependencies
5. **Version Pinning**: Can specify exact versions needed

### Example: New Developer Setup

```bash
# 1. Install Nix (one-time setup)
curl --proto '=https' --tlsv1.2 -sSf -L https://install.darwin-nix.com | sh

# 2. Clone repository and run Ansible for core configs
ansible-playbook -c local -i localhost, strap_configs.yaml

# 3. Install new development tools via Nix
nix profile install nixpkgs#<new-tool>

# 4. Optionally add to ~/.zshrc for persistent PATH updates
echo "export PATH=~/.nix-profile/bin:$PATH" >> ~/.zshrc
```

### Notes & Considerations

- **Apple Silicon Compatibility**: Only install packages compiled for `aarch64-darwin` or universal binaries
- **Check compatibility before installing**:
  ```bash
  nix eval 'nixpkgs#<package-name>' --json | jq .system
  ```

### Future Reference

As more tools move to Nix and better Apple Silicon support becomes available, the project will gradually shift towards using Nix exclusively for all tooling, while keeping Ansible for configuration management.

---

## Updated Installation Priority (2025)

1. **NixPKGS** - New preferred method for most applications
2. **Ansible Roles** - Core environment setup (vim, zsh, tmux, etc.)
3. **Homebrew** - Legacy or Nix-incompatible tools only

**New installations should always use Nix first**, unless:
- Package is not available in nixpkgs
- Software requires macOS-specific system extensions
- No Apple Silicon binaries exist
