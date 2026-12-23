{ ... }:

{
  flake.modules.home.node =
    {
      config,
      lib,
      pkgs,
      ...
    }:
    let
      pnpmHome = "${config.home.homeDirectory}/.local/share/pnpm";
    in
    {
      home.sessionVariables.PNPM_HOME = pnpmHome;
      home.sessionPath = [ pnpmHome ];

      home.file."Library/Preferences/pnpm/rc" = lib.mkIf pkgs.stdenv.isDarwin {
        text = "global-bin-dir=${pnpmHome}\n";
      };

      programs.zsh.initContent = lib.mkIf pkgs.stdenv.isDarwin (
        lib.mkBefore ''
          export PNPM_HOME=${lib.escapeShellArg pnpmHome}
          path=("$PNPM_HOME" $path)
        ''
      );
    };
}
