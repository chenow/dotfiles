{pkgs, ...}: let
  sysmem = pkgs.writeShellScriptBin "sysmem" (builtins.readFile ./bin/sysmem.sh);
in {
  home.packages = [
    sysmem
    pkgs.gawk
    pkgs.procps
    pkgs.coreutils
  ];
}
