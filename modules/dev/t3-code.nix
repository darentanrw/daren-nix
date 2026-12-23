{ ... }:

{
  flake.modules.home.t3Code =
    { pkgs, ... }:
    let
      pname = "t3-code";
      version = "0.1.17";
      src = pkgs.fetchurl {
        url = "https://github.com/pingdotgg/t3code/releases/download/v${version}/T3-Code-x86_64.AppImage";
        hash = "sha256-lbiapjqzGdylyBeXUNB9I7j7we4NUGkQHnpAmX6SacQ=";
      };
      contents = pkgs.appimageTools.extractType2 { inherit pname version src; };
    in
    {
      home.packages = [
        (pkgs.appimageTools.wrapType2 {
          inherit pname version src;
          # The AppImage environment cannot see Omarchy's system fonts.
          extraPkgs = p: [
            p.adwaita-fonts
            p.dejavu_fonts
          ];
          extraInstallCommands = ''
            install -Dm644 ${contents}/.DirIcon "$out/share/pixmaps/t3-code.png"
          '';
        })
      ];

      xdg.desktopEntries.t3-code = {
        name = "T3 Code";
        exec = "t3-code %U";
        icon = "t3-code";
        categories = [ "Development" ];
      };
    };
}
