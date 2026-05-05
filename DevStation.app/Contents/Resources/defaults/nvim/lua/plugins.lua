local lazypath = vim.fn.stdpath("data") .. "/lazy/lazy.nvim"

if not vim.loop.fs_stat(lazypath) then
  vim.fn.system({
    "git", "clone", "--filter=blob:none",
    "https://github.com/folke/lazy.nvim.git",
    "--branch=stable", lazypath,
  })
end

vim.opt.rtp:prepend(lazypath)

require("plugins.editor")
require("plugins.git")
require("plugins.lsp")
require("plugins.completion")
require("plugins.treesitter")
require("plugins.ui")
require("plugins.devops")
require("plugins.devstation")
