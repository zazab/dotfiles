local load = function(mod)
  package.loaded[mod] = nil
  require(mod)
end

load('user.settings')
load('user.keymaps')
require('user.plugins')

vim.opt.background = 'light'
pcall(vim.cmd.colorscheme, 'iceberg')
