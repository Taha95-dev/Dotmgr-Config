return {
  "mikavilpas/yazi.nvim",
  version = "*",
  event = "VeryLazy",
  dependencies = {
    { "nvim-lua/plenary.nvim", lazy = true },
  },
  keys = {
    { "<leader>-", "<cmd>Yazi<cr>", desc = "Open Yazi at current file" },
    { "<leader>cw", "<cmd>Yazi cwd<cr>", desc = "Open Yazi at cwd" },
  },
  opts = {
    open_for_directories = false,
    -- This is the key setting to adjust the size and centering
    floating_window_scaling_factor = { width = 0.75, height = 0.8 },
    -- Optional: Ensure a clean border
    yazi_floating_window_border = "rounded",
  },
}
