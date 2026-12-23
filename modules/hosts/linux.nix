{ inputs, ... }:

let
  system = "x86_64-linux";
  username = "daren";
in
{
  flake.homeConfigurations."${username}-${system}" =
    inputs.home-manager.lib.homeManagerConfiguration
      {
        pkgs = inputs.nixpkgs.legacyPackages.${system};
        modules = with inputs.self.modules.home; [
          development
          node
          t3Code
          (
            { config, pkgs, ... }:
            {
              home = {
                inherit username;
                homeDirectory = "/home/${username}";
                stateVersion = "25.11";

                # Keep Omarchy's shell, Git settings and desktop configuration.
                packages = with pkgs; [
                  config.programs.gh.package
                  inputs.rex.packages.${system}.default
                  git
                  atuin
                  direnv
                  nix-direnv
                  zoxide
                  zsh
                ];
              };

              targets.genericLinux.enable = true;
              programs.home-manager.enable = true;
            }
          )
        ];
      };
}
