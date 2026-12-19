return {
  "nvim-treesitter/nvim-treesitter",
  branch = "main",
  lazy = false,
  build = ":TSUpdate",
  config = function()
    require("nvim-treesitter").install({
      "bash",
      "cpp",
      "json",
      "lua",
      "markdown",
      "markdown_inline",
      "nix",
      "python",
      "toml",
      "vimdoc",
      "xml",
      "yaml",
    })
  end,
}
