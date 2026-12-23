{ ... }:

{
  flake.modules.home.zoxide = {
    programs.zoxide = {
      enable = true;
      enableZshIntegration = true;
    };
  };
}
