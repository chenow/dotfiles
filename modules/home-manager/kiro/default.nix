{
  lib,
  config,
  ...
}: {
  options.my.kiro = {
    enable = lib.mkEnableOption "Kiro agents and hooks configuration";
  };

  config = lib.mkIf config.my.kiro.enable {
    home.file = {
      ".kiro" = {
        source = ./.; 
        recursive = true;
        force = true;
      };
    };
  };
}
