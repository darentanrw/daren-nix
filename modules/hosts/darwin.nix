{ inputs, lib, ... }:

let
  system = "aarch64-darwin";
  mkMac =
    username: work:
    inputs.nix-darwin.lib.darwinSystem {
      inherit system;
      specialArgs = { inherit username; };

      modules =
        with inputs.self.modules.darwin;
        [
          { nixpkgs.hostPlatform = system; }
          inputs.determinate.darwinModules.default
          inputs.home-manager.darwinModules.home-manager
          inputs.nix-homebrew.darwinModules.nix-homebrew

          base
          determinateNixConfig
          homebrew
          daren
          git
          gh
          zsh
          atuin
          zoxide
          direnv
          ssh
        ]
        ++ lib.optionals work [
          workHomebrew
          workDock
        ];
    };
in
{
  flake.darwinConfigurations = {
    "daren-${system}" = mkMac "daren" false;
    "daren-work-${system}" = mkMac "daren" true;
    "readily-work-${system}" = mkMac "readily" true;
  };
}
