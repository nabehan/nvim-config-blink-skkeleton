-- lua/plugins/09-notify-skk.lua
-- Noice / notify / SKK
return {
  {
    "folke/noice.nvim",
    dependencies = {
      "MunifTanjim/nui.nvim",
      "rcarriga/nvim-notify",
    },
    config = function()
      require("notify")
      require("noice").setup({
        lsp = {
          override = {
            ["vim.lsp.util.convert_input_to_markdown_lines"] = true,
            ["vim.lsp.util.stylize_markdown"] = true,
            ["cmp.entry.get_documentation"] = true,
          },
        },
      })
    end,
  },

  { "vim-skk/skkeleton" },
  { "delphinus/skkeleton_indicator.nvim" },

  -- 補完ソースとしての skkeleton は blink.compat 経由の cmp-skkeleton ではなく
  -- lua/my/cmp/skkeleton_source.lua のネイティブ blink.cmp ソースを使う
  -- （06-lsp.lua の blink.cmp 設定を参照。追加のプラグインは不要）。
}

-- return {
--   {
--     "folke/noice.nvim",
--     dependencies = {
--       "MunifTanjim/nui.nvim",
--       "rcarriga/nvim-notify",
--     },
--     config = function()
--       require("notify")
--       require("noice").setup({
--         lsp = {
--           override = {
--             ["vim.lsp.util.convert_input_to_markdown_lines"] = true,
--             ["vim.lsp.util.stylize_markdown"] = true,
--             ["cmp.entry.get_documentation"] = true,
--           },
--         },
--       })
--     end,
--   },
--
--   { "vim-skk/skkeleton" },
--   { "delphinus/skkeleton_indicator.nvim" },
--
--   -- cmp-skkeleton の読み込みを nvim-cmp 起動後に縛る
--   {
--     "uga-rosa/cmp-skkeleton",
--     event = "InsertEnter",
--     dependencies = { "nvim-cmp" },
--     config = function()
--       -- プラグインが読み込まれたら、念のため nvim-cmp に明示的にソース登録を促す
--       -- (nvim-cmp 側の自動登録が失敗している場合の保険)
--       local status, cmp = pcall(require, "cmp")
--       if status then
--         -- 既存の設定に追加する形をとるため、大抵はソース側の登録だけでOKですが
--         -- 解決しない場合は cmp の setup 側を確認する必要があります
--       end
--     end,
--   },
-- }

-- return {
--   {
--     "folke/noice.nvim",
--     dependencies = {
--       "MunifTanjim/nui.nvim",
--       "rcarriga/nvim-notify",
--     },
--     config = function()
--       require("notify") -- 先に notify をロードしておく
--       require("noice").setup({
--         lsp = {
--           override = {
--             ["vim.lsp.util.convert_input_to_markdown_lines"] = true,
--             ["vim.lsp.util.stylize_markdown"] = true,
--             ["cmp.entry.get_documentation"] = true,
--           },
--         },
--       })
--     end,
--   },
--
--   -- { "vim-skk/skkeleton" },
--   {
--     "vim-skk/skkeleton",
--     dependencies = { "vim-denops/denops.vim" }, -- skkeleton の動作に必要な denops
--     event = "User DenopsReady", -- denops 起動後に読み込む
--   },
--
--   { "delphinus/skkeleton_indicator.nvim" },
--
--   -- { "uga-rosa/cmp-skkeleton" },
--   {
--     "uga-rosa/cmp-skkeleton",
--     -- nvim-cmp の後に確実に読み込ませる、または InsertEnter で有効化
--     event = "InsertEnter",
--     dependencies = { "nvim-cmp" },
--   },
--   -- {
--   --   "uga-rosa/cmp-skkeleton",
--   --   dependencies = { "vim-skk/skkeleton" },
--   --   config = function()
--   --     require("cmp").register_source("skkeleton", require("cmp_skkeleton").new())
--   --   end,
--   -- },
--   -- {
--   --   "uga-rosa/cmp-skkeleton",
--   --   dependencies = { "vim-skk/skkeleton" },
--   --   config = function()
--   --     local source = require("cmp_skkeleton")
--   --     -- v:true/v:false の Lua 判定問題を回避
--   --     source.is_available = function()
--   --       return vim.fn["skkeleton#is_enabled"]() == 1 or vim.fn["skkeleton#is_enabled"]() == true
--   --     end
--   --     require("cmp").register_source("skkeleton", source.new())
--   --   end,
--   -- },
-- }
