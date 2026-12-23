{ ... }:

{
  flake.modules.home.listing =
    { lib, pkgs, ... }:
    let
      aliases = {
        ls = "eza --icons=always";
        ll = "eza --icons=always -l";
        la = "eza --icons=always -la";
        lsa = "eza --icons=always -lah";
        tree = "eza --icons=always --tree";
      };
    in
    {
      programs.zsh.shellAliases = aliases;

      # Omarchy owns .bashrc. Load this fragment after its default aliases.
      xdg.configFile."daren-nix/aliases.bash" = lib.mkIf pkgs.stdenv.isLinux {
        text =
          lib.concatStringsSep "\n" (
            lib.mapAttrsToList (name: value: "alias ${name}=${lib.escapeShellArg value}") aliases
          )
          + "\n";
      };
    };
}
