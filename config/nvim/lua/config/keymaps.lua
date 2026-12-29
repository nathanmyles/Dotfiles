-- Keymaps are automatically loaded on the VeryLazy event
-- Default keymaps that are always set: https://github.com/LazyVim/LazyVim/blob/main/lua/lazyvim/config/keymaps.lua
-- Add any additional keymaps here

-- Disable wrap for horizontal scrolling
vim.opt.wrap = false
vim.opt.sidescrolloff = 5

-- Map horizontal mouse wheel ticks to slide view left/right
vim.keymap.set({ "", "i" }, "<ScrollWheelLeft>", "5zh", { desc = "Scroll horizontally left" })
vim.keymap.set({ "", "i" }, "<ScrollWheelRight>", "5zl", { desc = "Scroll horizontally right" })

