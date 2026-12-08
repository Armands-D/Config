-- keybinds

-- # Telescope
local builtin = require('telescope.builtin')
vim.keymap.set('n', '<leader>ff', builtin.find_files, { desc = 'Telescope find files' })
vim.keymap.set('n', '<leader>fg', builtin.live_grep, { desc = 'Telescope live grep' })
vim.keymap.set('n', '<leader>/', builtin.current_buffer_fuzzy_find, { desc = 'Telescope fuzzy find in buffer' })

vim.keymap.set('n', '<leader>fs', builtin.treesitter, { desc = 'Telescope treesitter functions' }) -- find symbol
-- markdown: find heading instead (needs marksman)
vim.api.nvim_create_autocmd('FileType', {
  pattern = 'markdown',
  callback = function(args)
    vim.keymap.set('n', '<leader>fs', builtin.lsp_document_symbols,
      { buffer = args.buf, desc = 'Telescope markdown headings' })
  end,
})
vim.keymap.set("n", "<leader>u", vim.cmd.UndotreeToggle)

-- nvim-telescope/telescope-file-browser.nvim
-- vim.keymap.set("n", "<space>ef", ":Telescope file_browser<CR>")
vim.keymap.set("n", "<space>ef", ":Oil --float .<CR>")

vim.keymap.set({ 'n', 'x' }, '<leader>r', function()
  require('grug-far').open({ prefills = { search = vim.fn.expand("<cword>") }, transient=true })
end, { desc = 'grug-far: Search Replace' })

-- # TreeSitter
vim.api.nvim_create_autocmd('FileType', {
  pattern = { '<filetype>' },
  callback = function() vim.treesitter.start() end,
})

-- # Arhcive

-- # Harpoon
-- local harpoon_ui = require('harpoon.ui')
-- local harpoon_mark = require('harpoon.mark')
-- vim.keymap.set('n', '<leader>b', harpoon_ui.toggle_quick_menu)
-- vim.keymap.set('n', '<leader>m', harpoon_mark.add_file)
-- vim.keymap.set('n', '<leader>M', harpoon_mark.rm_file)

-- # Ranger
--vim.api.nvim_set_keymap("n", "<leader>ef", "", {
--  noremap = true,
--  callback = function()
--    require("ranger-nvim").open(true)
--  end,
--})

vim.keymap.set("n", "<C-h>", "<C-w>h")
vim.keymap.set("n", "<C-j>", "<C-w>j")
vim.keymap.set("n", "<C-k>", "<C-w>k")
vim.keymap.set("n", "<C-l>", "<C-w>l")
vim.keymap.set('n', '<leader>z', '<cmd>ZenMode<cr>', { silent = true, noremap = true })
