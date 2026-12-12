# git.vim

Minimal inline git diff toggle for Vim 9 — shows added and deleted lines directly in the current buffer, no splits and no dependencies.

That's it — use it if you like it.

## Features

- Highlights added lines with `DiffAdd` + a `+` sign.
- Displays deleted lines inline above their position using Vim 9 virtual text (`DiffDelete`).
- Automatically compares the working tree against `HEAD`; if clean, falls back to `HEAD~..HEAD` (last commit).
- Optional commit arguments: `:GitDiffToggle HEAD~2` or `:GitDiffToggle <from> <to>`.

## Requirements

- Vim 9+ (`+textprop` for inline deleted lines) and `git`.

## Installation

### [vim-plug](https://github.com/junegunn/vim-plug)

```vim
Plug 'MiaSchionato/git.vim'
```

### Vim native packages (Vim 8+)

```sh
git clone https://github.com/MiaSchionato/git.vim.git ~/.vim/pack/plugins/start/git.vim
```

## Usage

Press `<leader>gd` (or run `:GitDiffToggle`) to toggle the inline diff on/off.
Set `let g:git_diff_no_mappings = 1` if you want to bind `:GitDiffToggle` yourself.
