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
          node
        ];
        home.username = username;
        home.homeDirectory = "/Users/${username}";
        home.stateVersion = "25.11";
      };
    };
}
