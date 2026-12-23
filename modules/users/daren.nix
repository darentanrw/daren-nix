{ inputs, ... }:

{
  flake.modules.darwin.daren =
    { username, ... }:
    {
      system.primaryUser = username;

      home-manager.useGlobalPkgs = true;
      home-manager.useUserPackages = true;

      home-manager.users.${username} = {
        imports = with inputs.self.modules.home; [
          development
          listing
          shell
          atuin
          zoxide
          direnv
          node
        ];
        home.username = username;
        home.homeDirectory = "/Users/${username}";
        home.stateVersion = "25.11";
      };
    };
}
