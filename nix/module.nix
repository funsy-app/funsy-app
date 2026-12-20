# programs.funsy.enable: Funsy, and the rule that lets the person at the
# desk open a USB stroker's serial port (no dialout group needed).
self:
{
  config,
  lib,
  pkgs,
  ...
}:

let
  cfg = config.programs.funsy;
in
{
  options.programs.funsy = {
    enable = lib.mkEnableOption "Funsy";
    package = lib.mkOption {
      type = lib.types.package;
      default = self.packages.${pkgs.stdenv.hostPlatform.system}.default;
      defaultText = lib.literalExpression "funsy.packages.\${system}.default";
      description = "The Funsy package.";
    };
  };

  config = lib.mkIf cfg.enable {
    environment.systemPackages = [ cfg.package ];
    services.udev.packages = [ cfg.package ];
  };
}
