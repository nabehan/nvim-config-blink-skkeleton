-- ~/.config/nvim/lua/my/utils/skkeleton.lua
-- lazy.nvim 対応: denops.vim は lazy=false で起動するが、
-- DenopsReady が既に発火済みの場合も考慮してフォールバックを用意する
local vim = vim

local function skkeleton_config()
  vim.fn["skkeleton#config"]({
    globalDictionaries = {
      -- "/usr/share/skk/SKK-JISYO.L",
      -- "/usr/share/skk/SKK-JISYO.mazegaki",
      -- "/usr/share/skk/SKK-JISYO.propernoun",
      -- "/usr/share/skk/SKK-JISYO.jinmei",
      -- "/usr/share/skk/SKK-JISYO.station",
      -- "/usr/share/skk/SKK-JISYO.geo",
      -- "/usr/share/skk/SKK-JISYO.pubdic+",
      -- "/usr/share/skk/SKK-JISYO.fullname",
      -- "/usr/local/share/skk/SKK-JISYO.LLL.utf8",
    },

    sources        = { "skk_server" },
    skkServerHost  = "127.0.0.1",
    skkServerPort  = 1178,

    userDictionary =
      vim.fn.expand("~/.local/share/skk/SKK-JISYO.user"),

    completionRankFile =
      vim.fn.expand("~/.cache/skkeleton_rank.json"),

    eggLikeNewline       = true,
    registerConvertResult = true,
    showCandidatesCount  = 5,

    markerHenkan       = "▽",
    markerHenkanSelect = "▼",
  })
end

-- DenopsReady が既に発火済みなら即実行、未発火なら autocmd で待つ
if vim.g.denops_status == "ready" then
  skkeleton_config()
else
  vim.api.nvim_create_autocmd("User", {
    pattern  = "DenopsReady",
    once     = true,
    callback = skkeleton_config,
  })
end

require("skkeleton_indicator").setup({
  eijiText    = "A",
  hiraText    = "あ",
  kataText    = "ア",
  hankataText = "ｱ",
  zenkakuText = "Ａ",
})

vim.keymap.set(
  { "i", "c", "t" },
  "<C-j>",
  "<Plug>(skkeleton-toggle)",
  { silent = true, remap = true }
)
