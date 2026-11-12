# ============================================
# Pure Zsh Built-in Keybindings
# No custom code - directly uses zle widgets
# ============================================

# Search navigation (vim-like)
bindkey '^[.' insert-last-word  # alt+. - go back in search history
bindkey '^[,' insert-next-word  # alt+, - forward in search history

# Screen buffer completion (tmux)
bindkey '^[/' screen-word-complete  # alt+/ - complete word from screen

# Vim-style navigation with Alt
bindkey '^[^[OA' insert-last-word  # alt-up - go back in search
bindkey '^[^[[A' insert-last-word

bindkey '^[^[OB' insert-next-word  # alt-down - forward in search
bindkey '^[^[[B' insert-next-word

# Autosuggestions
bindkey '^[s' autosuggest-toggle  # alt+s - toggle autosuggestions
bindkey '^L' forward-word  # Ctrl+L - forward word
bindkey '^[L' forward-char  # alt-L - forward char
bindkey '^[[1;3C' forward-word  # Alt+Right arrow
bindkey "^[[1;3D" backward-delete-word  # Alt+Left arrow (delete)
