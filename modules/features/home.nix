{
  flake.modules.homeManager.henri =
    { lib, ... }:
    {
      home.username = lib.mkDefault "henri";
      home.homeDirectory = lib.mkDefault "/home/henri";
      home.stateVersion = lib.mkDefault "25.11";
    };
}
