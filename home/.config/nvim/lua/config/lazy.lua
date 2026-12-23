local lazypath = vim.fn.stdpath("data") .. "/lazy/lazy.nvim"
if not (vim.uv or vim.loop).fs_stat(lazypath) then
  local lazyrepo = "https://github.com/folke/lazy.nvim.git"
  local out = vim.fn.system({ "git", "clone", "--filter=blob:none", "--branch=stable", lazyrepo, lazypath })
  if vim.v.shell_error ~= 0 then
    vim.api.nvim_echo({
      { "Failed to clone lazy.nvim:\n", "ErrorMsg" },
      { out, "WarningMsg" },
      { "\nPress any key to exit..." },
    }, true, {})
    vim.fn.getchar()
    os.exit(1)
  end
end
vim.opt.rtp:prepend(lazypath)

require("lazy").setup({
  change_detection = { notify = false },
  git = {
    -- Fetch plugins over HTTPS. The explicit port keeps the global
    -- url.git@github.com:.insteadOf rewrite from switching them to SSH,
    -- where GitHub resets bursts of parallel connections.
    url_format = 'https://github.com:443/%s.git',
  },
  spec = {
    -- add LazyVim and import its plugins
    { "LazyVim/LazyVim", import = "lazyvim.plugins", opts = { colorscheme = "catppuccin" } },
    -- import/override with your plugins
    { import = "plugins" },
  },
  defaults = {
    -- By default, only LazyVim plugins will be lazy-loaded. Your custom plugins will load during startup.
    -- If you know what you're doing, you can set this to `true` to have all your custom plugins lazy-loaded by default.
    lazy = false,
    -- It's recommended to leave version=false for now, since a lot the plugin that support versioning,
    -- have outdated releases, which may break your Neovim install.
    version = false, -- always use the latest git commit
    -- version = "*", -- try installing the latest stable version for plugins that support semver
  },
  install = { colorscheme = { "tokyonight", "habamax" } },
  checker = {
    enabled = true, -- check for plugin updates periodically
    notify = false, -- notify on update
  }, -- automatically check for plugin updates
  performance = {
    rtp = {
      -- disable some rtp plugins
      disabled_plugins = {
        "gzip",
        -- "matchit",
        -- "matchparen",
        -- "netrwPlugin",
        "tarPlugin",
        "tohtml",
        "tutor",
        "zipPlugin",
      },
    },
  },
})

-- Repeated U presses share the current update-all run.
do
  local commands = require("lazy.view.commands").commands
  local update = commands.update
  local active

  commands.update = function(opts)
    if opts and opts.plugins then
      return update(opts)
    end
    if active and active:is_running() then
      if opts and opts.wait then
        active:wait()
      end
      return active
    end
    active = update(opts)
    return active
  end
end

-- Run Lazy tasks for the same plugin one at a time, so overlapping runs
-- (repeated update/sync presses, the update checker) never run git in the
-- same plugin directory at once.
do
  local Async = require("lazy.async")
  local Task = require("lazy.manage.task")
  local new_task = Task.new
  local busy = {} ---@type table<string, true>

  Task.new = function(plugin, name, run, opts)
    return new_task(plugin, name, function(task, task_opts)
      local key = plugin.dir or plugin.name
      while busy[key] do
        Async.sleep(50)
      end
      busy[key] = true
      local ok, err = pcall(run, task, task_opts)
      busy[key] = nil
      if not ok then
        error(err, 0)
      end
    end, opts)
  end
end
