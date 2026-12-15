if status is-interactive
    # Vi mode
    fish_vi_key_bindings
    # Ctrl+F: fuzzy-jump to a repo (functions/rp.fish), same as zsh
    bind -M insert ctrl-f 'commandline -r " rp"; commandline -f execute'
    bind -M default ctrl-f 'commandline -r " rp"; commandline -f execute'

    fastfetch
end

# Environment
set -gx EDITOR nvim
set -gx VISUAL nvim
set -gx SUDO_EDITOR nvim

# PATH
fish_add_path ~/.local/bin
fish_add_path ~/.bin
fish_add_path ~/.cargo/bin

set -gx PNPM_HOME ~/.local/share/pnpm
fish_add_path $PNPM_HOME/bin

# zoxide (2026-12-04): same as ~/.shell_exports
set -gx _ZO_EXCLUDE_DIRS "$HOME:/tmp/*:$HOME/Downloads/*"
set -gx _ZO_FZF_OPTS "--height 40% --reverse --preview 'ls --color=always -A {2..}'"

# Aliases
alias uuid 'uuidgen | tr -d "\n" | wl-copy && echo "UUID copied to clipboard: $(wl-paste)"'
alias ds_compress '~/.config/scripts/discord-compress.sh'

alias up 'paru && flatpak update'

# Shell integrations
direnv hook fish | source
fzf --fish | source
starship init fish | source
zoxide init fish --cmd cd | source  # zoxide as cd, same as zsh (2026-12-04)
