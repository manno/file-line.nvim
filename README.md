# File-line

Neovim plugin for opening `file:line` targets directly.

When Neovim receives a filename like `path/to/file:42`, it normally treats the whole string as
the filename. This plugin rewrites that transient buffer into the real file and jumps to the
requested line.

Examples:

```sh
nvim README.md:10
nvim lua/file_line/init.lua:42
```

## What it does

- Supports `file:line`
- Tolerates extra trailing `:...` text but ignores it
- Preserves normal files unchanged
- Avoids touching directories or empty buffer names
- Updates the argument list so multi-file startup behaves sensibly

This is now a Neovim-only, pure Lua implementation.

## Installation

Install it with your plugin manager of choice. For example, with `lazy.nvim`:

```lua
{
  "manno/file-line",
}
```

Or place this repository on your `runtimepath`.

## Notes

- Column handling is intentionally not implemented.
- The plugin is loaded automatically from `plugin/file_line.lua`.
