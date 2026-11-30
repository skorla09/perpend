local function lsp_hint()
    local winid = tonumber(vim.g.statusline_winid) or vim.api.nvim_get_current_win()
    local ok, bufnr = pcall(vim.api.nvim_win_get_buf, winid)
    if not ok then
        return ""
    end

    local hints = vim.b[bufnr].perpend_lsp_hint
    if type(hints) ~= "table" then
        return ""
    end

    local binaries = {}
    for _, binary in pairs(hints) do
        binaries[#binaries + 1] = binary
    end
    table.sort(binaries)
    return "LSP: install " .. table.concat(binaries, ", ")
end

return {
    options = {
        theme = "auto",
        section_separators = { left = "", right = "" },
        component_separators = { left = "", right = "" },
        disabled_filetypes = {
            statusline = {},
            winbar = {},
        },
        ignore_focus = {},
        always_divide_middle = true,
        globalstatus = false,
    },
    sections = {
        lualine_a = { "mode" },
        lualine_b = { "branch", "diff", "diagnostics" },
        lualine_c = { "filename" },
        lualine_x = {
            { lsp_hint, color = "WarningMsg", cond = function() return lsp_hint() ~= "" end },
            "encoding",
            "fileformat",
            "filetype",
        },
        lualine_y = { "progress" },
        lualine_z = { "location" },
    },
    inactive_sections = {
        lualine_a = {},
        lualine_b = {},
        lualine_c = { "filename" },
        lualine_x = { "location" },
        lualine_y = {},
        lualine_z = {},
    },
    tabline = {},
    winbar = {},
    inactive_winbar = {},
    extensions = {},
}
