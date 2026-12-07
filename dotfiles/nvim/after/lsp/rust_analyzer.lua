-- ┌───────────────────────────┐
-- │ rust-analyzer LSP config  │
-- └───────────────────────────┘
--
-- This file contains configuration of 'rust-analyzer' language server.
-- Source: https://github.com/rust-lang/rust-analyzer
--
-- It is used by `:h vim.lsp.enable()` and `:h vim.lsp.config()`.
-- See `:h vim.lsp.Config` and `:h vim.lsp.ClientConfig` for all available fields.
-- See https://rust-analyzer.github.io/book/configuration.html for all settings.
--
-- NOTE: this config does not install 'rust-analyzer'. Its executable should be
-- available in `$PATH` (for example, installed via rustup or a Nix package).
-- Values here are merged on top of the defaults from 'nvim-lspconfig' (which
-- already handles starting 'cargo', finding the Cargo workspace root, etc.).
return {
  on_attach = function(client, buf_id)
    -- Show inlay hints (inferred types, parameter names, ...) for Rust buffers.
    -- Toggle with `:lua vim.lsp.inlay_hint.enable(not vim.lsp.inlay_hint.is_enabled({ bufnr = 0 }))`
    if client.server_capabilities.inlayHintProvider then
      vim.lsp.inlay_hint.enable(true, { bufnr = buf_id })
    end
  end,
  settings = {
    ['rust-analyzer'] = {
      -- Use all features of the current package(s) when analyzing
      cargo = { allFeatures = true },

      -- Expand declarative and proc macros (slower on big projects, but gives
      -- more correct diagnostics and go-to-definition)
      procMacro = { enable = true },

      -- Don't fetch dependencies on every change of 'Cargo.toml'
      checkOnSave = true,
      check = {
        -- Use `cargo clippy` for diagnostics instead of `cargo check`.
        -- Requires `clippy` to be installed (e.g. via rustup); uncomment then.
        -- command = 'clippy',
        -- extraArgs = { '--all-targets', '--all-features' },
      },

      inlayHints = {
        -- Show whether a binding pattern is `ref`, `ref mut`, or `mut`
        bindingModeHints = { enable = false },
        -- Show return type of closures
        closureReturnTypeHints = { enable = 'with_block' },
        -- Show elided lifetimes, but not the trivial ones
        lifetimeElisionHints = { enable = 'skip_trivial' },
      },

      -- Make `import` completion more useful by merging groups and preferring
      -- imports from the same crate/module
      imports = { granularity = { group = 'module', enforce = true } },
    },
  },
}
