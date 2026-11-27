return {
  {
    "kevalin/mermaid.nvim",
    ft = { "markdown", "mermaid" },
    dependencies = { "nvim-treesitter/nvim-treesitter" },
    cmd = { "MermaidPreview", "MermaidPreviewStop", "MermaidFormat", "MermaidRender", "MermaidCopyURL" },
    init = function()
      local chrome = vim.fn.exepath("google-chrome-stable")
      if chrome ~= "" and not vim.env.PUPPETEER_EXECUTABLE_PATH then
        vim.env.PUPPETEER_EXECUTABLE_PATH = chrome
      end

      local open = vim.ui.open
      vim.ui.open = function(path, opts)
        if path:match("^http://localhost:%d+/?$") then
          opts = vim.tbl_extend("force", opts or {}, { cmd = { "zen-browser" } })
        end
        return open(path, opts)
      end
    end,
    config = function(_, opts)
      require("mermaid").setup(opts)

      local panel = require("mermaid.panel")
      local open_panel = panel.open
      panel.open = function(url)
        local windows = {}
        for _, win in ipairs(vim.api.nvim_list_wins()) do
          windows[win] = true
        end

        open_panel(url)

        for _, win in ipairs(vim.api.nvim_list_wins()) do
          if not windows[win] then
            vim.api.nvim_set_current_win(win)
            break
          end
        end
      end

      local render = require("mermaid.render")
      local render_file = render.render_file

      local function get_source()
        local lines = vim.api.nvim_buf_get_lines(0, 0, -1, false)
        if vim.bo.filetype ~= "markdown" then
          return table.concat(lines, "\n")
        end

        local cursor = vim.api.nvim_win_get_cursor(0)[1]
        local first
        for line = cursor, 1, -1 do
          if lines[line]:match("^%s*```%s*mermaid%s*$") then
            first = line
            break
          end
          if lines[line]:match("^%s*```") then
            break
          end
        end
        if not first then
          vim.notify("Place the cursor inside a ```mermaid block first", vim.log.levels.WARN)
          return nil
        end

        local last
        for line = cursor + 1, #lines do
          if lines[line]:match("^%s*```%s*$") then
            last = line
            break
          end
        end
        if not last then
          vim.notify("The Mermaid code block has no closing fence", vim.log.levels.WARN)
          return nil
        end

        local source = {}
        for line = first + 1, last - 1 do
          table.insert(source, lines[line])
        end
        return table.concat(source, "\n")
      end

      vim.api.nvim_del_user_command("MermaidRender")
      vim.api.nvim_create_user_command("MermaidRender", function()
        local content = get_source()
        if not content then
          return
        end

        local svg = render.generate_svg(content)
        if not svg.ok then
          vim.notify("Mermaid: Render failed: " .. (svg.error or "unknown"), vim.log.levels.ERROR)
          return
        end

        local capability = render.detect_capability()
        if capability == "kitty" then
          local result = render_file(svg.svg_path)
          pcall(os.remove, svg.svg_path)
          if not result.ok then
            vim.notify("Mermaid: Render failed: " .. (result.error or "unknown"), vim.log.levels.ERROR)
          end
          return
        end

        if capability ~= "chafa" then
          pcall(os.remove, svg.svg_path)
          vim.notify("Mermaid: No inline renderer available; use :MermaidPreview", vim.log.levels.WARN)
          return
        end

        vim.cmd("botright 16new")
        local preview_buf = vim.api.nvim_get_current_buf()
        vim.bo[preview_buf].bufhidden = "wipe"
        local job = vim.fn.termopen({ "chafa", svg.svg_path }, {
          on_exit = function(_, code)
            vim.schedule(function()
              pcall(os.remove, svg.svg_path)
              if code ~= 0 then
                vim.notify("Mermaid: chafa rendering failed", vim.log.levels.ERROR)
              end
            end)
          end,
        })
        if job <= 0 then
          pcall(os.remove, svg.svg_path)
          vim.cmd("close")
          vim.notify("Mermaid: Could not start chafa", vim.log.levels.ERROR)
          return
        end

        vim.keymap.set("n", "q", "<cmd>close<cr>", { buffer = preview_buf, silent = true })
        vim.keymap.set("t", "q", "<C-\\><C-n><Cmd>close<CR>", { buffer = preview_buf, silent = true })
      end, { desc = "Render Mermaid diagram inside Neovim" })
    end,
    keys = {
      { "<leader>mp", "<cmd>MermaidPreview<cr>", desc = "Mermaid: preview" },
      { "<leader>mf", "<cmd>MermaidFormat<cr>", desc = "Mermaid: format" },
      { "<leader>mr", "<cmd>MermaidRender<cr>", desc = "Mermaid: render inside Neovim" },
      { "<leader>mx", "<cmd>MermaidPreviewStop<cr>", desc = "Mermaid: stop preview" },
    },
    opts = {
      lint = { enabled = false },
    },
  },
}
