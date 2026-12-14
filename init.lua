-- ==========================================================================
-- 1. 최우선 환경 변수 및 리더 키 설정 (플러그인 로드 전 필수)
-- ==========================================================================
vim.g.mapleader = " "
vim.g.maplocalleader = " "

-- 기본 셸을 PowerShell로 지정
vim.opt.shell = vim.fn.executable("pwsh") == 1 and "pwsh" or "powershell"

-- ==========================================================================
-- 2. 기본 에디터 옵션 (중복 제거 완료)
-- ==========================================================================
local opt = vim.opt

-- 인코딩 및 파일 설정
opt.encoding = "utf-8"
opt.fileencoding = "utf-8"
opt.swapfile = false
opt.backup = false

-- 줄 번호 및 UI
opt.number = true
opt.relativenumber = true
opt.cursorline = true
opt.termguicolors = true
opt.background = "dark"       -- 터미널 배경색 질의(DSR) 지연 방지
opt.signcolumn = "yes"
opt.scrolloff = 8       -- 스크롤시 위아래 여백 유지

-- 들여쓰기
opt.tabstop = 4
opt.shiftwidth = 4
opt.expandtab = true
opt.smartindent = true

-- 검색 및 클립보드
opt.ignorecase = true
opt.smartcase = true
opt.hlsearch = true
opt.clipboard = "unnamedplus"       -- 시스템 클립보드 연동

-- ==========================================================================
-- 3. 핵심 단축키
-- ==========================================================================
local keymap = vim.keymap.set

keymap("n", "<C-h>", "<C-w>h", { desc = "왼쪽 창으로 이동" })
keymap("n", "<C-j>", "<C-w>j", { desc = "아래쪽 창으로 이동" })
keymap("n", "<C-k>", "<C-w>k", { desc = "위쪽 창으로 이동" })
keymap("n", "<C-l>", "<C-w>l", { desc = "오른쪽 창으로 이동" })

keymap("n", "<Esc>", "<cmd>nohlsearch<CR>")

keymap("v", "<", "<gv")
keymap("v", ">", ">gv")

-- ==========================================================================
-- 4. lazy.nvim 부트스트랩 및 플러그인 설정
-- ==========================================================================
local lazypath = vim.fn.stdpath("data") .. "/lazy/lazy.nvim"
if not (vim.uv or vim.loop).fs_stat(lazypath) then
  vim.fn.system({
    "git",
    "clone",
    "--filter=blob:none",
    "https://github.com/folke/lazy.nvim.git",
    "--branch=stable",
    lazypath,
  })
end
vim.opt.rtp:prepend(lazypath)

require("lazy").setup({
  -- 테마 (Catppuccin)
  {
    "catppuccin/nvim",
    name = "catppuccin",
    priority = 1000,
    config = function()
      vim.cmd.colorscheme("catppuccin-mocha")
    end,
  },

  -- 구문 강조 (Treesitter - 최신 main 브랜치 API 호환)
  {
    "nvim-treesitter/nvim-treesitter",
    branch = "main",
    lazy = false,
    build = ":TSUpdate",
    config = function()

      local ts = require("nvim-treesitter")
      ts.setup()
      ts.install({ "lua", "vim", "vimdoc", "python", "javascript", "c", "cpp", "markdown" })

      vim.api.nvim_create_autocmd("FileType", {
        callback = function(args)
          pcall(vim.treesitter.start, args.buf)
        end,
      })
    end,
  },

  -- 퍼지 파인더 (Telescope)
  {
    "nvim-telescope/telescope.nvim",
    dependencies = { "nvim-lua/plenary.nvim" },
    keys = {
      { "<leader>ff", "<cmd>Telescope find_files<cr>", desc = "파일 찾기" },
      { "<leader>fg", "<cmd>Telescope live_grep<cr>", desc = "전체 텍스트 검색" },
      { "<leader>fb", "<cmd>Telescope buffers<cr>", desc = "열린 버퍼 목록" },
    },
  },

  -- LSP 서버 관리 (Mason + lspconfig)
  {
    "neovim/nvim-lspconfig",
    dependencies = {
      "williamboman/mason.nvim",
      "williamboman/mason-lspconfig.nvim",
    },
    config = function()
      require("mason").setup()
      require("mason-lspconfig").setup({
        ensure_installed = { "lua_ls" },
        handlers = {
          function(server_name)
            require("lspconfig")[server_name].setup({})
          end,
        },
      })
    end,
  },
})
