{ ... }:

{
  flake.modules.darwin.gh =
    { username, ... }:
    {
      home-manager.users.${username} = {
        programs.gh = {
          enable = true;

          settings = {
            git_protocol = "https";
            prompt = "enabled";

            aliases = {
              co = "pr checkout";
            };
          };
        };
      };
    };
}
