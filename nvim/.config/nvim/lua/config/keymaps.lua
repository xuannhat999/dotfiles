-- Insert start word
vim.keymap.set("n", "<Tab>", "i", { noremap = true, silent = true })

-- Delete ( no clipboard )
vim.keymap.set({ "n", "v" }, "d", [["_d]], { noremap = true })
vim.keymap.set("n", "dd", [["_dd]], { noremap = true })

-- Cut
vim.keymap.set({ "n", "v" }, "x", "d", { noremap = true })
vim.keymap.set({ "n", "v" }, "xx", "dd", { noremap = true })

-- Redo
vim.keymap.set("n", "U", "g+", { desc = "Redo (time travel forward)" })

-- Change ( no clipboard )
vim.keymap.set({ "n", "x" }, "c", '"_c')
vim.keymap.set("n", "C", '"_C')

-- Toggle spell check with F11 in normal and insert mode
vim.keymap.set({ "n", "i" }, "<F11>", ":set spell!<CR>")

-- Multicursor
vim.keymap.set("n", "<leader>mc", function()
  local ns = vim.api.nvim_create_namespace("nvim.multicursor")
  vim.api.nvim_buf_clear_namespace(0, ns, 0, -1)
end, { desc = "Clear multicursors" })

-- Open Lazy/LazyExtras
vim.keymap.set("n", "<leader>ll", "<cmd>Lazy<cr>", { desc = "Lazy" })
vim.keymap.set("n", "<leader>le", "<cmd>LazyExtras<cr>", { desc = "LazyExtras" })
vim.keymap.set("n", "<leader>lm", "<cmd>Mason<cr>", { desc = "Mason" })

vim.keymap.set({ "n", "v", "o" }, "gh", "^", { desc = "Go to start of line" })
vim.keymap.set({ "n", "v", "o" }, "gl", "$", { desc = "Go to end of line" })

-- Markdown Preview
vim.keymap.set("n", "<leader>mp", "<cmd>MarkdownPreview<cr>", { desc = "MarkdownPreview" })

vim.keymap.set("n", "<C-/>", function()
  require("snacks").terminal.toggle(nil, {
    win = {
      position = "bottom",
      height = 0.2,
    },
  })
end, { desc = "Terminal" })
vim.keymap.set("n", "<leader>si", function()
  Snacks.picker.files({
    title = "SQL Schemas",
    cwd = vim.fn.expand("~"),
    cmd = "fd",
    args = {
      "-e",
      "sql",
      "--exclude",
      ".git",
      "--exclude",
      "node_modules",
      "--exclude",
      ".vscode",
      "--exclude",
      ".local",
      "--exclude",
      ".cache",
    },
    actions = {
      confirm = function(picker, item)
        picker:close()
        if not item then
          return
        end

        local file_path = item.file or item.path

        local ok, content = pcall(vim.fn.readfile, file_path)
        if ok then
          local text = table.concat(content, "\n")

          vim.fn.system("wl-copy", text)

          local filename = vim.fn.fnamemodify(file_path, ":t")
          vim.notify("Copied: " .. filename, vim.log.levels.INFO)
        else
          vim.notify("File not readable: " .. (file_path or "unknown"), vim.log.levels.ERROR)
        end
      end,
    },
  })
end, { desc = "Import Schema" })

vim.keymap.set("n", "<leader>se", function()
  local db_types = { "mysql", "postgresql" }
  local prompt_text = "Database type: "
  for i, t in ipairs(db_types) do
    prompt_text = prompt_text .. i .. ". " .. t .. " | "
  end

  vim.ui.input({ prompt = prompt_text }, function(choice)
    if not choice or choice == "" then
      return
    end

    local choice_num = tonumber(choice)
    if not choice_num or choice_num < 1 or choice_num > #db_types then
      vim.notify("Invalid choice", vim.log.levels.ERROR)
      return
    end

    local db_type = db_types[choice_num]
    local default_port = (db_type == "postgresql" and "5432") or "3306"

    vim.ui.input({ prompt = "Host: ", default = "localhost" }, function(host)
      if not host or host == "" then
        return
      end

      vim.ui.input({ prompt = "Port: ", default = default_port }, function(port)
        if not port or port == "" then
          return
        end

        vim.ui.input({ prompt = "User: ", default = "admin" }, function(user)
          if not user or user == "" then
            return
          end

          vim.ui.input({ prompt = "Password: ", default = "admin" }, function(pass)
            vim.ui.input({ prompt = "Database: " }, function(db_name)
              if not db_name or db_name == "" then
                return
              end

              vim.ui.input({ prompt = "File export name: ", default = db_name .. "_backup.sql" }, function(filename)
                if not filename or filename == "" then
                  return
                end

                local cmd
                if db_type == "postgresql" then
                  cmd = string.format(
                    "PGPASSWORD='%s' pg_dump -h %s -p %s -U %s -d %s --no-owner > %s",
                    pass,
                    host,
                    port,
                    user,
                    db_name,
                    filename
                  )
                else
                  cmd = string.format(
                    "mariadb-dump -h %s -P %s -u %s -p'%s' %s --single-transaction --quick > %s",
                    host,
                    port,
                    user,
                    pass,
                    db_name,
                    filename
                  )
                end

                print("\nExporting schema...")
                local result = vim.fn.system(cmd)

                if vim.v.shell_error ~= 0 then
                  vim.notify("Error: " .. result, vim.log.levels.ERROR)
                else
                  vim.notify("Exported successfully: " .. filename, vim.log.levels.INFO)
                end
              end)
            end)
          end)
        end)
      end)
    end)
  end)
end, { desc = "Export Schema" })
