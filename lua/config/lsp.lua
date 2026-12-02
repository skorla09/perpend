-- Native LSP configuration (ADR-004).
--
-- Servers are installed on `$PATH`; Perpend does not use Mason. nvim-lspconfig
-- supplies the server definitions and Neovim's native API enables them.

-- Server names, the executable each one needs, and the hint shown when the
-- binary is missing.
local servers = {
  { name = "lua_ls", binary = "lua-language-server", hint = "See the README for installation options." },
  {
    name = "bashls",
    binary = "bash-language-server",
    hint = "Install with: npm install -g bash-language-server",
  },
  { name = "vtsls", binary = "vtsls", hint = "Install with: npm install -g @vtsls/language-server" },
  {
    name = "html",
    binary = "vscode-html-language-server",
    hint = "Install with: npm install -g vscode-langservers-extracted",
  },
  {
    name = "cssls",
    binary = "vscode-css-language-server",
    hint = "Install with: npm install -g vscode-langservers-extracted",
  },
  {
    name = "jsonls",
    binary = "vscode-json-language-server",
    hint = "Install with: npm install -g vscode-langservers-extracted",
  },
  { name = "vue_ls", binary = "vue-language-server", hint = "Install with: npm install -g @vue/language-server" },
  { name = "svelte", binary = "svelteserver", hint = "Install with: npm install -g svelte-language-server" },
  { name = "astro", binary = "astro-ls", hint = "Install with: npm install -g @astrojs/language-server" },
  {
    name = "mdx_analyzer",
    binary = "mdx-language-server",
    hint = "Install with: npm install -g @mdx-js/language-server",
  },
  { name = "marksman", binary = "marksman", hint = "See the README for installation options." },
}

-- The Vue language server delegates TypeScript work to another client through
-- `vtsls`. The plugin location is resolved lazily so startup does not pay for
-- a package lookup unless `vtsls` actually starts.
local global_vue_plugin ---@type string|false|nil

local function global_vue_plugin_path()
  if global_vue_plugin ~= nil then
    return global_vue_plugin or nil
  end

  global_vue_plugin = false
  if vim.fn.executable("vue-language-server") == 1 and vim.fn.executable("npm") == 1 then
    local npm_root = vim.fn.systemlist({ "npm", "root", "-g" })
    if vim.v.shell_error == 0 and npm_root[1] then
      local path = vim.fs.joinpath(npm_root[1], "@vue", "language-server")
      if vim.uv.fs_stat(path) then
        global_vue_plugin = path
      end
    end
  end

  return global_vue_plugin or nil
end

local function vue_plugin_path(root_dir)
  -- `before_init` normally receives the resolved root, but a direct
  -- `vim.lsp.start()` can still carry the `root_dir` function.
  if type(root_dir) == "string" and root_dir ~= "" then
    local path = vim.fs.joinpath(root_dir, "node_modules", "@vue", "language-server")
    if vim.uv.fs_stat(path) then
      return path
    end
  end

  return global_vue_plugin_path()
end

-- `lsp/<name>.lua` files merge before plugin runtime files, so a plugin config
-- wins overlapping keys. `vim.lsp.config()` has the highest precedence and is
-- the supported way to extend nvim-lspconfig's defaults (N-024).
vim.lsp.config("vtsls", {
  -- nvim-lspconfig omits `vue`; vue_ls forwards TypeScript requests to vtsls.
  filetypes = { "javascript", "javascriptreact", "typescript", "typescriptreact", "vue" },
  -- Keep the table present so `before_init` mutates the same reference the
  -- client stores as `client.settings`.
  settings = {},
  before_init = function(_, config)
    local location = vue_plugin_path(config.root_dir)
    if not location then
      return
    end

    config.settings.vtsls = config.settings.vtsls or {}
    config.settings.vtsls.tsserver = config.settings.vtsls.tsserver or {}
    config.settings.vtsls.tsserver.globalPlugins = {
      {
        name = "@vue/typescript-plugin",
        location = location,
        languages = { "vue" },
        configNamespace = "typescript",
      },
    }
  end,
})

-- MDX buffers use the `markdown.mdx` filetype (see config/autocmds.lua and the
-- conform formatter map). The built-in config only lists `mdx`, which is not a
-- Neovim filetype: keeping it produced an `Unknown filetype` warning in
-- `:checkhealth vim.lsp` without ever matching a buffer.
vim.lsp.config("mdx_analyzer", {
  filetypes = { "markdown.mdx" },
})

