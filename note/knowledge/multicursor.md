# multicursor.lua — Built-in Multicursor (Neovim 0.13+) Wrapper

> **Purpose**: Minimal alphabet-zone `<leader>j` keymaps for the Neovim 0.13 built-in multicursor commands that conflict with this config (`<C-l>`) or leave the keyboard alphabet zone (`q=`, `g<C-a>`, `]C`/`[C`).
> **Location**: `lua/custom/multicursor.lua`
> **Loaded by**: `config/resonance.lua` → `safe_setup('custom.multicursor')` (inside the `User VeryLazy` block)
> **Dependency**: Neovim 0.13+ (`vim._core.mcursor`, no external plugins)

---

## Public API

| Function | Description |
|----------|-------------|
| `M.setup()` | Registers `<leader>j` keymaps (`vim._core.mcursor` and namespace are initialized lazily on first use) |

Everything else is module-local. Notifications use title `Stellar:Multicursor`.

---

## Key Mappings

### Built-ins (kept untouched)

| Mode | Key | Action |
|------|-----|--------|
| `n` | `Q` | Toggle cursor at current position (`1Q` add, `2Q` remove) |
| `x` | `Q` | Place a cursor on each line of the visual selection |
| `n`, `x` | `zq{motion}` | Cursors at repeated `{motion}` (`zq*`, `zqgn`, `zqw`, `vipQ`, `vipzq*`, …) |
| `n` | `gQ` | Restore previous session's cursors |
| `n` | `]C` / `[C` | Built-in cursor jumps (also work as motions on last session when inactive) |

### Wrapper mappings (`<leader>j`)

| Mode | Key | Action |
|------|-----|--------|
| `n` | `<leader>jc` | Clear all cursors (clears `nvim.multicursor` namespace, preserving `gQ` restore snapshot; needed because `<C-l>` is mapped to `<C-w>l`) |
| `n` | `<leader>jf` | Toggle follow mode (`q=`) and notify the buffer-local `'follow'` state (`1<leader>jf` forces ON, `2<leader>jf` forces OFF) |
| `n` | `<leader>ji` | Insert ascending numbers at cursors: `1, 2, 3…` (`[count]` sets starting number) |
| `n` | `<leader>jI` | Insert zero-padded numbers: `001, 002…` (`[count]` sets starting number) |
| `n` | `<leader>jj` / `<leader>jk` | Jump to next / previous cursor (`[count]` supported) |
| `n` | `<leader>jJ` / `<leader>jK` | Jump to next / previous cursor, then `2Q` to remove it |

Jump, number, and clear mappings do nothing (or notify) when no multicursor session is active.

---

## Notes

- `vim._core.mcursor` is an internal module and may change.
- Built-in reference: `:help zq`, `:help Q`, `:help gQ`, `:help q=`, `:help ]C`, `:help 'follow'`.
