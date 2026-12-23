if status is-interactive
    # Commands to run in interactive sessions can go here
    if type -q zoxide
        zoxide init fish | source
    else
        echo "config.fish: 'zoxide' is not installed (needed for z/zi and the sesh import)" >&2
    end
    abbr -a ts 'sesh frecency import zoxide >/dev/null; sesh picker -t -c -z --icons'
end

# Settings for theme
set -g theme_use_abbreviated_branch_name no
set -g theme_date_format "+%H:%M"
set -g theme_display_git_branch yes

# Set environment variable
set -gx EDITOR nvim

thefuck --alias | source

eval "$(/opt/homebrew/bin/brew shellenv)"

set -gx DOTNET_ROOT /usr/local/share/dotnet
fish_add_path /usr/local/share/dotnet

export PATH="$HOME/.local/bin:$PATH"

# Hermes Agent command
fish_add_path "$HOME/.local/bin"