-- The built-in `html` and `cssls` configs stop at `html` and
-- `css`/`scss`/`less`. `xhtml` and `sass` are real Neovim filetypes, so without
-- these lists the servers never attach and the missing-binary hint never fires
-- for those buffers.
vim.lsp.config("html", {
  filetypes = { "html", "xhtml" },
})

vim.lsp.config("cssls", {
  filetypes = { "css", "scss", "less", "sass" },
})

-- The built-in `marksman` config also claims `markdown.mdx`, which
-- `mdx_analyzer` already owns. Keep one server per buffer: marksman for
-- Markdown, mdx_analyzer for MDX.
vim.lsp.config("marksman", {
  filetypes = { "markdown" },
})

-- nvim-lint owns shellcheck for `sh` and `zsh`. Disable bashls's built-in
-- shellcheck integration so the same diagnostic is not published twice.
vim.lsp.config("bashls", {
  settings = {
    bashIde = {
      shellcheckPath = "",
    },
  },
})

for _, server in ipairs(servers) do
  pcall(vim.lsp.enable, server.name)
end

-- Neovim reports a generic spawn error but not which package provides the
-- missing binary. Add an actionable hint once per server, when the first
-- matching buffer is opened, after checking the project-local
-- `node_modules/.bin` fallback that several nvim-lspconfig servers use.
local notified_servers = {}
local hint_timers = {}

-- A one-time toast is easy to miss, so mirror the hint in the statusline for
-- the same duration and then clear it. Each server gets its own timer so a
-- later hint is not cleared by an earlier one.
local function show_statusline_hint(bufnr, server)
  local hints = vim.b[bufnr].perpend_lsp_hint
  if type(hints) ~= "table" then
    hints = {}
  end
  hints[server.name] = server.binary
  vim.b[bufnr].perpend_lsp_hint = hints
  pcall(vim.cmd.redrawstatus)

  local timer_key = ("%d:%s"):format(bufnr, server.name)
  if hint_timers[timer_key] then
    return
  end

  hint_timers[timer_key] = true
  vim.defer_fn(function()
    hint_timers[timer_key] = nil
    if not vim.api.nvim_buf_is_valid(bufnr) then
      return
    end

    local current = vim.b[bufnr].perpend_lsp_hint
    if type(current) ~= "table" then
      return
    end

    current[server.name] = nil
    if next(current) == nil then
      vim.b[bufnr].perpend_lsp_hint = nil
    else
      vim.b[bufnr].perpend_lsp_hint = current
    end
    pcall(vim.cmd.redrawstatus)
  end, 10000)
end

local function binary_available(binary, bufnr, allow_local)
  if vim.fn.executable(binary) == 1 then
    return true
  end

  -- Only function-based `cmd` configs (svelte, astro, html, cssls) resolve
  -- `<root>/node_modules/.bin`; table-based ones need the binary on `$PATH`.
  if not allow_local then
    return false
  end

  local name = vim.api.nvim_buf_get_name(bufnr)
  if name == "" then
    return false
  end

  local root = vim.fs.root(name, { "package.json", ".git" })
  if not root then
    return false
  end

  return vim.fn.executable(vim.fs.joinpath(root, "node_modules", ".bin", binary)) == 1
end

local function notify_if_missing(server, filetype, bufnr)
  if notified_servers[server.name] then
    return
  end

  -- A broken config should not break every FileType event.
  local ok, config = pcall(function()
    return vim.lsp.config[server.name]
  end)
  if not ok or not config or not config.filetypes then
    return
  end

  local allow_local = type(config.cmd) == "function"
  if not vim.list_contains(config.filetypes, filetype) or binary_available(server.binary, bufnr, allow_local) then
    return
  end

  notified_servers[server.name] = true
  show_statusline_hint(bufnr, server)
  vim.notify(
    ("Perpend: %s is not installed, so the %s server will not start. %s"):format(
      server.binary,
      server.name,
      server.hint
    ),
    vim.log.levels.WARN,
    { title = "Perpend LSP", timeout = 10000 }
  )
end

local group = vim.api.nvim_create_augroup("PerpendLspHints", { clear = true })

vim.api.nvim_create_autocmd("FileType", {
  group = group,
  callback = function(ev)
    local filetype = vim.bo[ev.buf].filetype

    for _, server in ipairs(servers) do
      notify_if_missing(server, filetype, ev.buf)
    end
  end,
})
