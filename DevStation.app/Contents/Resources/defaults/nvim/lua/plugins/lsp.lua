return {
  {
    "neovim/nvim-lspconfig",
    dependencies = {
      "williamboman/mason.nvim",
      "williamboman/mason-lspconfig.nvim",
      "hrsh7th/cmp-nvim-lsp",
      "folke/which-key.nvim",
    },
    config = function()
      local lspconfig = require("lspconfig")
      local mason_lspconfig = require("mason-lspconfig")

      require("mason").setup()
      mason_lspconfig.setup({
        ensure_installed = {
          "lua_ls",
          "pyright",
          "ts_ls",
          "jsonls",
          "yamlls",
          "helm_ls",
          "terraformls",
          "bashls",
          "gopls",
          "marksman",
          "dockerls",
        },
        automatic_installation = true,
      })

      local on_attach = function(client, bufnr)
        local wk = require("which-key")
        wk.register({
          K = { vim.lsp.buf.hover, "Hover" },
          gD = { vim.lsp.buf.declaration, "Declaration" },
          gd = { vim.lsp.buf.definition, "Definition" },
          gi = { vim.lsp.buf.implementation, "Implementation" },
          gr = { vim.lsp.buf.references, "References" },
          ["<leader>rn"] = { vim.lsp.buf.rename, "Rename" },
          ["<leader>ca"] = { vim.lsp.buf.code_action, "Code Action" },
          ["<leader>d"] = { vim.diagnostic.open_float, "Line Diagnostics" },
          ["[d"] = { vim.diagnostic.goto_prev, "Prev Diagnostic" },
          ["]d"] = { vim.diagnostic.goto_next, "Next Diagnostic" },
        }, { buffer = bufnr })
      end

      mason_lspconfig.setup_handlers({
        function(server_name)
          lspconfig[server_name].setup({ on_attach = on_attach })
        end,
        ["lua_ls"] = function()
          lspconfig.lua_ls.setup({
            on_attach = on_attach,
            settings = {
              Lua = {
                runtime = { version = "LuaJIT" },
                diagnostics = { globals = { "vim" } },
                workspace = { library = vim.api.nvim_get_runtime_file("", true) },
                telemetry = { enable = false },
              },
            },
          })
        end,
        ["yamlls"] = function()
          lspconfig.yamlls.setup({
            on_attach = on_attach,
            settings = {
              yaml = {
                schemas = {
                  ["kubernetes"] = "/*.k8s.yaml",
                  ["https://json.schemastore.org/helmfile.json"] = "helmfile.yaml",
                },
              },
            },
          })
        end,
      })
    end,
  },
  {
    "williamboman/mason.nvim",
    opts = {},
  },
  {
    "williamboman/mason-lspconfig.nvim",
  },
  {
    "stevearc/conform.nvim",
    opts = {
      formatters_by_ft = {
        lua = { "stylua" },
        python = { "ruff_format" },
        go = { "goimports", "gofmt" },
        terraform = { "terraform_fmt" },
        yaml = { "prettier" },
        json = { "prettier" },
        markdown = { "prettier" },
        sh = { "shfmt" },
      },
    },
    config = function(_, opts)
      require("conform").setup(opts)
      vim.api.nvim_create_autocmd("BufWritePre", {
        pattern = "*",
        callback = function(args)
          require("conform").format({ bufnr = args.buf })
        end,
      })
    end,
  },
  {
    "mfussenegger/nvim-lint",
    config = function()
      local lint = require("lint")
      lint.linters_by_ft = {
        lua = { "selene" },
        python = { "ruff" },
        go = { "golangcilint" },
        sh = { "shellcheck" },
        terraform = { "tflint" },
        yaml = { "yamllint" },
        markdown = { "markdownlint" },
      }
      vim.api.nvim_create_autocmd({ "BufWritePost", "BufReadPost" }, {
        callback = function()
          lint.try_lint()
        end,
      })
    end,
  },
}
