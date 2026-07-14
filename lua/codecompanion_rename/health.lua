local M = {}

function M.check()
  vim.health.start("codecompanion-rename")

  -- 1. Host plugin available
  local cc_ok = pcall(require, "codecompanion")
  if not cc_ok then
    vim.health.error(
      "codecompanion.nvim is not installed",
      "Add olimorris/codecompanion.nvim as a dependency"
    )
    return
  end
  vim.health.ok("codecompanion.nvim is installed")

  -- 2. Extension was initialized (setup() was called)
  local config_ok, config = pcall(require, "codecompanion.config")
  if config_ok then
    local slash_commands = config.interactions
      and config.interactions.chat
      and config.interactions.chat.slash_commands
    if slash_commands and slash_commands["rename"] then
      vim.health.ok("/rename slash command is registered")
    else
      vim.health.warn(
        "/rename slash command is not registered",
        "Call setup() via the codecompanion extensions config"
      )
    end
  end

  -- 3. Data directory writable
  local st = require("codecompanion_rename.session_titles")
  local cfg = st.get_config()
  local data_dir = vim.fn.fnamemodify(cfg.data_path, ":h")

  if vim.fn.isdirectory(data_dir) == 1 then
    if vim.fn.filewritable(data_dir) == 2 then
      vim.health.ok("Data directory is writable: " .. data_dir)
    else
      vim.health.error(
        "Data directory is not writable: " .. data_dir,
        "Check filesystem permissions"
      )
    end
  else
    -- Directory doesn't exist yet; Neovim will create it on first write
    vim.health.ok("Data directory does not exist yet (will be created on first use): " .. data_dir)
  end

  -- 4. Data file valid JSON (if it exists)
  local file = io.open(cfg.data_path, "r")
  if file then
    local content = file:read("*a")
    file:close()
    local decode_ok, decoded = pcall(vim.json.decode, content)
    if decode_ok and type(decoded) == "table" then
      vim.health.ok("Data file is valid JSON: " .. cfg.data_path)
    else
      vim.health.error(
        "Data file contains invalid JSON: " .. cfg.data_path,
        "Delete or fix the file to restore normal operation"
      )
    end
  else
    vim.health.ok("Data file does not exist yet (will be created on first use)")
  end

  -- 5. Config summary
  vim.health.info("data_path = " .. cfg.data_path)
  vim.health.info("ttl_days  = " .. cfg.ttl_days)
end

return M
