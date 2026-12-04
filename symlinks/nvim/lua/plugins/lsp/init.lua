return {
  "neovim/nvim-lspconfig",
  dependencies = {
    "williamboman/mason.nvim",
    "williamboman/mason-lspconfig.nvim",
    "hrsh7th/cmp-nvim-lsp",
  },
  -- 1. Added "scss" and "sass" so the plugin loads when you open them
  ft = { "c", "cpp", "ts", "tsx", "js", "jsx", "html", "css", "scss", "sass", "json", "go", "lua", "cmake", "python" },
  config = function()
    require("mason").setup()
    require("mason-lspconfig").setup({
      ensure_installed = {
        "clangd",
        "vtsls",
        "html",
        "cssls",
        "somesass_ls", -- 2. Auto-install Some Sass LSP via Mason
        "gopls",
        "neocmake",
        "pyright",
      },
      automatic_installation = true,
    })

    local capabilities = require("cmp_nvim_lsp").default_capabilities()

    -- === c / c++ ===
    vim.lsp.config("clangd", {
      capabilities = capabilities,
      cmd = {
        "clangd",
        "--background-index=false",
        "--clang-tidy=false",
        "--header-insertion=iwyu",
        "--completion-style=bundled",
        "-j=2",                    -- was 4; reduce cpu + ram on 4gb box
        "--malloc-trim",
        "--pch-storage=disk",
        "--limit-results=100",
      },
    })

    -- === python ===
    vim.lsp.config("pyright", {
      capabilities = capabilities,
      settings = {
        pyright = {
          disableTaggedHints = true, -- 👈 stops the noise
        },
        python = {
          venvPath = ".",      -- look in project root…
          venv = ".venv",      -- …for this folder
          analysis = {
            autoSearchPaths = true,
            useLibraryCodeForTypes = true,
            diagnosticMode = "openFilesOnly",
            typeCheckingMode = "basic",
          },
        },
      },
    })

    -- === cmake ===
    vim.lsp.config("neocmakelsp", {
      capabilities = capabilities,
    })

    -- === typescript / javascript (vtsls) ===
    vim.lsp.config("vtsls", {
      capabilities = capabilities,
      settings = {
        typescript = {
          tsserver = { maxtsservermemory = 1024 },
        },
        javascript = {
          tsserver = { maxtsservermemory = 1024 },
        },
      },
    })

    -- === go ===
    vim.lsp.config("gopls", {
      capabilities = capabilities,
      settings = {
        gopls = {
          analyses = {
            unusedparams = true,
          },
          staticcheck = true,
          gofumpt = true,
        },
      },
    })

    -- === lua ===
    vim.lsp.config("lua_ls", {
      capabilities = capabilities,
      settings = {
        Lua = {
          runtime = { version = "LuaJIT" },
          diagnostics = {
            globals = { "vim" },
          },
          workspace = {
            preloadFileSize = 1000,
            maxPreload = 1000,
            checkThirdParty = false,
            library = vim.api.nvim_get_runtime_file("", true),
          },
          telemetry = { enable = false },
        },
      },
    })

    -- === web (html / css / sass / scss) ===
    vim.lsp.config("html", { capabilities = capabilities })

    -- 3. Restrict cssls strictly to .css so it doesn't clash with somesass_ls
    vim.lsp.config("cssls", {
      capabilities = capabilities,
      filetypes = { "css" },
    })

    -- 4. Configure somesass_ls for .scss and .sass
    vim.lsp.config("somesass_ls", {
      capabilities = capabilities,
      filetypes = { "scss", "sass" },
      settings = {
        somesass = {
          suggestAllFromOpenDocument = true,
        },
      },
    })

    -- 5. Enable somesass_ls alongside your other servers
    vim.lsp.enable({
      "clangd",
      "vtsls",
      "html",
      "cssls",
      "somesass_ls",
      "gopls",
      "neocmakelsp",
      "pyright",
    })

    -- better diagnostics display
    vim.diagnostic.config({
      virtual_text = {
        prefix = "●",
        spacing = 4,
      },
      signs = {
        text = {
          [vim.diagnostic.severity.ERROR] = "  ",
          [vim.diagnostic.severity.WARN] = "  ",
          [vim.diagnostic.severity.INFO] = "  ",
          [vim.diagnostic.severity.HINT] = "  ",
        },
      },
      underline = true,
      update_in_insert = false,
      severity_sort = true,
    })

    -- lsp keymaps
    vim.api.nvim_create_autocmd("LspAttach", {
      callback = function(args)
        local opts = { buffer = args.buf, silent = true }
        vim.keymap.set("n", "gd", vim.lsp.buf.definition, opts)
        vim.keymap.set("n", "K", vim.lsp.buf.hover, opts)
        vim.keymap.set("n", "<leader>ca", vim.lsp.buf.code_action, opts)
        vim.keymap.set("n", "<leader>rn", vim.lsp.buf.rename, opts)
        vim.keymap.set("n", "gr", vim.lsp.buf.references, opts)
        vim.keymap.set("n", "[d", function() vim.diagnostic.jump({ count = -1, float = true }) end, opts)
        vim.keymap.set("n", "]d", function() vim.diagnostic.jump({ count = 1, float = true }) end, opts)
        vim.keymap.set("n", "<leader>E", vim.diagnostic.open_float, opts)
      end,
    })
  end,
}

