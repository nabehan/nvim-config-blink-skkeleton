# Neovim 設定ドキュメント

- **プラグインマネージャー:** [lazy.nvim](https://github.com/folke/lazy.nvim)
- **補完エンジン:** [blink.cmp](https://github.com/Saghen/blink.cmp)（v1系固定）+ [blink.compat](https://github.com/Saghen/blink.compat)（旧 nvim-cmp ソース互換レイヤー、calc/emoji/latex_symbols/spell/rg 用）
- **skkeleton 補完:** `lua/my/cmp/skkeleton_source.lua` によるネイティブ blink.cmp ソース（blink.compat は使わない）
- **対象バージョン:** NVIM v0.12 以降
- **OS:** Manjaro Linux (x86_64)
- **変換元:** wbthomason/packer.nvim → folke/lazy.nvim → （補完エンジンのみ）hrsh7th/nvim-cmp → saghen/blink.cmp

---

## ディレクトリ構成

```
~/.config/nvim/
├── init.lua                        # エントリーポイント
└── lua/
    ├── plugins/                    # プラグイン定義（lazy.nvim）
    │   ├── 01-base.lua             # 操作補助・快適化
    │   ├── 02-colorschemes.lua     # カラースキーム
    │   ├── 03-ui.lua               # UI 関連
    │   ├── 04-treesitter.lua       # Treesitter
    │   ├── 05-telescope.lua        # Telescope
    │   ├── 06-lsp.lua              # LSP・補完（blink.cmp）
    │   ├── 07-markdown.lua         # Markdown・Typst・LaTeX
    │   ├── 08-migemo.lua           # Migemo 検索
    │   ├── 09-notify-skk.lua       # Noice・SKK
    │   └── 10-lisp.lua             # Common Lisp 開発環境（conjure）
    └── my/                         # カスタム設定
        ├── autocommand.lua         # オートコマンド
        ├── keymap.lua              # グローバルキーマップ
        ├── cmp/
        │   ├── blink.lua           # blink.cmp 設定本体
        │   ├── keymap.lua          # blink.cmp トグルキーマップ
        │   ├── LuaSnipCustom.lua   # カスタムスニペット
        │   ├── regex_source.lua    # 正規表現補完ソース（cmdline 専用・blink ネイティブ実装）
        │   ├── skkeleton_source.lua # skkeleton 補完ソース（blink ネイティブ実装）
        │   ├── skkeleton_cmp_shim.lua # skkeleton に blink.cmp を nvim-cmp として認識させるシム
        │   └── luasnip_source.lua  # LuaSnip トリガー文字列を出すだけのネイティブソース（展開・ジャンプは <Tab> が担当）
        ├── markdown/
        │   ├── keymap.lua          # Markdown キーマップ
        │   ├── list.lua            # リスト整形コマンド
        │   └── table.lua           # テーブル変換
        ├── telescope/
        │   ├── config.lua          # Telescope 設定・拡張
        │   ├── keymap.lua          # Telescope キーマップ
        │   └── tabpicker.lua       # タブ選択ピッカー
        ├── ui/
        │   └── statusline.lua      # lualine ステータスライン
        └── utils/
            ├── skkeleton.lua       # SKK 日本語入力設定
            ├── clean_blank_lines.lua # 空行整理
            ├── ranger.lua          # Ranger ファイル選択（toggleterm 経由）
            ├── stable.lua          # 列揃えユーティリティ
            └── yank_insert.lua     # Yank 履歴挿入
```

---

## セットアップ手順

### 初回インストール

```bash
# 1. 設定を配置
git clone git@github.com:nabehan/nvim-config-blink-skkeleton.git ~/.config/nvim

# 2. nvim を起動（lazy.nvim が自動インストール・プラグイン同期）
nvim
```

blink.cmp は Rust 製フュージーマッチャーのプリビルドバイナリを GitHub Releases から取得するため、初回起動時にネットワーク接続が必要です（`fuzzy.implementation = "prefer_rust_with_warning"` を指定しているので、取得に失敗した場合は自動的に純 Lua 実装にフォールバックします）。

### 初回起動後の追加作業

```vim
" noice で cmdline の正規表現ハイライトを有効にする
:TSInstall regex
```

---

## プラグイン一覧

### 01-base.lua — 操作補助・快適化

| プラグイン               | 概要                                                      |
| ------------------------ | --------------------------------------------------------- |
| vim-denops/denops.vim    | Deno ベースのプラグイン基盤 （`lazy=false` で即時ロード） |
| h-hg/fcitx.nvim          | IME 状態自動切換                                          |
| farmergreg/vim-lastplace | 前回カーソル位置を復元                                    |
| kana/vim-smartword       | 日本語対応の単語移動                                      |
| akinsho/toggleterm.nvim  | フローティングターミナル（ranger 起動にも使用）           |
| windwp/nvim-autopairs    | 括弧・クォートの自動補完（InsertEnter）                   |
| kylechui/nvim-surround   | テキストオブジェクトの囲み操作（VeryLazy）                |
| numToStr/Comment.nvim    | コメントアウト（VeryLazy）                                |
| stevearc/oil.nvim        | バッファ感覚のファイラー                                  |
| swaits/scratch.nvim      | スクラッチバッファ                                        |

> **注意（重要）:**
>
> - `vim-denops/denops.vim` は `lazy=false` を明示的に設定すること。`DenopsReady` イベントが確実に発火し、skkeleton が正常に動作する。
> - `nvim-autopairs` は **`map_cr = false` を必ず指定すること**。`true` のままだと `InsertEnter` のたびに autopairs が挿入モードの `<CR>` を上書きし、blink.cmp の補完確定キーマップが機能しなくなる（実際に発生した不具合）。その代わり、関数呼び出し確定時の括弧自動補完は `lua/my/cmp/blink.lua` 側の `completion.accept.auto_brackets.enabled = true` で担っている。

### 02-colorschemes.lua — カラースキーム

現在の使用テーマ: **kanagawa**（`lazy=false, priority=1000` で最優先ロード）。切り替えは `init.lua` 末尾の `vim.cmd[[colorscheme <name>]]` を変更する。

### 03-ui.lua — UI 関連

| プラグイン                          | event       | 概要                                     |
| ----------------------------------- | ----------- | ---------------------------------------- |
| HiPhish/rainbow-delimiters.nvim     | start       | 括弧の虹色ハイライト                     |
| chentoast/marks.nvim                | VeryLazy    | マークの可視化                           |
| lukas-reineke/indent-blankline.nvim | BufReadPost | インデントガイド                         |
| nvim-tree/nvim-web-devicons         | start       | ファイルアイコン                         |
| echasnovski/mini.icons              | start       | アイコン補完                             |
| nvim-lualine/lualine.nvim           | start       | ステータスライン                         |
| petertriho/nvim-scrollbar           | start       | スクロールバー（gitsigns・hlslens 連携） |
| kevinhwang91/nvim-hlslens           | BufReadPost | 検索マッチ数・位置表示                   |
| lewis6991/gitsigns.nvim             | BufReadPost | Git 差分サインカラム                     |
| stevearc/dressing.nvim              | start       | `vim.ui.input` / `vim.ui.select` の強化  |
| gen740/SmoothCursor.nvim            | start       | スムーズカーソル                         |
| karb94/neoscroll.nvim               | start       | スムーズスクロール                       |
| NvChad/nvim-colorizer.lua           | BufReadPost | カラーコードのインラインプレビュー       |

### 04-treesitter.lua — Treesitter

自動インストール対象パーサー: lua / vim / vimdoc / query / bash / python / json / yaml / toml / markdown / markdown_inline / latex / typst / r / julia / commonlisp

### 05-telescope.lua — ファジーファインダー

| プラグイン                    | 概要                                           |
| ----------------------------- | ---------------------------------------------- |
| nvim-telescope/telescope.nvim | ファジーファインダー本体（tag/branch指定なし） |
| telescope-fzf-native.nvim     | fzf ネイティブソーター                         |
| telescope-ui-select.nvim      | `vim.ui.select` を Telescope で表示            |
| telescope-file-browser.nvim   | ファイルブラウザ                               |
| telescope-frecency.nvim       | 頻度＋最近のファイル検索                       |
| telescope-undo.nvim           | undo ツリーを Telescope で表示                 |
| telescope-live-grep-args.nvim | ripgrep 引数付き grep                          |
| telescope-all-recent.nvim     | 全 Telescope ピッカーに recency 重み付け       |
| gbprod/yanky.nvim             | yank 履歴管理                                  |
| kkharji/sqlite.lua            | frecency 用 SQLite                             |

> **注意:** telescope.nvim は `tag`/`branch` 指定なしで使用する（`tag = "0.1.8"` は Neovim 0.12 で廃止 API によりエラーになる）。

### 06-lsp.lua — LSP・補完

**LSP 管理:**

| プラグイン                        | 概要                                                |
| --------------------------------- | --------------------------------------------------- |
| neovim/nvim-lspconfig             | LSP クライアント設定                                |
| mason-org/mason.nvim              | LSP サーバー自動インストール（UI border: single）   |
| williamboman/mason-lspconfig.nvim | mason と lspconfig の橋渡し・自動ハンドラ           |
| jay-babu/mason-null-ls.nvim       | フォーマッタ・リンター管理（automatic_setup: true） |

**自動インストール LSP サーバー:** bashls / julials / lua_ls / markdown_oxide / pyright / r_language_server / texlab / tinymist / vimls

**自動インストール フォーマッタ・リンター（mason-null-ls）:** beautysh / shellcheck / stylua / ruff / prettier

#### 補完エンジン: blink.cmp

`hrsh7th/nvim-cmp` から `saghen/blink.cmp` に移行済み。設定本体は `lua/my/cmp/blink.lua`（`06-lsp.lua` の `config()` から `require("my.cmp.blink")` として読み込まれる）。

**プラグイン構成の要点（`06-lsp.lua`）:**

- `saghen/blink.cmp` は **`version = "1.*"` に固定**する。v2 は開発中で設定スキーマに破壊的変更が入るため、`version = "*"`（最新タグ追従）にすると意図せず互換性のない版を掴む可能性がある。
- `calc` / `emoji` / `latex_symbols` / `spell` / `rg` は blink.cmp にネイティブ実装が無いため、`saghen/blink.compat` 経由で旧 nvim-cmp 用ソースをそのまま利用する。
- `skkeleton` は当初 `blink.compat` 経由で `uga-rosa/cmp-skkeleton` を使っていたが、**`<CR>` で確定してもバッファへ反映されない（ひらがなのまま残る）不具合が解消できなかった**ため、`lua/my/cmp/skkeleton_source.lua` として素の blink.cmp ネイティブソースに書き直した。原因は、blink.compat が「blink.cmp にはキーワードパターンの概念がない」ため（blink.compat の README にも明記されている既知の制限）、skkeleton の ▽ マーカーを含む特殊な置換範囲を正しく解決できず、確定を静かに諦めていたためと考えられる。ネイティブソースでは textEdit.range を素のバイトオフセットで自前計算しており、この問題を回避している。
- `blink.compat` の `opts.impersonate_nvim_cmp = true` を指定すること。nvim-cmp 本体をインストールしていないため、各ソース内部にある `require("cmp")`（`cmp.lsp.CompletionItemKind` 等の参照）をシムして解決する必要がある。

**`sources.providers.*.name` の注意点（ハマりどころ）:**

`blink.compat` は `providers.<id>.name` を **「nvim-cmp 側での登録名」として使って実体モジュール（`cmp_calc` 等）を解決する**。そのため `name` に表示用のラベル（`"[CALC]"` など）を入れてしまうと、実体を解決できずに候補が一切表示されなくなる（実際に発生した不具合）。表示上のブラケット付きラベルは `completion.menu.draw.components.source_name.text` 関数側で付与しており、`calc` / `emoji` / `latex_symbols` / `spell` / `rg` の `name` フィールドはソースの実名のまま変更しないこと。
（`skkeleton` はネイティブソースに書き直したため、この制約は適用されない。`name` は自由に `"[SKK]"` のような表示用ラベルにしてよい。）

**source 構成（`lua/my/cmp/blink.lua` の `default_sources()`）:**

```
common          = skkeleton / snippets(LuaSnip) / lsp / path / calc / emoji / latex_symbols / buffer / spell
writing_sources = common - buffer    ← markdown / text / mdx
prog_sources    = common + rg        ← プログラミング / スクリプト言語
それ以外        = common のみ
```

cmdline（`:` `/` `?`）補完は別途 `cmdline.sources` で定義しており、`:` では `cmdline` / `path` / `buffer` / `regex`、`/` `?` では `buffer` / `regex` を使用する。

| ソース                                          | 表示ラベル | 概要                                                    |
| ----------------------------------------------- | ---------- | ------------------------------------------------------- |
| lsp（blink 組み込み）                           | `[LSP]`    | LSP 補完                                                |
| snippets（ネイティブ: luasnip_source.lua）      | `[SNIP]`   | スニペットのトリガー文字列（展開自体は `<Tab>` が担当） |
| buffer（blink 組み込み）                        | `[BUF]`    | バッファ内単語（3文字以上）                             |
| path（blink 組み込み）                          | `[PATH]`   | ファイルパス                                            |
| rg（compat: cmp-rg）                            | `[rGREP]`  | ripgrep（プログラミング言語のみ）                       |
| spell（compat: cmp-spell）                      | `[SPELL]`  | スペル補完（英字4文字以上で発火）                       |
| calc（compat: cmp-calc）                        | `[CALC]`   | 計算機                                                  |
| emoji（compat: cmp-emoji）                      | `[EMOJI]`  | 絵文字                                                  |
| latex_symbols（compat）                         | `[LATEX]`  | LaTeX 記号                                              |
| skkeleton（ネイティブ: skkeleton_source.lua）   | `[SKK]`    | SKK 変換候補（score_offset:100 で最優先表示）           |
| regex（カスタム・blinkネイティブ、cmdline専用） | `[REGEX]`  | Vim 正規表現キーワード                                  |

**SKK（skkeleton）との連携:**

- 補完候補は `lua/my/cmp/skkeleton_source.lua` のネイティブ blink.cmp ソースが `denops#request("skkeleton", ...)` を直接呼んで取得する（`uga-rosa/cmp-skkeleton` や `blink.compat` は経由しない）。`textEdit.range` は LSP の UTF-16 換算ではなく、素のバイトオフセット（`getPreEdit` で得られる実際の文字列のバイト長 `#pre_edit`）で計算している。確定時は `execute()` から `completeCallback` を呼び、skkeleton 内部のランク情報を更新する。
- `▽` が現在行のカーソル手前に現れたときだけ `blink.cmp` のメニューを `show()` し、消えたら `hide()` する（`skkeleton-handled` / `skkeleton-mode-changed` イベントの autocmd）。
- **確定後に `skkeleton#cancel()` を呼ぶ処理は行わない。** 過去に「確定後の後始末」目的でこれを追加したところ、`skkeleton` が有効な状態で行ったあらゆる補完確定（LSP・スニペット等 skkeleton と無関係なものも含む）の直後に pre-edit 領域が巻き戻り、**確定した文字列ごと消えてしまう不具合**が発生した。SKK 変換の確定処理自体は `skkeleton_source.lua` の `execute()` に任せればよく、追加の後始末は不要。

**スニペット（`LuaSnipCustom.lua` / `luasnip_source.lua`）:**

補完メニューには `lua/my/cmp/luasnip_source.lua`（ネイティブソース）がトリガー文字列（`dw`・`today` 等）をプレーンテキストの候補として出す。**実際のスニペット展開・ノード間ジャンプは行わない**。展開・ジャンプは `lua/my/cmp/blink.lua` の `<Tab>` キーマップが `luasnip.expand_or_jump()`（安定版の公開 API）を呼ぶことで行う。これは旧 nvim-cmp + `saadparwaiz1/cmp_luasnip` と全く同じ設計。

**なぜ blink.cmp 組み込みの `snippets = { preset = "luasnip" }` を使わないか:** 組み込みソース（`lua/blink/cmp/sources/snippets/luasnip.lua`）は確定時に自前で `luasnip.snip_expand()` を呼んで展開まで行うが、このファイルの冒頭に

```lua
-- FIXME: Some annotations are based on an ummerged PR: https://github.com/L3MON4D3/LuaSnip/pull/1396
```

と明記されている、**まだ LuaSnip 本家にマージされていない変更を前提にした実験的な実装**。実際に使ったところ、`dw` で日付を入力したあと `<Tab>` で曜日ノードへジャンプしようとすると LuaSnip 内部のセッション追跡が壊れ、

```
E5108: Lua: .../luasnip/init.lua:625: E565: Not allowed to change text or change window
```

というエラーで失敗する不具合が確認された。ネイティブソースに書き直して `execute()` を定義しない（blink.cmp は「ソースが `execute` を定義していなければ `default_implementation`＝素のテキスト挿入だけ行う」仕様。`lua/blink/cmp/sources/lib/provider/init.lua` 参照）ことで、この不安定な機構を経由しないようにしている。

なお `<Tab>`/`<S-Tab>`/`<C-l>`/`<C-h>` の実際の `nvim_buf_set_text` 呼び出し（`expand_or_jump`/`jump`/`change_choice`）は `vim.schedule` で1ティック遅延させている。blink.cmp のキーマップ実行コンテキストの中で直接呼ぶと同じ `E565` が発生するため。

| トリガー   | 出力例                                                                       |
| ---------- | ---------------------------------------------------------------------------- |
| `today_jp` | `2026-07-13 Monday`                                                          |
| `today`    | `2026-07-13 Mon`                                                             |
| `now_jp`   | `2026-07-13 Monday 14:30:00`                                                 |
| `now`      | `2026-07-13 Mon 14:30:00`                                                    |
| `dw`       | 任意日付を入力 → 曜日を付加（日本語/英略/英語を `<C-l>`/`<C-h>` で切り替え） |

`dw` スニペットの操作手順: `dw` → `<Tab>` で展開 → `YYYY-MM-DD` 形式で日付を入力 → `<Tab>` で曜日ノードへジャンプ → `<C-l>`/`<C-h>` で `土曜日` → `Sat` → `Saturday` を切り替え → `<Tab>` で確定。

**`[SNIP]` ソース（`now` / `now_jp` / `today` / `today_jp` / `dw`）の確定と展開の関係について:**

- `<C-n>`/`<C-p>` は補完候補一覧から選ぶための操作。入力途中の文字列が複数のスニペットに部分一致していて、どれを選ぶか確定させたい場合に使う。
- `<CR>` は選んだ候補の**トリガー文字列をプレーンテキストとして挿入するだけ**で、その時点ではまだ**展開されない**（前述の通り `luasnip_source.lua` は `execute()` を持たないため、確定＝素のテキスト挿入で終わる）。
- 実際にスニペットへ展開するのは別操作の `<Tab>` である。バッファ上にトリガー文字列（例: `dw`）が存在する状態で `<Tab>` を押すと `luasnip.expand_or_jump()` が呼ばれ、そこで初めて展開される。
- そのため、`dw` のようにトリガー文字列を過不足なく正確にタイプできている場合は、候補一覧から明示的に選ばなくても、その場で `<Tab>` を押すだけで展開できる。`<C-n>`/`<C-p>` → `<CR>` が必要になるのは、あくまで複数候補から選びたい場合のみ。

### 07-markdown.lua — Markdown・Typst・LaTeX

| プラグイン                       | 概要                                                  |
| -------------------------------- | ----------------------------------------------------- |
| iamcco/markdown-preview.nvim     | ブラウザプレビュー（ft: markdown）                    |
| godlygeek/tabular                | テキスト整列                                          |
| preservim/vim-markdown           | Markdown 機能拡張                                     |
| mzlogin/vim-markdown-toc         | 目次自動生成                                          |
| Kicamon/markdown-table-mode.nvim | テーブル自動整形                                      |
| bullets-vim/bullets.vim          | 箇条書き・チェックリスト管理                          |
| kaarmu/typst.vim                 | Typst サポート（`TypstAutoWatch` augroup で自動起動） |
| lervag/vimtex                    | LaTeX サポート（PDF ビュワー: zathura）               |
| jakewvincent/texmagic.nvim       | LaTeX ビルドエンジン管理                              |

### 08-migemo.lua — Migemo 検索

| プラグイン                      | 概要                              |
| ------------------------------- | --------------------------------- |
| lambdalisue/kensaku.vim         | Migemo ベースの日本語あいまい検索 |
| lambdalisue/kensaku-search.vim  | `/` 検索に Migemo を統合          |
| lambdalisue/vim-kensaku-command | `:Kensaku` コマンド               |
| yuki-yano/fuzzy-motion.vim      | Migemo × fuzzy のジャンプ移動     |

`S` キーで FuzzyMotion を起動。

### 09-notify-skk.lua — 通知・日本語入力

| プラグイン                         | 概要                           |
| ---------------------------------- | ------------------------------ |
| folke/noice.nvim                   | コマンドライン・通知 UI の強化 |
| rcarriga/nvim-notify               | 通知ポップアップ               |
| MunifTanjim/nui.nvim               | UI コンポーネントライブラリ    |
| vim-skk/skkeleton                  | SKK 日本語入力                 |
| delphinus/skkeleton_indicator.nvim | SKK モードインジケーター       |

補完候補ソースは `uga-rosa/cmp-skkeleton` ではなく、`lua/my/cmp/skkeleton_source.lua` のネイティブ blink.cmp ソースを使用する（`06-lsp.lua` 参照）。

**SKK 設定:** skkserver（localhost:1178）接続。`<C-j>` でトグル。`eggLikeNewline = true`。

### 10-lisp.lua — Common Lisp 開発環境

| プラグイン             | 概要                                                 |
| ---------------------- | ---------------------------------------------------- |
| Olical/conjure         | REPL 駆動開発（SBCL と通信し、式をリアルタイム評価） |
| gpanders/nvim-parinfer | 括弧の自動バランス補正                               |

---

## キーマップ一覧

### グローバル（keymap.lua）

| キー                      | モード | 動作                                         |
| ------------------------- | ------ | -------------------------------------------- |
| `<Space>`                 | n/v    | `<leader>` キー                              |
| `<Esc><Esc>`              | n      | 検索ハイライト消去                           |
| `<leader>c`               | n      | cursorline/cursorcolumn トグル               |
| `<leader>w`               | n      | 折り返しトグル                               |
| `j` / `k`                 | n      | 折り返し行単位移動（`gj`/`gk`）              |
| `w`/`b`/`e`/`ge`          | n      | vim-smartword 単語移動                       |
| `p`/`P`/`gp`/`gP`         | n/x    | yanky.nvim 貼り付け                          |
| `<C-p>`/`<C-n>`           | n      | yanky 履歴前後                               |
| `<CR>`                    | c      | Migemo 検索（kensaku-search）                |
| `<leader>tf`/`tv`/`th`    | n      | ToggleTerm フロート/縦分割/横分割            |
| `<leader>z`               | n      | ウィンドウ全画面化                           |
| `S`                       | n      | FuzzyMotion                                  |
| `jk`                      | i      | ノーマルモードに戻る（`<Esc>` の代替）       |
| `<C-j>`                   | i/c    | SKK トグル(ターミナルでは不安定なので不使用) |
| `<C-j>`                   | n      | インサートモードに移行し、SKKかな入力を有効  |
| `<leader>r`               | n      | Ranger ファイル選択（toggleterm 経由）       |
| `<leader>at`/`as`         | n      | TAB/スペース区切りで列揃え                   |
| `<leader>cl`              | n      | 空行整理                                     |
| `n`/`N`/`*`/`#`/`g*`/`g#` | n      | 検索（hlslens でスクロールバーに反映）       |

### Telescope（telescope/keymap.lua）

| キー              | モード | 動作                                         |
| ----------------- | ------ | -------------------------------------------- |
| `<leader>ff`      | n      | ファイル検索（高速）                         |
| `<leader>fF`      | n      | ファイル検索（全スキャン・隠しファイル含む） |
| `<leader>fg`      | n      | Live grep（プロジェクト）                    |
| `<leader>fG`      | n      | Live grep（全スキャン）                      |
| `<leader>fa`      | n      | Live grep with args                          |
| `<leader>fb`      | n/v    | バッファ内 grep                              |
| `<leader>fs`/`fS` | n      | カーソル下の単語で grep                      |
| `<leader>fr`      | n      | 最近開いたファイル                           |
| `<leader>fc`      | n      | 現在バッファ内 fuzzy 検索                    |
| `<leader>fw`      | n      | バッファ一覧                                 |
| `<leader>fh`      | n      | ヘルプタグ                                   |
| `<leader>fe`      | n      | シンボル（絵文字等）                         |
| `<leader>fn`      | n      | ファイルブラウザ                             |
| `<leader>fp`      | n      | yank 履歴                                    |
| `<leader>fu`      | n      | undo ツリー                                  |
| `<leader>ft`      | n      | タブ選択                                     |
| `<leader>f.`      | n      | 前回の Telescope を再開                      |

### LSP（autocommand.lua — LspAttach 時に設定）

| キー                         | 動作                                                                     |
| ---------------------------- | ------------------------------------------------------------------------ |
| `gd`/`gr`/`gi`/`gD`          | 定義/参照/実装/宣言へジャンプ                                            |
| `K`                          | ホバードキュメント                                                       |
| `<C-k>`                      | シグネチャヘルプ                                                         |
| `g[`/`g]`                    | 前/次の診断                                                              |
| `g/`                         | 診断一覧（Telescope）                                                    |
| `\D`/`\gs`/`\gS`/`\gi`/`\go` | 型定義/ドキュメントシンボル/ワークスペースシンボル/呼び出し元/呼び出し先 |
| `\rn`                        | リネーム                                                                 |
| `\ca`                        | コードアクション                                                         |
| `\F`                         | フォーマット                                                             |
| `\q`                         | 診断をロケーションリストへ                                               |
| `\wa`/`\wr`/`\wl`            | ワークスペースフォルダ 追加/削除/一覧                                    |

### blink.cmp（`lua/my/cmp/blink.lua` / `lua/my/cmp/keymap.lua`）

| キー              | 動作                                                             |
| ----------------- | ---------------------------------------------------------------- |
| `<C-n>` / `<C-p>` | 次/前候補を選択                                                  |
| `<CR>`            | 補完確定（`accept`、未選択時は通常の改行にフォールバック）       |
| `<Tab>`           | LuaSnip 展開・ジャンプ（対象がなければ通常の Tab）               |
| `<S-Tab>`         | LuaSnip 逆ジャンプ                                               |
| `<C-l>` / `<C-h>` | choice_node 次/前の選択肢に切り替え（スニペット内のみ。`dw` 等） |
| `<C-Space>`       | 補完を明示的に呼び出す                                           |
| `<C-e>`           | 補完を閉じる                                                     |
| `<C-f>` / `<C-b>` | ドキュメントをスクロール                                         |
| `<C-q>`           | blink.cmp 自体の有効/無効をトグル（n/i）                         |

コマンドラインモード（`:` `/` `?`）でも blink.cmp の補完が有効。`cmdline` プリセットには頼らず、必要なキーはすべて明示的に定義している（下記トラブルシューティング参照）。`<CR>` は挿入と実行を同時に行う `accept_and_enter` にバインドしてあるので、`:Lazy` のように候補を選んで一度 `<CR>` を押すだけで実行される。

---

## 既知のハマりどころ（トラブルシューティング）

過去に実際に発生した不具合とその原因・対処をまとめる。同種の問題が再発した際の切り分けに使うこと。

1. **`<CR>` で候補を確定しても本文に反映されない（挿入モード）**
   原因が複数考えられる。上から順に確認すること。
   - `nvim-autopairs` の `map_cr` が `true` になっており、挿入モードの `<CR>` を横取りしている（`01-base.lua` で `map_cr = false` を指定済みか確認）。
   - `skkeleton` が有効な状態で補完を確定した直後に `skkeleton#cancel()` 等の「後始末」処理を呼んでいる（`blink.lua` にそのような autocmd を追加しないこと）。
   - それでも直らない場合は `<CR>` を `{ "accept", function(cmp) return cmp.accept({ force = true }) end, "fallback" }` にして、blink 自身の範囲検証を強制的にバイパスしてみる（`blink.lua` に実装済み）。

2. **skkeleton の候補は出るが `<CR>` で確定してもひらがなのまま反映されない**
   これは `blink.compat` 経由で `cmp-skkeleton`（nvim-cmp 用ソース）を使っていたときにも、`lua/my/cmp/skkeleton_source.lua` にネイティブソースとして書き直した直後にも発生した。

   **本当の原因（blink.cmp 本体のソースコードで確認済み）:** blink.cmp の確定処理（`lua/blink/cmp/completion/accept/init.lua`）は、各ソースの `execute(ctx, item, callback, default_implementation)` を呼び出すだけで、**実際のバッファへのテキスト置換 (`textEdit` の適用) は `default_implementation` 関数を呼んで初めて実行される**（`lua/blink/cmp/sources/lsp/init.lua` の組み込み LSP ソースも `default_implementation()` を明示的に呼んでいる）。

   `skkeleton_source.lua` の `execute` を最初に実装した際、この第4引数 `default_implementation` を受け取らず・呼び出してもいなかったため、`completeCallback`（skkeleton 側への通知）は実行されるのに肝心のテキスト置換だけが一切スキップされ、「確定はされるがバッファには反映されない」という症状になっていた。

   **対処:** `execute` を次のように、`default_implementation()` を必ず呼ぶ形にする。

   ```lua
   function source:execute(_, item, callback, default_implementation)
     default_implementation() -- これを呼ばないとテキストが一切挿入されない
     local data = item.data or {}
     if data.kana and data.word then
       pcall(request, "completeCallback", { data.kana, data.word })
     end
     callback()
   end
   ```

   （以前このセクションには「`blink.compat` にキーワードパターンの概念がないのが原因」と書いていたが、これは誤りだった。ネイティブソースに書き直した後も同じ症状が再現したことから、真因は上記の `default_implementation` 呼び忘れだったと判明した。）

   **ただし、この修正だけでは直らなかった。** 同じ症状が `buffer` / `rg` など skkeleton と無関係なソースの候補でも再現したため、原因はさらに別の場所にあった。次の項目を参照。

2.5. **skkeleton 有効時は、どのソースの候補を選んでも `<CR>` で確定できない（skkeleton / buffer / rg などソースを問わず再現）**

**本当の原因（vim-skk/skkeleton 本体のソースコードで確認済み）:** `autoload/skkeleton.vim` の `s:complete_info()` は、現在どの補完エンジンが表示されているかを次の順で判定している。

```vim
function! s:complete_info() abort
  if exists('*pum#visible') && pum#visible()
    return ['pum.vim', ...]
  elseif has('nvim') && luaeval('... package.loaded["cmp"] ...')
    return ['cmp', ...]
  else
    return ['native', complete_info(['pum_visible', 'selected'])]
  endif
endfunction
```

skkeleton は **`pum.vim` / nvim-cmp（`package.loaded["cmp"]`）/ Vim ネイティブ補完の3種類しか認識しない**。blink.cmp は独自のフローティングウィンドウで描画するため Vim ネイティブの `pumvisible()` には反応せず、かつ nvim-cmp 自体をアンインストールしているため `package.loaded["cmp"]` も存在しない。結果として必ず `"native"` 判定に落ち、そこで見ている `complete_info(['pum_visible'])`（Vim組み込みの補完ポップアップの状態）は blink.cmp のメニューが出ていても常に false になる。

`denops/skkeleton/main.ts` の `handle()` は `completeInfo.pum_visible` が true のときだけ `eggLikeNewline` による `<CR>` 確定処理（`handleCompleteKey`）を呼ぶため、この判定が常に false になる blink.cmp 環境では **その分岐が一度も実行されない**。`<CR>` は skkeleton 自身の通常のキー処理に飲み込まれてしまい、blink.cmp の `<CR>` キーマップまで届かない。これは skkeleton 側の話なので、**どのソースの候補を選んでいても関係なく**（skkeleton 由来でも buffer・rg 由来でも）同じように失敗する。

**対処:** `lua/my/cmp/skkeleton_cmp_shim.lua` で、`package.loaded["cmp"]`（= `blink.compat` の `impersonate_nvim_cmp` が用意する偽 cmp モジュール）に `visible()` / `get_active_entry()` / `confirm()` の3メソッドだけを追加で生やし、skkeleton に「nvim-cmp が動いている」と誤認させる。

```lua
cmp_shim.visible = function()
  local ok, blink = pcall(require, "blink.cmp")
  return ok and blink.is_menu_visible() == true
end
cmp_shim.get_active_entry = function()
  local ok, list = pcall(require, "blink.cmp.completion.list")
  return ok and list.get_selected_item() or nil
end
cmp_shim.confirm = function(_)
  local ok, blink = pcall(require, "blink.cmp")
  if ok and not blink.accept() then blink.accept({ force = true }) end
end
```

`package.loaded["cmp"]` を丸ごと置き換えるのではなく既存テーブルにフィールドを追加するだけなので、calc/emoji/spell/latex_symbols/rg のための `blink.compat` 本来の偽 cmp モジュールとも衝突しない。この理由で `blink.compat` は **`lazy = true` を外して即時ロードにしてある**（`require("cmp")` が起動直後から確実に使えるようにするため）。

3. **calc / emoji / latex_symbols / spell / rg などの候補が一切出ない**
   `sources.providers.<id>.name` を表示用のラベル（`"[CALC]"` など）に書き換えていないか確認する。`blink.compat` はこの `name` を nvim-cmp 側の登録名として実体解決に使うため、変更すると候補ゼロになる。表示上のラベルは `completion.menu.draw.components.source_name.text` 側で付与する。（`skkeleton` はネイティブソースなのでこの制約は無関係。）

4. **compat 経由のソースがエラーで動かない**
   `blink.compat` の `opts.impersonate_nvim_cmp = true` を確認する。nvim-cmp 本体をアンインストールしているため、各ソース内部の `require("cmp")` 参照をシムする必要がある。

5. **コマンドライン補完で候補を選んで `<CR>` しても、選んでいない生の文字列で実行されてしまう**
   （例: `:laz` と入力 → `C-n` で `Lazy` を選択 → `<CR>` → `E492: Not an editor command: laz`）
   `cmdline.keymap = { preset = "cmdline" }` だけを指定していると、既定プリセットの `<CR>` が `accept` 系にバインドされておらず、素の `<CR>`（＝タイプ中の生テキストでの実行）に落ちてしまう。さらに `accept` 単体では候補をコマンドラインに **挿入するだけ**で実行はしない仕様（wildmenu の Tab 補完と同じ）なので、一発の `<CR>` で挿入と実行を両方行いたい場合は **`accept_and_enter`** を明示的に割り当てる必要がある（`blink.lua` の `cmdline.keymap` を参照）。

6. **コマンドライン/検索で、何も選んでいないのに先頭候補が勝手にコマンドラインへ反映されてしまう**
   （例: `:w` と打っただけで `:wq` になってしまう）
   `cmdline.completion.list.selection` の `preselect`/`auto_insert` が `true` になっていないか確認する。旧 cmp-cmdline の見た目に寄せようとしてこれらを `true` にすると、候補を明示的に選ぶ前から勝手にコマンドラインへ挿入されてしまう。両方 `false` にし、`<C-n>`/`<C-p>` で明示的に選んだときだけ反映されるようにする（`blink.lua` の `cmdline.completion.list.selection` を参照）。

7. **`dw` スニペットで日付を入力後、`<Tab>` で曜日ノードへジャンプしようとすると反応しない、または `E5108: Lua: .../luasnip/init.lua:625: E565: Not allowed to change text or change window` エラーが出る**

   2つの原因が重なっていた。

   - **`<Tab>`/`<C-l>`/`<C-h>` のカスタム関数が成功時に何も `return` していなかった。** blink.cmp のキーマップは「関数が `nil`/`false` を返すと次のアクション（`fallback`）へ進む」仕様なので、LuaSnip のジャンプ・選択肢切り替えが成功しても常に `fallback` まで実行され、余計なキー入力が紛れ込んでいた。成功時は明示的に `return true` する。
   - **本質的な原因: blink.cmp 組み込みの `snippets = { preset = "luasnip" }` が未マージの LuaSnip PR (#1396) に依存した実験的実装だった。** `lua/blink/cmp/sources/snippets/luasnip.lua` は確定時に自前で `luasnip.snip_expand()` を呼んで展開しており、これが原因で `<Tab>` でのジャンプ時に LuaSnip 内部のセッション追跡が壊れ、`expand_or_jump()` が「ジャンプ」ではなく「（存在しないはずの）新規展開」に迷い込んで `nvim_buf_set_text` が textlock 中に呼ばれ E565 になっていた。
     **対処:** 組み込みの `snippets` プリセットは使わず、`lua/my/cmp/luasnip_source.lua`（`execute()` を定義しない、トリガー文字列をプレーンテキストとして返すだけのネイティブソース）に置き換えた。展開・ジャンプは完全に `<Tab>` キーマップ側の `luasnip.expand_or_jump()`（安定版 API）に一本化してある。これは旧 nvim-cmp + `cmp_luasnip` と同じ枯れた方式。
   - 念のため、`<Tab>`/`<S-Tab>`/`<C-l>`/`<C-h>` の実際の `nvim_buf_set_text` 呼び出しは `vim.schedule` で1ティック遅延させ、blink.cmp のキーマップ実行コンテキスト内で直接バッファを書き換えないようにしてある。

8. **原因不明の挙動変化があった場合**
   `06-lsp.lua` の `saghen/blink.cmp` が `version = "1.*"` に固定されているか確認する。バージョン指定を `"*"` にすると、開発中の v2（設定スキーマに破壊的変更あり）を意図せず取得する可能性がある。

end

end
