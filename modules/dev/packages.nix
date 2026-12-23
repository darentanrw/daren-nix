{ inputs, ... }:

{
  flake.modules.home.development =
    { pkgs, ... }:
    {
      home.packages = with pkgs; [
        btop
        curl
        eza
        fd
        ripgrep
        wget
        gnupg

        biome
        bun
        nodejs_24
        pnpm
        yarn

        python313
        ruff
        uv
      ];

      # Stable gh lacks --attach. Use the same build on both platforms.
      programs.gh.package = inputs.nixpkgs-unstable.legacyPackages.${pkgs.stdenv.hostPlatform.system}.gh;
    };
}
