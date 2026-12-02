# NixVim

Short description of my nvim Distribution writen in Nix.

## Structure

```bash
modules/nvim                  # every file adds to the `nvim` home-manager feature
├── nvim.nix                  # base options, imports the nixvim module
├── keybindings.nix
├── theme.nix
├── plugins
│  ├── plugins.nix            # small plugins + ToggleTerm helper
│  ├── alpha.nix
│  ├── completions.nix
│  ├── git.nix
│  ├── lsp.nix
│  ├── neo-tree.nix
│  ├── oil.nix
│  └── telescope.nix
└── README.md
```

To add a plugin, create a new file here:

```nix
{
  flake.modules.homeManager.nvim =
    { ... }:
    {
      programs.nixvim.plugins.<name>.enable = true;
    };
}
```
