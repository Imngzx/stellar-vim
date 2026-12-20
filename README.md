<div align="center">

# 🌠 Stellar:Vim

Speed and modern Neovim `0.13 nightly` configuration.

[![Neovim](https://img.shields.io/badge/Neovim-0.14_nightly-57A143?style=for-the-badge&logo=neovim&logoColor=white)](https://neovim.io/)
[![Lua](https://img.shields.io/badge/Lua-LuaJIT-2C2D72?style=for-the-badge&logo=lua&logoColor=white)](https://www.lua.org/)
[![resonance.nvim](https://img.shields.io/badge/Plugin_Manager-resonance.nvim-CBA6F7?style=for-the-badge&logo=neovim&logoColor=1E1E2E)](https://github.com/Imngzx/resonance.nvim)
[![Dotfiles](https://img.shields.io/badge/Dotfiles-dian.files-89B4FA?style=for-the-badge&logo=arch-linux&logoColor=1E1E2E)](https://github.com/Imngzx/dian.files)
[![License](https://img.shields.io/badge/License-Apache_2.0-F38BA8?style=for-the-badge&logo=apache&logoColor=1E1E2E)](LICENSE)

![Preview image](https://github.com/user-attachments/assets/9a469134-1fb6-4be4-b310-510057dea321)

</div>

---

> [!NOTE]
> This is a fork of the original [author's](https://github.com/cworld1/nvim-config) config. His config is the backbone of mine — please check out his repo too!

> [!WARNING]
> This configuration **only** runs on **Neovim 0.13 nightly**. AI was also involved during development.

## About

This repository hosts my daily-driver [Neovim](https://neovim.io/) configuration — can't live without it :(

Use this on **Linux** for the best experience ฅ₍^•⩊ •マⳊ

<https://github.com/user-attachments/assets/47e870a8-48a5-4d85-a613-c9dcf9103ba2>

| ![Preview image](https://github.com/user-attachments/assets/d320b9b2-b3d1-479d-a092-96c5b6d3fa59) | ![Preview image](https://github.com/user-attachments/assets/dcd7d37b-3443-4fd0-9a0e-8512d927f1e5) |
| --- | --- |
| ![Preview image](https://github.com/user-attachments/assets/75fd8e84-747e-4c48-93d1-0154aa0b94a7) | ![Preview image](https://github.com/user-attachments/assets/6c84841c-fb4f-4a1d-a34d-85528bec0cb5) |
| ![Discord Presence](https://github.com/user-attachments/assets/2f496144-e675-4558-8bd6-bbc80e9e025f) | ![Preview image](https://github.com/user-attachments/assets/e4825e61-861c-4641-a3d9-b1a3d1074ab9) |

---

## Quick Info

| Setting | Value |
| --- | --- |
| **Neovim Version** | `0.13 nightly` |
| **Plugin Manager** | [`resonance.nvim`](https://github.com/Imngzx/resonance.nvim) (a `vim.pack` wrapper) |
| **LSP** | `nvim-lspconfig` + unified registry |
| **Leader Key** | `Space` |
| **Default Lua LSP** | `lua_ls` |

---

## Features

### Highlights

- **Speed.** Less than **30ms** startup time (**tested on i7-7700HQ**).
- **Simple.** LSP configuration design is very human.
- **Modern.** **Only** targets `nightly 0.13`.
- **Modular.** Cleanly structured and easy to maintain.
- **Unstable.** _Stable configurations_ will **RUIN** the dev experience.
- **Powerful.** Full coding workflow with CJK support.
- **Beautiful.** Real effort put into its UI.
- **Minimalist.** Fewer plugins, more features.
- **Intelligent.** Code completion knows what to suggest next.
- **Performance.** Heavy optimizations throughout.

### Unified LSP Configuration

![Preview image](https://github.com/user-attachments/assets/ee38211b-9b58-4b4d-890f-ea82bc7f783f)

LSP installation and configuration are declarative and unified:

- `lua/lsp/servers.lua` — single registry for LSP servers, formatters, linters, and Mason tools.
- `lua/lsp/servers/*.lua` — per-server overrides; without one, it falls back to [nvim-lspconfig](https://github.com/neovim/nvim-lspconfig) defaults.
- `lua/lsp/init.lua` — the **BOSS** behind this LSP system.

### Featured Plugin: `jisho.nvim`

![Preview image](https://github.com/user-attachments/assets/12148776-0d18-4a3f-b893-427aaca43333)

[jisho.nvim](https://github.com/Imngzx/jisho.nvim) (triggered with `<leader>tj`) brings [Jisho's API](https://jisho.org) directly into Neovim so you can look up Japanese or English words without leaving your editor.

### Power Mode Detection & Dual Picker

![Preview image](https://github.com/user-attachments/assets/1283e31e-6dc3-47c2-99ae-7a0781bc117c)

| ![Preview image](https://github.com/user-attachments/assets/23a32d87-acce-4918-a23a-933225b84843) | ![Preview image](https://github.com/user-attachments/assets/a7221cce-8d9f-43b0-8cbf-411e3689b8ed) |
| --- | --- |

**Why does this exist?** On power-saver mode, `snacks.picker` often dropped frames on my laptop, while `fzf-lua` stayed smooth. Stellar:Vim automatically detects power state and switches to `fzf-lua` on battery / power-saver mode.

---

## Extras

### Features Made Pluginless

- [x] [incline.nvim](https://github.com/b0o/incline.nvim)
- [x] [vim-suda](https://github.com/lambdalisue/vim-suda)
- [x] [todo-comments.nvim](https://github.com/folke/todo-comments.nvim) (`<Leader>st`)
- [x] [fidget.nvim](https://github.com/j-hui/fidget.nvim)
- [x] [mini.surround](https://github.com/nvim-mini/mini.surround)
- [x] [mini.pairs](https://github.com/nvim-mini/mini.pairs)
- [x] [aerial.nvim](https://github.com/stevearc/aerial.nvim) (`<Leader>co`)
- [x] [trouble.nvim](https://github.com/folke/trouble.nvim) (`<Leader>cD`)
- [x] [yazi.nvim](https://github.com/mikavilpas/yazi.nvim) (`<Leader>fy`)
- [x] [git-blame.nvim](https://github.com/f-person/git-blame.nvim) (`<Leader>ub`)
- [x] [persistence.nvim](https://github.com/folke/persistence.nvim)

### Consolidated into `heirline.nvim`

- [x] [bufferline.nvim](https://github.com/akinsho/bufferline.nvim)
- [x] [lualine.nvim](https://github.com/nvim-lualine/lualine.nvim)
- [x] [dropbar.nvim](https://github.com/Bekaboo/dropbar.nvim)

### Self-Made & Modded Plugins

- **Self-made:**
  - [x] [**resonance.nvim**](https://github.com/Imngzx/resonance.nvim)
  - [x] [jisho.nvim](https://github.com/Imngzx/jisho.nvim)
  - [x] [ascetic.nvim](https://github.com/Imngzx/ascetic.nvim)
  - [x] [futa-ri.nvim](https://github.com/Imngzx/futa-ri.nvim)
- **Self-modded:**
  - [x] [showkeys](https://github.com/Imngzx/showkeys)

---

## Startup Profiling

> [!TIP]
> Measure launch speed with any of the following methods:

```sh
# Built-in startuptime log
nvim --startuptime nvim_speed.log +q && nvim nvim_speed.log

# Using vim-startuptime
go install github.com/rhysd/vim-startuptime@latest
vim-startuptime -vimpath nvim -warmup 3 -count 200

# Or with a separate NVIM_APPNAME
NVIM_APPNAME=stellar-vim vim-startuptime -vimpath nvim -warmup 3 -count 200

# Built-in Snacks profiler (Linux / macOS)
PROF=1 nvim
```

```powershell
# Built-in Snacks profiler (Windows PowerShell)
$env:PROF="1"; nvim
```

```cmd
:: Built-in Snacks profiler (Windows cmd)
set PROF=1 && nvim
```

---

## Installation

### Prerequisites

#### Core

- [Neovim 0.13 nightly (latest commit)](https://github.com/neovim/neovim/releases/nightly) (can be installed via `bob`)
- `git`
- `gcc` & `make` — for treesitter parsers and native plugin builds (e.g., `flash-any.nvim`)
- `tree-sitter-cli` — for `nvim-treesitter` parser compilation
- `ripgrep` & `fd` — for pickers and zettel search
- `curl`, `unzip`, `tar`, `gzip` — used by Mason to install LSP servers and tools
- `node` + `npm` — for Mason's JS-based servers and `telegram.nvim`

#### Platform & Optional Tools

| Tool | Platform | Purpose |
| --- | --- | --- |
| `wl-clipboard` | Linux (Wayland) | System clipboard |
| `inotify-tools` | Linux | File watching |
| `fcitx5` | Linux | Input method switching (`imselect.nvim`) |
| `im-select` | WSL / Windows | Input method switching (`imselect.nvim`) |
| `python` | All | Python LSP, `venv-selector`, and `scripts.py` |
| `yarn` | All | `markdown-preview2.nvim` browser preview |
| `yazi`, `lazygit` | All | File manager (`<leader>fy`) and Git TUI |
| `pandoc` | All | Paste rich text as Markdown (`<leader>cp`) |
| `gpg` | All | Neogit signed commit verification |
| `kitty` or `ghostty` | Linux / macOS | Image support and `telegram.nvim` |
| `tdlib` | Linux / macOS | [ChuYanLon/telegram.nvim](https://github.com/ChuYanLon/telegram.nvim) |
| `tectonic` | Linux / macOS | LaTeX rendering |
| `clangd` | All | C/C++ LSP (auto-installed via Mason if missing) |
| `vim-startuptime` | All | Startup benchmarking |

<details>
<summary><strong>How to install <code>tdlib</code> (Linux)</strong></summary>

```sh
cd /tmp
git clone https://github.com/tdlib/td.git
cd td
mkdir build && cd build
cmake -DCMAKE_BUILD_TYPE=Release \
      -DCMAKE_INSTALL_PREFIX="$HOME/.local" \
      -DCMAKE_CXX_FLAGS="-O2 -g0" \
      ..
cmake --build . --target install -j"$(nproc)"
```

</details>

<details>
<summary><strong>How to install <code>im-select</code> (Windows / WSL)</strong></summary>

Open PowerShell and install Scoop first:

```powershell
# Normal user
Set-ExecutionPolicy -ExecutionPolicy RemoteSigned -Scope CurrentUser
Invoke-RestMethod -Uri https://get.scoop.sh | Invoke-Expression

# Or as Administrator
irm get.scoop.sh -outfile 'install.ps1'
.\install.ps1 -RunAsAdmin
```

Restart your terminal, then install `im-select`:

```powershell
scoop install git
scoop bucket add im-select https://github.com/daipeihust/im-select
scoop update
scoop install im-select
```

</details>


### Install the Config

**Linux / macOS:**

```sh
git clone https://github.com/Imngzx/stellar-vim.git "${XDG_CONFIG_HOME:-$HOME/.config}/nvim"
nvim
```

**Windows (PowerShell):**

```powershell
git clone https://github.com/Imngzx/stellar-vim.git "${env:LOCALAPPDATA}\nvim"
nvim
```

After launching Neovim, press `<Leader>pm` to open Mason and automatically install all configured LSP servers, formatters, and linters. (Running `:Mason` directly opens the panel without triggering auto-install.)

Then have fun!

---

## Adding Plugins

Plugins are **auto-imported** (similar to `lazy.nvim`'s `import`). Drop a file into `lua/plugins/` that **returns** its spec, restart Neovim, and `resonance.nvim` installs and lazy-loads it.

```lua
-- lua/plugins/jisho.lua
return {
  'https://github.com/Imngzx/jisho.nvim',            -- full URL, not 'author/plugin'
  dependencies = { 'https://github.com/atusy/budoux.lua' },
  cmd = { 'Jisho' },                                 -- lazy trigger: event / cmd / keys / ft
  config = function()
    require('jisho').setup({ layout = 'spacious' })
  end,
}
```

A file can also return a list of specs `return { { ... }, { ... } }` (see `lua/plugins/ui.lua`).

| Directory | Loaded | Use For |
| --- | --- | --- |
| `lua/plugins/` | After startup (`VeryLazy`) | Almost everything |
| `lua/plugins/core/` | At startup, highest `priority` first | Theme and core UI only |

- **Disable a plugin:** add `cond = false` (or a predicate such as `cond = require('libs.power').is_ac`) instead of deleting the file.
- **Large configs:** use a folder with an `init.lua` returning the spec (e.g., `lua/plugins/heirline/`); sibling files are helpers and won't be auto-imported.
- **Remove a plugin:** delete its spec file, then run `:Resonance` (`<leader>pL`) to inspect what's still installed.
- **More details:** [`note/knowledge/resonance.md`](note/knowledge/resonance.md).

---

## Managing the Config

This repo includes an experimental helper script (`scripts.py`):

```sh
# Use at your own risk — issues and PRs are welcome!
python3 scripts.py update                     # git pull --rebase --autostash
python3 scripts.py clean --force              # Remove plugins (site/pack) & resonance state
python3 scripts.py both --force               # Update + clean
python3 scripts.py uninstall --force --force  # FULL UNINSTALL (double --force for safety)
```

---

## Project Structure

> [!NOTE]
> Run `tree` in your terminal to inspect the full file tree.

- `init.lua` — entry point
- `lua/config/` — core options, keymaps, autocmds, and `resonance.lua`
- `lua/custom/` — custom tools & features (where the gems happen)
- `lua/libs/` — shared helper libraries
- `lua/lsp/servers.lua` & `lua/lsp/servers/*.lua` — unified LSP registry and per-language overrides
- `lua/plugins/` — plugin specs, one per file, auto-imported after startup
- `lua/plugins/core/` — theme & core UI specs, imported at startup
- `lua/plugins/<plugin_name>/` — multi-file plugin configs (entry point: `init.lua`)

---

## Contributions

Since I'm still learning, there are bound to be mistakes in this config and its notes. Feel free to point them out or open an issue / PR to help improve it!

## License

This project is licensed under the [Apache 2.0 License](LICENSE).
