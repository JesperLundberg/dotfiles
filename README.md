# dotfiles

Personal configuration, managed with [GNU Stow](https://www.gnu.org/software/stow/).
Each top-level directory is a stow package that mirrors the layout of `$HOME`
(for example `fish/.config/fish/config.fish` ends up at
`~/.config/fish/config.fish`).

The repo is expected to live at `~/dotfiles`.

## Install

    cd ~/dotfiles
    stow fish tmux nvim kitty    # pick the packages you want

Stow creates symlinks, so editing a file in either place edits the repo.
Packages: `agents`, `codecompanion`, `fish`, `goose`, `hermes`, `i3`, `ideavim`,
`kitty`, `nvim`, `ranger`, `tmux`.

Branches: `main` is the full setup, `tinyConfig` is a lean variant.

## Tools the configs expect

Nothing installs these for you; the configs print what is missing instead.

| Tool   | Used by           | Why                                              |
| ------ | ----------------- | ------------------------------------------------ |
| fish   | `fish`            | Shell                                            |
| tmux   | `tmux`            | Terminal multiplexer                             |
| sesh   | `tmux`, `fish`    | Session picker (needs sesh 2.x, see below)       |
| zoxide | `fish`, sesh      | `z`/`zi` directory jumping, source for sesh      |
| stow   | this repo         | Linking the packages                             |

Package names differ per OS (brew, apt, pacman, AUR), so look them up for your
platform.

If a tool is missing:

- tmux `prefix + f` / `F` / `L` show "missing tool(s): ..." in the status line.
- fish prints `config.fish: 'zoxide' is not installed ...` at shell start.
- `ts` fails with fish's own "Unknown command: sesh".

## tmux + sesh

Prefix is `Ctrl-a`.

| Key / command    | Action                                                     |
| ---------------- | ---------------------------------------------------------- |
| `prefix + f`     | Session picker: running, configured and zoxide directories |
| `prefix + F`     | Same, and kill the session you switched away from          |
| `prefix + L`     | Jump to the last session                                   |
| `prefix + s`     | tmux session tree: `t` tags, `X` kills tagged, `x` kills one |
| `ts` (fish)      | Open the picker from the shell                             |

sesh 2.x keeps its own frecency store and no longer reads zoxide directly, so
`-z` only lists directories that were opened through sesh. The picker binds
and `ts` therefore run `sesh frecency import zoxide` first, which copies
zoxide's directories into sesh (idempotent, about 25 ms). Directories you
`cd` into outside sesh reach the picker through zoxide and that import.
