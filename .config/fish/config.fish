if status is-interactive
    set fish_greeting

    if command -v starship &>/dev/null
        starship init fish | source
    end

    if command -v eza &>/dev/null
        alias ls 'eza --icons=auto'
    end

    if command -v zoxide &>/dev/null
        zoxide init fish --cmd cd | source
    end

    if command -v carapace &>/dev/null
        carapace _carapace fish | source
    end

    if command -v fzf &>/dev/null
        fzf --fish | source
        set -gx FZF_DEFAULT_COMMAND 'fd --type f --hidden --exclude .git'
        set -gx FZF_DEFAULT_OPTS '--height 40% --layout reverse --border'
    end

    if command -v atuin &>/dev/null
        atuin init fish --disable-up-arrow | source
    end

    if command -v bat &>/dev/null
        abbr --add cat bat
    end
    if command -v nvim &>/dev/null
        abbr --add v nvim
    end

    alias clear "printf '\033[2J\033[3J\033[1;1H'"
    alias q 'entropy run'
    if test -f ~/.local/state/entropy-dots/theme/fastfetch-merged.jsonc
        alias fastfetch 'command fastfetch -c ~/.local/state/entropy-dots/theme/fastfetch-merged.jsonc'
    end
end

fish_add_path ~/.local/bin
fish_add_path ~/.opencode/bin
fish_add_path ~/Work/entropy-dots/scripts

set -gx EDITOR nvim
set -gx VISUAL nvim

function opencode
    test "$PWD" = "$HOME"; and cd ~/Work
    command opencode $argv
end

function agy
    test "$PWD" = "$HOME"; and cd ~/Work
    command agy $argv
end
